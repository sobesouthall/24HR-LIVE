import bpy
import json
import math
import os
import re
import sys
import traceback
from mathutils import Matrix, Vector


def cli_args():
    if "--" not in sys.argv:
        return []
    return sys.argv[sys.argv.index("--") + 1 :]


def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for collection in list(bpy.data.collections):
        if collection.name != "Collection":
            bpy.data.collections.remove(collection)
    for datablocks in (
        bpy.data.meshes,
        bpy.data.curves,
        bpy.data.materials,
        bpy.data.cameras,
        bpy.data.lights,
    ):
        for block in list(datablocks):
            if block.users == 0:
                datablocks.remove(block)


def import_asset(filepath):
    extension = os.path.splitext(filepath)[1].lower()
    before = set(bpy.data.objects)
    if extension == ".fbx":
        bpy.ops.import_scene.fbx(filepath=filepath)
    elif extension == ".obj":
        bpy.ops.wm.obj_import(filepath=filepath)
    elif extension in (".glb", ".gltf"):
        bpy.ops.import_scene.gltf(filepath=filepath)
    elif extension == ".dae":
        bpy.ops.wm.collada_import(filepath=filepath)
    elif extension == ".blend":
        with bpy.data.libraries.load(filepath, link=False) as (source, destination):
            destination.objects = list(source.objects)
        for obj in destination.objects:
            if obj is not None:
                bpy.context.collection.objects.link(obj)
    else:
        raise RuntimeError(f"Unsupported extension: {extension}")
    return [obj for obj in bpy.data.objects if obj not in before]


def filter_objects(objects, include_regex=None, exclude_regex=None):
    mesh_objects = [obj for obj in objects if obj.type == "MESH"]
    if include_regex:
        include = re.compile(include_regex, re.IGNORECASE)
        matched = [obj for obj in mesh_objects if include.search(obj.name)]
    else:
        matched = mesh_objects
    if exclude_regex:
        exclude = re.compile(exclude_regex, re.IGNORECASE)
        matched = [obj for obj in matched if not exclude.search(obj.name)]
    if not matched:
        raise RuntimeError(
            f"No meshes selected (include={include_regex!r}, exclude={exclude_regex!r})"
        )

    keep = set(matched)
    for obj in list(matched):
        parent = obj.parent
        while parent is not None:
            keep.add(parent)
            parent = parent.parent
    for obj in list(objects):
        if obj not in keep:
            bpy.data.objects.remove(obj, do_unlink=True)
    return [obj for obj in objects if obj in keep], matched


def world_bounds(objects):
    points = []
    for obj in objects:
        if obj.type != "MESH":
            continue
        for corner in obj.bound_box:
            points.append(obj.matrix_world @ Vector(corner))
    if not points:
        raise RuntimeError("No renderable mesh bounds")
    minimum = Vector(
        (
            min(point.x for point in points),
            min(point.y for point in points),
            min(point.z for point in points),
        )
    )
    maximum = Vector(
        (
            max(point.x for point in points),
            max(point.y for point in points),
            max(point.z for point in points),
        )
    )
    return minimum, maximum


def transform_top_level(objects, matrix):
    object_set = set(objects)
    for obj in objects:
        if obj.parent not in object_set:
            obj.matrix_world = matrix @ obj.matrix_world
    bpy.context.view_layer.update()


def apply_decimation(mesh_objects, ratio):
    if ratio >= 0.999:
        return
    for obj in mesh_objects:
        if len(obj.data.polygons) < 200:
            continue
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        modifier = obj.modifiers.new(name="V3_Performance_Decimate", type="DECIMATE")
        modifier.ratio = ratio
        modifier.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier=modifier.name)
        obj.select_set(False)


def normalize(objects, record):
    yaw = math.radians(float(record.get("yaw_degrees", 0.0)))
    if abs(yaw) > 0.0001:
        transform_top_level(objects, Matrix.Rotation(yaw, 4, "Z"))

    minimum, maximum = world_bounds(objects)
    dimensions = maximum - minimum
    target_key = None
    target_value = None
    for key in ("target_width", "target_depth", "target_height"):
        if key in record:
            target_key = key
            target_value = float(record[key])
            break
    if target_key is None:
        target_key = "target_width"
        target_value = max(dimensions.x, 1.0)

    source_value = {
        "target_width": dimensions.x,
        "target_depth": dimensions.y,
        "target_height": dimensions.z,
    }[target_key]
    if source_value <= 0.00001:
        raise RuntimeError(f"Cannot normalize zero-sized {target_key}")
    scale = target_value / source_value
    center = (minimum + maximum) * 0.5
    translation = Matrix.Translation(Vector((-center.x, -center.y, -minimum.z)))
    scaling = Matrix.Scale(scale, 4)
    transform_top_level(objects, scaling @ translation)
    return scale


def export_record(record):
    source_path = os.path.abspath(record["source"])
    output_path = os.path.abspath(record["output"])
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    imported = import_asset(source_path)
    imported, selected_meshes = filter_objects(
        imported,
        record.get("include_regex"),
        record.get("exclude_regex"),
    )
    scale = normalize(imported, record)
    apply_decimation(selected_meshes, float(record.get("decimate_ratio", 1.0)))
    bpy.context.view_layer.update()
    minimum, maximum = world_bounds(selected_meshes)
    dimensions = maximum - minimum

    bpy.ops.object.select_all(action="DESELECT")
    for obj in imported:
        obj.select_set(True)
    if selected_meshes:
        bpy.context.view_layer.objects.active = selected_meshes[0]
    bpy.ops.export_scene.gltf(
        filepath=output_path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_materials="EXPORT",
        export_cameras=False,
        export_lights=False,
        export_extras=True,
    )

    return {
        "id": record["id"],
        "source": source_path,
        "output": output_path,
        "mesh_objects": len(selected_meshes),
        "object_names": [obj.name for obj in selected_meshes],
        "vertices": sum(len(obj.data.vertices) for obj in selected_meshes),
        "polygons": sum(len(obj.data.polygons) for obj in selected_meshes),
        "material_slots": sum(len(obj.material_slots) for obj in selected_meshes),
        "dimensions_m": [
            round(dimensions.x, 4),
            round(dimensions.y, 4),
            round(dimensions.z, 4),
        ],
        "normalization_scale": round(scale, 8),
        "decimate_ratio": float(record.get("decimate_ratio", 1.0)),
        "status": "Exported",
    }


def main():
    args = cli_args()
    if len(args) < 2:
        raise RuntimeError(
            "Usage: blender --background --python blender_v3_export_selected.py -- "
            "<manifest_json> <result_json>"
        )
    manifest_path, result_path = map(os.path.abspath, args[:2])
    with open(manifest_path, "r", encoding="utf-8") as handle:
        records = json.load(handle)

    results = []
    for record in records:
        clear_scene()
        try:
            result = export_record(record)
        except Exception as error:
            result = {
                "id": record.get("id", "unknown"),
                "source": os.path.abspath(record.get("source", "")),
                "output": os.path.abspath(record.get("output", "")),
                "status": "Failed",
                "error": str(error),
                "traceback": traceback.format_exc(limit=8),
            }
        results.append(result)
        print("V3_EXPORT_RESULT " + json.dumps(result, ensure_ascii=False))

    os.makedirs(os.path.dirname(result_path), exist_ok=True)
    with open(result_path, "w", encoding="utf-8") as handle:
        json.dump(results, handle, indent=2, ensure_ascii=False)
    if any(result["status"] == "Failed" for result in results):
        raise RuntimeError("One or more selected assets failed to export")


if __name__ == "__main__":
    main()

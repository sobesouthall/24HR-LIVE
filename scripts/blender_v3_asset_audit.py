import bpy
import json
import math
import os
import re
import sys
import traceback
from mathutils import Matrix, Vector


def args_after_separator():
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
        raise RuntimeError(f"Unsupported asset extension: {extension}")

    imported = [obj for obj in bpy.data.objects if obj not in before]
    return imported


def world_bounds(objects):
    points = []
    for obj in objects:
        if obj.type not in {"MESH", "CURVE", "SURFACE", "META", "FONT"}:
            continue
        for corner in obj.bound_box:
            points.append(obj.matrix_world @ Vector(corner))
    if not points:
        return None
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


def point_at(obj, target):
    direction = Vector(target) - obj.location
    obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def safe_name(value):
    return re.sub(r"[^A-Za-z0-9._-]+", "_", value).strip("_") or "asset"


def material_metadata(mesh_objects):
    materials = []
    image_paths = set()
    for obj in mesh_objects:
        for slot in obj.material_slots:
            material = slot.material
            if material is None:
                continue
            materials.append(material.name)
            if material.use_nodes and material.node_tree is not None:
                for node in material.node_tree.nodes:
                    if node.type == "TEX_IMAGE" and node.image is not None:
                        raw_path = bpy.path.abspath(node.image.filepath)
                        if raw_path:
                            image_paths.add(os.path.normpath(raw_path))
    return sorted(set(materials)), sorted(image_paths)


def add_fallback_material(mesh_objects):
    has_material = any(
        slot.material is not None for obj in mesh_objects for slot in obj.material_slots
    )
    if has_material:
        return
    material = bpy.data.materials.new("Audit_Blush_Fallback")
    material.diffuse_color = (0.58, 0.12, 0.24, 1.0)
    material.roughness = 0.58
    for obj in mesh_objects:
        obj.data.materials.append(material)


def normalize_for_preview(objects):
    bounds = world_bounds(objects)
    if bounds is None:
        return None
    minimum, maximum = bounds
    dimensions = maximum - minimum
    center = (minimum + maximum) * 0.5
    largest = max(dimensions.x, dimensions.y, dimensions.z, 0.001)
    if largest > 100.0:
        scale = 2.6 / largest
    elif largest < 0.05:
        scale = 2.6 / largest
    else:
        scale = 1.0

    root = bpy.data.objects.new("AuditRoot", None)
    bpy.context.collection.objects.link(root)
    top_level = [obj for obj in objects if obj.parent not in objects]
    for obj in top_level:
        obj.parent = root
    root.scale = (scale, scale, scale)
    bpy.context.view_layer.update()

    scaled_bounds = world_bounds(objects)
    if scaled_bounds is None:
        return None
    scaled_minimum, scaled_maximum = scaled_bounds
    scaled_center = (scaled_minimum + scaled_maximum) * 0.5
    root.location -= Vector((scaled_center.x, scaled_center.y, scaled_minimum.z))
    bpy.context.view_layer.update()
    return world_bounds(objects)


def build_studio(objects, output_path, title):
    bounds = normalize_for_preview(objects)
    if bounds is None:
        raise RuntimeError("No renderable bounds")
    minimum, maximum = bounds
    dimensions = maximum - minimum
    center = (minimum + maximum) * 0.5
    largest_horizontal = max(dimensions.x, dimensions.y, 1.0)
    height = max(dimensions.z, 0.6)

    ground_material = bpy.data.materials.new("AuditGround")
    ground_material.diffuse_color = (0.10, 0.025, 0.055, 1.0)
    ground_material.roughness = 0.72
    bpy.ops.mesh.primitive_plane_add(size=max(largest_horizontal * 4.5, 8.0))
    ground = bpy.context.object
    ground.name = "AuditGround"
    ground.data.materials.append(ground_material)

    world = bpy.context.scene.world or bpy.data.worlds.new("AuditWorld")
    bpy.context.scene.world = world
    world.use_nodes = True
    background = world.node_tree.nodes.get("Background")
    background.inputs["Color"].default_value = (0.018, 0.006, 0.024, 1.0)
    background.inputs["Strength"].default_value = 0.32

    def area_light(name, location, energy, size, color):
        data = bpy.data.lights.new(name, "AREA")
        data.energy = energy
        data.shape = "DISK"
        data.size = size
        data.color = color
        obj = bpy.data.objects.new(name, data)
        bpy.context.collection.objects.link(obj)
        obj.location = location
        point_at(obj, center)
        return obj

    distance = max(largest_horizontal * 2.15, height * 2.3, 3.0)
    area_light(
        "Key",
        (center.x - distance * 0.55, center.y - distance * 0.75, height * 1.9),
        950.0,
        max(largest_horizontal, 2.0),
        (1.0, 0.72, 0.76),
    )
    area_light(
        "Fill",
        (center.x + distance * 0.75, center.y - distance * 0.15, height * 1.15),
        650.0,
        max(largest_horizontal * 0.8, 1.5),
        (0.62, 0.50, 1.0),
    )
    area_light(
        "Rim",
        (center.x, center.y + distance * 0.75, height * 1.65),
        800.0,
        max(largest_horizontal * 0.65, 1.3),
        (1.0, 0.15, 0.36),
    )

    camera_data = bpy.data.cameras.new("AuditCamera")
    camera = bpy.data.objects.new("AuditCamera", camera_data)
    bpy.context.collection.objects.link(camera)
    bpy.context.scene.camera = camera
    camera.location = (
        center.x + largest_horizontal * 1.15,
        center.y - distance,
        max(height * 1.15, 1.35),
    )
    point_at(camera, (center.x, center.y, max(height * 0.48, 0.45)))
    camera.data.lens = 52

    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 640
    scene.render.resolution_y = 480
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = output_path
    scene.render.film_transparent = False
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.render.use_file_extension = True
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.filepath = output_path
    bpy.ops.render.render(write_still=True)


def inspect_asset(record, output_dir, index):
    filepath = os.path.abspath(record["path"])
    imported = import_asset(filepath)
    include_regex = record.get("include_regex")
    if include_regex:
        pattern = re.compile(include_regex, re.IGNORECASE)
        matched = [obj for obj in imported if pattern.search(obj.name)]
        if not matched:
            raise RuntimeError(f"No objects matched include_regex: {include_regex}")
        keep = set(matched)
        for obj in list(matched):
            parent = obj.parent
            while parent is not None:
                keep.add(parent)
                parent = parent.parent
        for obj in list(imported):
            if obj not in keep:
                bpy.data.objects.remove(obj, do_unlink=True)
        imported = [obj for obj in imported if obj in keep]
    preview_yaw = math.radians(float(record.get("preview_yaw_degrees", 0.0)))
    if abs(preview_yaw) > 0.0001:
        rotation = Matrix.Rotation(preview_yaw, 4, "Z")
        for obj in imported:
            if obj.parent not in imported:
                obj.matrix_world = rotation @ obj.matrix_world
    mesh_objects = [obj for obj in imported if obj.type == "MESH" and obj.data is not None]
    if not mesh_objects:
        raise RuntimeError("No mesh objects imported")

    bounds = world_bounds(imported)
    minimum, maximum = bounds
    dimensions = maximum - minimum
    materials, images = material_metadata(mesh_objects)
    object_names = [obj.name for obj in mesh_objects]
    named_parts = [
        name
        for name in object_names
        if re.search(r"(pillow|cushion|seat|back|arm|headrest)", name, re.IGNORECASE)
    ]
    metadata = {
        "id": record.get("id") or f"asset_{index:03d}",
        "category": record.get("category", ""),
        "path": filepath,
        "file_size": os.path.getsize(filepath),
        "mesh_objects": len(mesh_objects),
        "vertices": sum(len(obj.data.vertices) for obj in mesh_objects),
        "polygons": sum(len(obj.data.polygons) for obj in mesh_objects),
        "triangles_estimate": sum(
            max(len(polygon.vertices) - 2, 1)
            for obj in mesh_objects
            for polygon in obj.data.polygons
        ),
        "material_slots": sum(len(obj.material_slots) for obj in mesh_objects),
        "unique_materials": materials,
        "uv_layers": sum(len(obj.data.uv_layers) for obj in mesh_objects),
        "texture_images": images,
        "dimensions": [
            round(dimensions.x, 5),
            round(dimensions.y, 5),
            round(dimensions.z, 5),
        ],
        "object_names": object_names,
        "named_separable_parts": named_parts,
        "likely_fused": len(mesh_objects) == 1,
        "status": "Inspected",
    }

    add_fallback_material(mesh_objects)
    thumbnail = f"{index:03d}_{safe_name(metadata['id'])}.png"
    thumbnail_path = os.path.join(output_dir, thumbnail)
    build_studio(imported, thumbnail_path, metadata["id"])
    metadata["thumbnail"] = thumbnail_path
    return metadata


def main():
    args = args_after_separator()
    if len(args) < 3:
        raise RuntimeError(
            "Usage: blender --background --python blender_v3_asset_audit.py -- "
            "<input_json> <output_dir> <output_json>"
        )
    input_json, output_dir, output_json = map(os.path.abspath, args[:3])
    os.makedirs(output_dir, exist_ok=True)
    with open(input_json, "r", encoding="utf-8") as handle:
        records = json.load(handle)

    results = []
    for index, record in enumerate(records, start=1):
        clear_scene()
        try:
            result = inspect_asset(record, output_dir, index)
        except Exception as error:
            result = {
                "id": record.get("id") or f"asset_{index:03d}",
                "category": record.get("category", ""),
                "path": os.path.abspath(record["path"]),
                "status": "Failed",
                "error": str(error),
                "traceback": traceback.format_exc(limit=5),
            }
        results.append(result)
        print("V3_AUDIT_RESULT " + json.dumps(result, ensure_ascii=False))

    with open(output_json, "w", encoding="utf-8") as handle:
        json.dump(results, handle, indent=2, ensure_ascii=False)


if __name__ == "__main__":
    main()

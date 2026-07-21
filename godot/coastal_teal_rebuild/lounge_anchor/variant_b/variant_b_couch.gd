@tool
extends Node3D

## Curates the source roll-pillow sofa into a restrained three-pillow lounge hero.
## The source keeps every mesh for provenance, while redundant pillows are hidden.

@export var sofa_material: Material
@export var pillow_material: Material
@export var pillow_trim_material: Material

const KEPT_PILLOWS := {
	"pillow_2": true,
	"pillow_4": true,
	"pillow_6": true,
}

func _ready() -> void:
	set_meta("variant", "B / Roll-Pillow")
	set_meta("base_dimensions_m", Vector3(2.35, 0.7848, 0.9302))
	set_meta("final_dimensions_m", Vector3(2.98, 0.84, 1.06))
	set_meta("forward_axis", "-Z")
	set_meta("pivot", "footprint center at floor contact")
	set_meta("retained_pillows", "pillow_2, pillow_4, pillow_6")
	set_meta("hidden_pillows", "pillow_1, pillow_3, pillow_5, pillow_7")
	_apply_variant_b_finish(self)

func _apply_variant_b_finish(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		var clean_name := String(mesh_instance.name).to_lower()
		if clean_name == "leather_sofa":
			mesh_instance.visible = true
			mesh_instance.material_override = sofa_material
		elif clean_name.begins_with("pillow_"):
			var keep := KEPT_PILLOWS.has(clean_name)
			mesh_instance.visible = keep
			if keep and pillow_material != null:
				var curated_pillow_material := pillow_material.duplicate() as Material
				curated_pillow_material.resource_local_to_scene = true
				curated_pillow_material.next_pass = pillow_trim_material
				mesh_instance.material_override = curated_pillow_material
	for child in node.get_children():
		_apply_variant_b_finish(child)

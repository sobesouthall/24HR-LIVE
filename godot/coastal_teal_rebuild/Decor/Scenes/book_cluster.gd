extends Node3D

@export var cover_material: Material


func _ready() -> void:
	if not cover_material:
		return
	for node in find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).material_override = cover_material

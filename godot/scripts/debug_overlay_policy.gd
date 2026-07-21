class_name DebugOverlayPolicy
extends RefCounted

## One global, default-off switch for every developer-only runtime visual.
## It may be changed deliberately in project.godot for local authoring, but
## shipped/player builds use the checked-in false value.
const SHOW_DEBUG_OVERLAYS := false
const PROJECT_SETTING := "debug_overlays/show"
const DEBUG_VISUALS_GROUP := "debug_visuals"


static func is_enabled() -> bool:
	return bool(ProjectSettings.get_setting(PROJECT_SETTING, SHOW_DEBUG_OVERLAYS))


static func apply(root: Node, enabled := is_enabled()) -> void:
	if root == null or not root.is_inside_tree():
		return
	root.set_meta("show_debug_overlays", enabled)
	_register_path_helpers(root, enabled)
	_set_group_visibility(root.get_tree(), enabled)
	if not enabled:
		_sanitize_collision_debug_visuals(root)
	enforce_engine_flags(root, enabled)


static func register_visual(node: Node, enabled := is_enabled()) -> void:
	if node == null:
		return
	if node.is_inside_tree() and not node.is_in_group(DEBUG_VISUALS_GROUP):
		node.add_to_group(DEBUG_VISUALS_GROUP)
	_set_node_visible(node, enabled)


static func enforce_engine_flags(root: Node, enabled := is_enabled()) -> void:
	if root == null or not root.is_inside_tree():
		return
	var tree := root.get_tree()
	if tree:
		if tree.debug_collisions_hint != enabled:
			tree.debug_collisions_hint = enabled
		if tree.debug_navigation_hint != enabled:
			tree.debug_navigation_hint = enabled
		if tree.debug_paths_hint != enabled:
			tree.debug_paths_hint = enabled
	if not enabled:
		var viewport := root.get_viewport()
		if viewport and viewport.debug_draw != Viewport.DEBUG_DRAW_DISABLED:
			viewport.debug_draw = Viewport.DEBUG_DRAW_DISABLED


static func _register_path_helpers(root: Node, enabled: bool) -> void:
	for candidate in root.find_children("*", "Path3D", true, false):
		register_visual(candidate, enabled)


static func _set_group_visibility(tree: SceneTree, enabled: bool) -> void:
	if tree == null:
		return
	for node in tree.get_nodes_in_group(DEBUG_VISUALS_GROUP):
		_set_node_visible(node, enabled)


static func _set_node_visible(node: Node, enabled: bool) -> void:
	if node is CanvasItem:
		(node as CanvasItem).visible = enabled
	elif node is Node3D:
		(node as Node3D).visible = enabled


static func _sanitize_collision_debug_visuals(root: Node) -> void:
	# These properties affect only the editor/debug representation. Physics and
	# interaction layers, masks, shapes, and queries remain untouched.
	for candidate in root.find_children("*", "CollisionShape3D", true, false):
		var collision_shape := candidate as CollisionShape3D
		collision_shape.debug_color = Color(0.0, 0.0, 0.0, 0.0)
		collision_shape.debug_fill = false
	for candidate in root.find_children("*", "RayCast3D", true, false):
		candidate.set("debug_shape_custom_color", Color(0.0, 0.0, 0.0, 0.0))

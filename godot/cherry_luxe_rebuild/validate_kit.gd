extends SceneTree

var checked := 0
var failures := 0

func _initialize() -> void:
	_scan("res://cherry_luxe_rebuild")
	if failures == 0:
		print("Cherry Luxe validation passed: %d Godot resources loaded." % checked)
	else:
		push_error("Cherry Luxe validation failed: %d of %d resources." % [failures, checked])
	quit(failures)

func _scan(path: String) -> void:
	var directory := DirAccess.open(path)
	if directory == null:
		push_error("Cannot open %s" % path)
		failures += 1
		return
	directory.list_dir_begin()
	var entry := directory.get_next()
	while entry != "":
		var child := path.path_join(entry)
		if directory.current_is_dir():
			if not entry.begins_with("."):
				_scan(child)
		elif entry.get_extension() in ["tscn", "tres"]:
			checked += 1
			if ResourceLoader.load(child) == null:
				push_error("Could not load %s" % child)
				failures += 1
		entry = directory.get_next()
	directory.list_dir_end()

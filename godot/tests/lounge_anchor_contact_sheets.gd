extends SceneTree

const ROOT := "res://polish/lounge_anchor/screenshots"
const BASELINE := "res://polish/gameplay_cleanup/screenshots/pass_03_final"
const VIEWS := ["apartment_wide", "lounge", "lounge_front", "lounge_profile"]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var comparison := Image.create(1604, 1800, false, Image.FORMAT_RGBA8)
	comparison.fill(Color("#061018"))
	for row in range(VIEWS.size()):
		var variant_a := _load_image("%s/variant_a/%s.png" % [ROOT, VIEWS[row]])
		var variant_b := _load_image("%s/variant_b/%s.png" % [ROOT, VIEWS[row]])
		if variant_a == null or variant_b == null:
			quit(2)
			return
		_blit_scaled(comparison, variant_a, Vector2i(0, row * 450), Vector2i(800, 450))
		_blit_scaled(comparison, variant_b, Vector2i(804, row * 450), Vector2i(800, 450))
	comparison.fill_rect(Rect2i(800, 0, 4, 1800), Color("#00F5FF"))
	var comparison_path := "%s/a_vs_b_lounge_contact_sheet.png" % ROOT
	if comparison.save_png(ProjectSettings.globalize_path(comparison_path)) != OK:
		push_error("Could not save A/B lounge contact sheet")
		quit(3)
		return

	var triptych := Image.create(1928, 360, false, Image.FORMAT_RGBA8)
	triptych.fill(Color("#061018"))
	var baseline := _load_image("%s/apartment_wide.png" % BASELINE)
	var wide_a := _load_image("%s/variant_a/apartment_wide.png" % ROOT)
	var wide_b := _load_image("%s/variant_b/apartment_wide.png" % ROOT)
	if baseline == null or wide_a == null or wide_b == null:
		quit(2)
		return
	_blit_scaled(triptych, baseline, Vector2i(0, 0), Vector2i(640, 360))
	_blit_scaled(triptych, wide_a, Vector2i(644, 0), Vector2i(640, 360))
	_blit_scaled(triptych, wide_b, Vector2i(1288, 0), Vector2i(640, 360))
	triptych.fill_rect(Rect2i(640, 0, 4, 360), Color("#00F5FF"))
	triptych.fill_rect(Rect2i(1284, 0, 4, 360), Color("#00F5FF"))
	var triptych_path := "%s/baseline_a_b_apartment_wide.png" % ROOT
	if triptych.save_png(ProjectSettings.globalize_path(triptych_path)) != OK:
		push_error("Could not save baseline/A/B apartment-wide comparison")
		quit(3)
		return

	print("LOUNGE_CONTACT_SHEETS PASS left=A right=B; triptych=baseline/A/B")
	quit(0)


func _load_image(path: String) -> Image:
	var image := Image.load_from_file(ProjectSettings.globalize_path(path))
	if image == null or image.is_empty():
		push_error("Could not load comparison image: " + path)
		return null
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	return image


func _blit_scaled(canvas: Image, source: Image, position: Vector2i, size: Vector2i) -> void:
	var copy := source.duplicate()
	copy.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
	canvas.blit_rect(copy, Rect2i(Vector2i.ZERO, size), position)

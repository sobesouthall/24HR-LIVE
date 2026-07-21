extends SceneTree

# Additive Phase 1 audit harness. Loads shortlisted source font binaries directly
# through the project's Godot 4.7 runtime without wiring them into production UI.

const CANDIDATES := [
	["Spiced Rum Supernova", "assets/third_party/fonts/Sci-Fi (158)/SpicedRumSupernova.ttf"],
	["Venite Adoremus", "assets/third_party/fonts/Sci-Fi (158)/Venite Adoremus.otf"],
	["Gnaw Hard Italic", "assets/third_party/fonts/Sci-Fi (158)/Gnaw Hard Italic.otf"],
	["Inter Variable", "assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/Inter-VariableFont_opsz,wght.ttf"],
	["Montserrat Variable", "assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/Montserrat-VariableFont_wght.ttf"],
	["Roboto Flex", "assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/RobotoFlex-VariableFont_GRAD,XOPQ,XTRA,YOPQ,YTAS,YTDE,YTFI,YTLC,YTUC,opsz,slnt,wdth,wght.ttf"],
	["Grandstander Variable", "assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/Grandstander-VariableFont_wght.ttf"],
	["Juliett Bold Italic", "assets/third_party/fonts/Juliett_Font_0_7/TrueType (.ttf)/Juliett-BoldItalic.ttf"],
]


func _init() -> void:
	var workspace_root := ProjectSettings.globalize_path("res://..").simplify_path()
	var failures := 0
	for candidate in CANDIDATES:
		var label: String = candidate[0]
		var source_path: String = workspace_root.path_join(candidate[1])
		var font := FontFile.new()
		var error := font.load_dynamic_font(source_path)
		var loaded := error == OK and not font.data.is_empty()
		print("FONT_COMPAT | %s | %s | error=%d | bytes=%d" % [label, "PASS" if loaded else "FAIL", error, font.data.size()])
		if not loaded:
			failures += 1
	print("FONT_COMPAT_SUMMARY | %d/%d passed" % [CANDIDATES.size() - failures, CANDIDATES.size()])
	quit(0 if failures == 0 else 1)

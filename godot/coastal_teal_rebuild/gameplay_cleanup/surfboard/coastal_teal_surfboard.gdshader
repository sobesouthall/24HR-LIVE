shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back, depth_draw_opaque;

uniform sampler2D pattern_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 midnight_navy : source_color = vec4(0.0431, 0.0745, 0.1255, 1.0);
uniform vec4 ocean_teal : source_color = vec4(0.0, 0.5451, 0.5451, 1.0);
uniform vec4 seafoam_green : source_color = vec4(0.4941, 0.9137, 0.8431, 1.0);
uniform vec2 pattern_scale = vec2(1.0, 2.15);

void fragment() {
	float mask = texture(pattern_texture, UV * pattern_scale).r;
	float wave = smoothstep(0.40, 0.60, mask);
	float teal_edge = smoothstep(0.08, 0.42, mask) * (1.0 - smoothstep(0.58, 0.92, mask));
	vec3 board_color = mix(midnight_navy.rgb, seafoam_green.rgb, wave);
	ALBEDO = mix(board_color, ocean_teal.rgb, teal_edge * 0.48);
	ROUGHNESS = mix(0.58, 0.46, wave);
	METALLIC = 0.02;
	SPECULAR = 0.34;
}

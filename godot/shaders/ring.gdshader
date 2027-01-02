shader_type spatial;
// One sound, as an ear sees it (rings.gd): a ring that runs out over the ground, through everything.
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
uniform vec3 tint : source_color = vec3(0.62, 0.80, 1.0);
uniform float age = 0.0;
uniform float strong = 1.0;
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float band = smoothstep(age - 0.20, age, d) * smoothstep(age + 0.035, age, d);
	float second = 0.45 * smoothstep(age * 0.62 - 0.14, age * 0.62, d) * smoothstep(age * 0.62 + 0.03, age * 0.62, d);
	ALBEDO = tint * (band + second) * strong * (1.0 - age) * 1.5 + tint * strong * smoothstep(0.10, 0.0, d) * (1.0 - age);
}

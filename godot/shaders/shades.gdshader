shader_type spatial;
// Shadows of cats that no cat throws (shades.gd): one picture of 16 cats, every shadow picks its own. They need no light and take none; only the eyes shine.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_mix;
uniform sampler2D tex : filter_nearest, repeat_disable;
uniform float eyes = 1.0;
varying float shine;
varying float dark;
// INSTANCE_CUSTOM: which cat (0 run, 1 walk, 2 sits, 3 stands and looks, 4 back up, 5 face, 6 lies in wait), its own beat 0..1, eyes, darkness
void vertex() {
	float k = floor(INSTANCE_CUSTOM.x + 0.5);
	float b = INSTANCE_CUSTOM.y;
	float n = k < 0.5 ? mod(floor(TIME * 15.0 + b * 8.0), 8.0) : k < 1.5 ? 8.0 + mod(floor(TIME * 3.0 + b * 7.0), 2.0) : k < 5.5 ? k + 8.0 : 14.0 + mod(floor(TIME * 1.5 + b * 5.0), 2.0);
	UV = (UV * vec2(0.96, 0.96) + vec2(0.02) + vec2(mod(n, 4.0), floor(n / 4.0))) * 0.25;
	shine = INSTANCE_CUSTOM.z;
	dark = INSTANCE_CUSTOM.w;
}
void fragment() {
	vec4 c = texture(tex, UV);
	if (c.r < 0.5) discard;
	float e = c.g > 0.5 ? shine * eyes : 0.0;
	ALBEDO = mix(vec3(0.006, 0.002, 0.003), vec3(1.0, 0.76, 0.22) * 1.25, min(e, 1.0));
	ALPHA = max(dark, e);
}

shader_type spatial;
// Who is only there when his eyes are shut (lids.gd): a black shape against the red, seen through every wall; far off the red takes it back.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
uniform vec3 red : source_color = vec3(0.46, 0.055, 0.025);
uniform vec3 ink : source_color = vec3(0.006, 0.0, 0.0);
uniform float near_ = 5.0;
uniform float far_ = 30.0;
uniform float roof = 99.0;          // nothing of him is seen above this height (under the bed: only legs)
uniform float show = 1.0;
uniform float stripes = 0.0;       // one of the four is striped
uniform float rim = 0.0;           // one has a pale edge, like velvet
varying vec3 w;
varying vec3 o;
void vertex() { o = VERTEX; w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (w.y > roof) discard;
	ALBEDO = ink;
	if (stripes > 0.0) ALBEDO = mix(ink, vec3(0.95, 0.36, 0.08), stripes * step(0.35, sin(o.z * 62.0 + 5.0 * sin(o.y * 9.0))));
	if (rim > 0.0) ALBEDO = mix(ink, vec3(0.75, 0.62, 0.95), rim * 0.75 * smoothstep(0.62, 1.0, 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)))));
	ALPHA = show * (1.0 - 0.94 * smoothstep(near_, far_, length(VERTEX)));
}

shader_type spatial;
// The same as ghost.gdshader for the browser's people (lean_person.gdshader: eleven parts in one mesh).
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
uniform vec4 bones[33];
uniform vec2 shift = vec2(0.0);
uniform vec3 ink : source_color = vec3(0.006, 0.0, 0.0);
uniform float near_ = 5.0;
uniform float far_ = 30.0;
uniform float roof = 99.0;
uniform float show = 1.0;
varying vec3 w;
void vertex() {
	int k = int(COLOR.a * 15.0 + 0.5) * 3;
	vec4 v = vec4(VERTEX, 1.0);
	VERTEX = vec3(dot(bones[k], v), dot(bones[k + 1], v), dot(bones[k + 2], v));
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	if (w.y > roof) discard;
	ALBEDO = ink;
	ALPHA = show * (1.0 - 0.94 * smoothstep(near_, far_, length(VERTEX)));
}

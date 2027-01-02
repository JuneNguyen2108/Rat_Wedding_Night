shader_type spatial;
// Eyes of cats in the dark (stares.gd): every eye is a small lit disc that is seen only from the side it looks to. A cat in profile shows one.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 gold : source_color = vec3(1.0, 0.72, 0.24);
uniform float far_ = 60.0;
varying float lid;
varying float seen;
void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz;
	vec3 n = normalize(MODEL_MATRIX[2].xyz);
	float s = length(MODEL_MATRIX[2].xyz);
	vec3 to = CAMERA_POSITION_WORLD - c;
	float d = length(to);
	seen = smoothstep(0.06, 0.34, dot(n, to / d)) * (1.0 - smoothstep(far_ * 0.6, far_, d));
	float t = TIME * 0.23 + INSTANCE_CUSTOM.y * 7.0;
	float blink = smoothstep(0.0, 0.012, abs(fract(t) - 0.5) - 0.006);
	lid = INSTANCE_CUSTOM.x * blink;
	s = max(s, d * 0.011);                                               // never smaller than three dots
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(c + to / d * 0.12, 1.0)) * mat4(vec4(s, 0, 0, 0), vec4(0, s, 0, 0), vec4(0, 0, s, 0), vec4(0, 0, 0, 1));
}
void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float eye = length(vec2(q.x, q.y / max(0.05, 0.92 * lid)));
	if (eye > 1.0 || seen * lid < 0.05) discard;
	float slit = smoothstep(0.10, 0.20, abs(q.x) + 0.16 * abs(q.y));
	ALBEDO = gold * mix(1.15, 0.55, eye * eye) * (0.10 + 0.90 * slit) * seen;
}

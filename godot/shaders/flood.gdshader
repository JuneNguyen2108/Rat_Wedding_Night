shader_type spatial;
// The water that comes down the drains: a front that rolls, foam on its edge.
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_nearest, repeat_enable;
varying vec3 w;
varying float edge;
void vertex() {
	edge = smoothstep(-9.0, -13.0, VERTEX.z);
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (VERTEX.y > 0.0) VERTEX.y += 0.14 * sin(w.x * 2.3 + TIME * 7.0) * sin(w.z * 1.7 + TIME * 9.0) + 0.45 * edge * (0.7 + 0.3 * sin(w.x * 3.1 + TIME * 11.0)) - 0.5 * smoothstep(-12.0, -13.0, VERTEX.z);
}
void fragment() {
	vec3 c = texture(tex, vec2(w.x * 0.35, w.z * 0.22 + TIME * 1.3)).rgb * vec3(0.30, 0.36, 0.34);
	float foam = step(0.55, edge + 0.35 * sin(w.x * 9.0 + TIME * 6.0) * sin(w.z * 7.0 - TIME * 8.0) + 0.2 * (texture(tex, w.xz * 0.9 + TIME * 0.3).g));
	ALBEDO = mix(c, vec3(0.55, 0.60, 0.56), foam * 0.8);
}

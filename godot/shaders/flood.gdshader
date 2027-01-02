shader_type spatial;
// The water that comes down the drains. The sheet lies ready in every pipe and room; UV.x is how far from the beginning a point is, and only what lies behind the front is there.
// UV2: how deep it gets here, and how fast it rises.
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_nearest, repeat_enable;
uniform float front = -99.0;
varying vec3 w;
varying float d;
void vertex() {
	d = front - UV.x;
	float h = clamp(0.20 + d * UV2.y, 0.0, UV2.x);
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += h + (0.10 * sin(w.x * 2.3 + TIME * 7.0) * sin(w.z * 1.7 + TIME * 9.0) + 0.42 * smoothstep(2.6, 0.3, d) * (0.6 + 0.4 * sin(w.x * 3.1 + w.z * 2.7 + TIME * 11.0))) * step(0.0, d);
}
void fragment() {
	if (d < 0.0) discard;
	vec3 c = texture(tex, vec2(UV.y * 0.9, UV.x * 0.22 - TIME * 1.3)).rgb * vec3(0.30, 0.36, 0.34);
	float foam = step(0.55, smoothstep(2.4, 0.0, d) + 0.35 * sin(w.x * 9.0 + TIME * 6.0) * sin(w.z * 7.0 - TIME * 8.0) + 0.2 * (texture(tex, w.xz * 0.9 + TIME * 0.3).g));
	ALBEDO = mix(c, vec3(0.55, 0.60, 0.56), foam * 0.8);
}

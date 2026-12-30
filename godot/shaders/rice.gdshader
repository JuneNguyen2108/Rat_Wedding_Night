shader_type spatial;
// Ripe rice, and something low that goes through it.
render_mode cull_disabled, diffuse_lambert, specular_disabled;
#include "web.gdshaderinc"
uniform vec3 beast = vec3(0.0);
varying float tall;
varying float low;
varying float kind;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	tall = VERTEX.y;
	kind = fract(sin(dot(floor(w.xz * 1.6), vec2(12.9, 78.2))) * 43758.5) * 0.6 + 0.4 * fract(w.x * 7.3 + w.z * 3.1);
	float up = VERTEX.y * VERTEX.y;
	vec2 d = w.xz - beast.xz;
	float near = exp(-dot(d, d) / 0.55);
	float wake = exp(-d.x * d.x / 0.10) * smoothstep(-7.0, -0.4, d.y) * step(d.y, 0.0);
	vec2 push = normalize(d + vec2(0.001)) * near * 0.75 + vec2(sign(d.x) * 0.55, 0.0) * wake;
	vec2 wind = vec2(sin(TIME * 1.3 + w.x * 0.8 + w.z * 0.5), 0.4 * cos(TIME * 1.1 + w.z)) * 0.10;
	vec3 v = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v.xz += (push + wind) * up;
	v.y -= (near + wake * 0.7) * up * 0.45;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(v, 1.0)).xyz;
	low = clamp(near + wake, 0.0, 1.0);
}
void fragment() {
	ALBEDO = mix(vec3(0.02, 0.05, 0.03), vec3(0.30, 0.20, 0.05) * (0.45 + 0.75 * kind), smoothstep(0.5, 1.0, tall));
	ALBEDO *= 1.0 - 0.9 * low;
	EMISSION = ALBEDO * 0.2;
	ROUGHNESS = 1.0;
}

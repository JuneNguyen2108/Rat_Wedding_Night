shader_type spatial;
// A blanket over someone lying down, pressed in by four small feet that nobody can see.
render_mode cull_disabled, diffuse_lambert, specular_disabled;
#include "web.gdshaderinc"
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec2 foot[4];             // where they stand, in metres on the blanket
uniform float deep[4];            // how far each one is down
varying vec3 flat_at;
float height(vec2 p) {
	float h = 0.16 * exp(-pow(p.x / 0.24, 2.0)) * (0.75 + 0.25 * cos(p.y * 3.0)) + 0.012 * sin(p.x * 23.0 + p.y * 9.0) * sin(p.y * 17.0) + 0.02 * smoothstep(0.6, 0.85, p.y);
	for (int i = 0; i < 4; i++) {
		float d = length(p - foot[i]);
		h -= deep[i] * (0.125 * exp(-pow(d / 0.070, 2.0)) - 0.034 * exp(-pow((d - 0.140) / 0.045, 2.0)));
	}
	return h;
}
void vertex() {
	vec2 p = VERTEX.xz;
	float e = 0.012;
	VERTEX.y = height(p);
	NORMAL = normalize(vec3(height(p - vec2(e, 0.0)) - height(p + vec2(e, 0.0)), 2.0 * e, height(p - vec2(0.0, e)) - height(p + vec2(0.0, e))));
	flat_at = VERTEX;
}
void fragment() {
	float low = 0.0;
	for (int i = 0; i < 4; i++) low += deep[i] * exp(-pow(length(flat_at.xz - foot[i]) / 0.062, 2.0));
	ALBEDO = mix(texture(tex, flat_at.xz * vec2(1.1, 1.1)).rgb * 1.5, vec3(0.40, 0.21, 0.26), 0.62) * (1.0 - 0.88 * min(low, 1.0));
	ROUGHNESS = 1.0;
}

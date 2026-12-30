shader_type spatial;
// Dũng's own two hands before his eyes. mad 0: plain. Then more hands grow out of the same wrist, pictures swim up in the palm, the skin runs through colours.
render_mode cull_disabled, shadows_disabled, diffuse_lambert, specular_disabled;
#include "web.gdshaderinc"
global uniform float trip;
uniform sampler2D tex : source_color, filter_nearest, repeat_disable;
uniform sampler2D fingers : source_color, filter_nearest, repeat_disable;
uniform sampler2D sight0 : source_color, filter_nearest, repeat_disable;
uniform sampler2D sight1 : source_color, filter_nearest, repeat_disable;
uniform sampler2D sight2 : source_color, filter_nearest, repeat_disable;
uniform sampler2D sight3 : source_color, filter_nearest, repeat_disable;
uniform float mad = 0.0;
uniform float curl = 0.25;         // how far the fingers are bent
uniform float side = 1.0;          // 1 left hand, -1 right hand
uniform float late = 0.0;          // the two hands are never at the same picture
uniform float scars = 0.0;         // the red in this one is meant to be there
uniform float dim = 1.0;           // in the shadow of its own arm
uniform float glow = 0.0;          // a little light of its own
const vec2 WRIST = vec2(0.51, 0.90);

vec4 hand(vec2 u) {                // the painted palm, and an arm below it
	float raw = u.y;
	if (u.y > 0.985) {
		float w = 0.235 - 0.03 * smoothstep(1.0, 1.5, u.y), d = abs(u.x - 0.515) / w;
		vec3 a = texture(tex, vec2(0.38 + 0.28 * fract(u.x * 2.3), 0.74 + 0.22 * abs(fract(u.y * 1.9) * 2.0 - 1.0))).rgb;
		return vec4(a * (1.0 - 0.70 * smoothstep(0.45, 1.0, d)), step(d, 1.0));
	}
	u.y = max(u.y, 0.012);
	vec4 c = u.y < 0.5 && scars < 0.5 ? texture(fingers, u) : texture(tex, u);      // the palm of one picture (no scars), the fingers of the other (no ink)
	if (raw < 0.012) c.a *= step(length((vec2(u.x, raw) - vec2(0.404, 0.046)) * vec2(1.0, 1.1)), 0.050);      // the picture cuts the longest finger off; round it
	if (u.x < 0.004 || u.x > 0.996) c.a = 0.0;
	return c;
}
vec2 spin(vec2 u, float a, float z) {
	vec2 d = (u - WRIST) / z;
	return WRIST + vec2(d.x * cos(a) - d.y * sin(a), d.x * sin(a) + d.y * cos(a));
}
void vertex() {
	float tip = clamp((0.55 - UV.y) / 0.32, 0.0, 1.0);                 // fingers come towards him, the palm is hollow
	float k = curl + 0.22 * mad * sin(TIME * 1.7 + UV.x * 9.0 + late);
	VERTEX.z += tip * tip * k * 0.16 + 0.05 * pow(abs(UV.x - 0.5) * 2.0, 2.0) * step(UV.y, 1.0);
	VERTEX.y -= tip * tip * k * 0.05;
	VERTEX.x += mad * 0.010 * sin(TIME * 2.1 + UV.y * 8.0 + late);
}
void fragment() {
	vec2 u = vec2(side > 0.0 ? UV.x : 1.0 - UV.x, UV.y);
	u = (u - vec2(0.5, 0.0)) * 2.38 + vec2(0.5, -0.56);      // room round the hand for the others
	u += mad * 0.018 * vec2(sin(u.y * 14.0 + TIME * 2.0 + late), cos(u.x * 11.0 - TIME * 1.6));
	vec4 c = vec4(0.0);
	float deep = 0.0;
	for (int i = 5; i >= 0; i--) {                                      // from the farthest to his own
		float k = float((i + 1) / 2), s = i % 2 == 0 ? 1.0 : -1.0;
		float grown = clamp(mad * 3.4 - k * 0.55, 0.0, 1.0);
		if (i > 0 && grown <= 0.0) continue;
		float a = i == 0 ? 0.0 : s * k * grown * (0.30 + 0.07 * sin(TIME * 0.9 + k * 2.0 + late));
		vec4 h = hand(spin(u, a, i == 0 ? 1.0 : 1.0 + 0.05 * k * grown));
		if (h.a > 0.5) { c = h; deep = i == 0 ? 0.0 : k; }
	}
	if (c.a < 0.5) discard;
	vec3 col = c.rgb;
	if (mad > 0.0) {
		float w = TIME * 1.1 + late + deep * 1.7 + u.y * 5.0;                // wedding red, jade, old gold, and the blue of a drowned man
		vec3 hue = mix(mix(vec3(2.3, 0.22, 0.14), vec3(0.25, 1.55, 0.70), 0.5 + 0.5 * sin(w)), mix(vec3(2.1, 1.25, 0.25), vec3(0.35, 0.55, 1.7), 0.5 + 0.5 * sin(w * 0.7 + 1.0)), 0.5 + 0.5 * sin(w * 0.43 + 2.0));
		float y = dot(col, vec3(0.35, 0.5, 0.15));
		col = mix(col, y * hue, clamp(mad * (0.30 + 0.26 * deep), 0.0, 0.88)) * (1.0 - 0.16 * deep);
		if (deep < 0.5) {                                                // something looks out of the palm
			vec2 q = (u - vec2(0.505, 0.69)) / 0.50 + 0.5;
			q += 0.03 * vec2(sin(q.y * 9.0 + TIME * 1.3), cos(q.x * 8.0 + TIME));
			float t = mod(TIME * 0.62 + late, 4.0);
			vec4 a = t < 1.0 ? texture(sight0, q) : t < 2.0 ? texture(sight1, q) : t < 3.0 ? texture(sight2, q) : texture(sight3, q);
			float f = fract(t), there = smoothstep(0.0, 0.25, f) * smoothstep(1.0, 0.78, f);
			float edge = smoothstep(0.50, 0.40, length(q - 0.5));
			col = mix(col, a.rgb * 0.62, a.a * there * edge * smoothstep(0.2, 0.5, mad));
		}
	}
	col *= dim;
	ALBEDO = col;
	EMISSION = col * glow;
	ROUGHNESS = 1.0;
}

shader_type spatial;
// Scene 39: the rock itself, touched by a sound. Laid over the stone of the cave; r = where it began and how far it has run.
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform vec4 r[6];
uniform vec4 hue[6];
varying vec3 w;
varying vec3 n;
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	POSITION = PROJECTION_MATRIX * vec4((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz * 0.975, 1.0);        // a little before the stone, which trembles at night
}
float hash(vec3 p) { p = fract(p * 0.3183 + vec3(0.1, 0.27, 0.43)); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float blot(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void fragment() {
	vec3 c = vec3(0.0);
	float grain = 0.35 + 0.95 * blot(w * 4.5);                  // rough stone, not a pattern
	for (int i = 0; i < 6; i++) {
		if (hue[i].a <= 0.0) continue;
		float d = distance(w, r[i].xyz);
		float front = smoothstep(r[i].w + 0.05, r[i].w - 0.10, d);
		float tail = exp(-max(0.0, r[i].w - d) * 0.38);
		vec3 to = normalize(r[i].xyz + vec3(0.0, 0.6, 0.0) - w);
		c += hue[i].rgb * hue[i].a * front * (0.30 * tail + 0.85 * smoothstep(r[i].w - 0.55, r[i].w, d)) * (0.35 + 0.65 * abs(dot(n, to)));
	}
	c *= grain;
	float m = max(c.r, max(c.g, c.b));                          // many taps at once add up: never brighter than a pale stone
	if (m > 0.09) c *= (0.09 + 0.10 * (1.0 - exp(-(m - 0.09) / 0.22))) / m;
	ALBEDO = c;
}

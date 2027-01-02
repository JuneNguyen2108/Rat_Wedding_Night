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
void fragment() {
	vec3 c = vec3(0.0);
	float grain = 0.55 + 0.45 * abs(sin(w.x * 7.0 + 2.0 * sin(w.y * 5.0)) * sin(w.z * 6.0 + w.y * 3.0));
	for (int i = 0; i < 6; i++) {
		if (hue[i].a <= 0.0) continue;
		float d = distance(w, r[i].xyz);
		float front = smoothstep(r[i].w + 0.05, r[i].w - 0.10, d);
		float tail = exp(-max(0.0, r[i].w - d) * 0.38);
		vec3 to = normalize(r[i].xyz + vec3(0.0, 0.6, 0.0) - w);
		c += hue[i].rgb * hue[i].a * front * (0.30 * tail + 0.85 * smoothstep(r[i].w - 0.55, r[i].w, d)) * (0.35 + 0.65 * abs(dot(n, to)));
	}
	ALBEDO = c * grain;
}

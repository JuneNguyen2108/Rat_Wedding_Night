shader_type canvas_item;
// A red wedding cloth drawn down over the eyes: it hangs in folds, and what is bright behind it still shows.
uniform float drop = 0.0;         // 0 above the head, 1 down to the chin
uniform float near = 0.0;         // how much light stands behind it
uniform float stir = 0.0;         // it moves with him
uniform vec2 size = vec2(480.0, 360.0);
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 uv = (floor(UV * size) + 0.5) / size;
	float sway = 0.012 * sin(uv.y * 5.0 + stir * 2.1) + 0.006 * sin(uv.y * 13.0 - stir * 3.0);
	float x = uv.x + sway * uv.y;
	float fold = 0.5 + 0.28 * sin(x * 23.0 + 1.5 * sin(x * 7.0)) + 0.16 * sin(x * 61.0 + uv.y * 3.0) + 0.06 * sin(uv.y * 9.0 + x * 15.0);
	float edge = drop * 1.12 - 0.05 * sin(x * 23.0 + 1.0) - 0.03 * sin(x * 9.0 + stir);
	if (uv.y > edge) discard;
	float weave = 0.90 + 0.10 * step(0.5, fract(uv.x * size.x * 0.5)) * step(0.5, fract(uv.y * size.y * 0.5));
	float hem = smoothstep(edge - 0.030, edge - 0.024, uv.y) * (1.0 - smoothstep(edge - 0.012, edge - 0.006, uv.y));
	vec3 c = mix(vec3(0.10, 0.008, 0.006), vec3(0.50, 0.045, 0.025), fold * (0.35 + 0.65 * near)) * weave;
	c = mix(c, vec3(0.62, 0.44, 0.12) * (0.3 + 0.7 * near), hem);
	c += (h(floor(UV * size) + floor(stir * 12.0)) - 0.5) * 0.02;
	COLOR = vec4(c, mix(0.96, 0.74, fold * near));
}

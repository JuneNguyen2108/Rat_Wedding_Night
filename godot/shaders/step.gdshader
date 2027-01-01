shader_type spatial;
// Wet prints of feet that nobody is standing in (steps.gd). COLOR.a = how fresh, COLOR.r = 0 paw, 1 a shoe.
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform vec3 wet : source_color = vec3(0.20, 0.19, 0.165);
varying vec4 tint;
void vertex() { tint = COLOR; VERTEX.y += 0.004; }
float blob(vec2 p, vec2 c, vec2 r) { vec2 q = (p - c) / r; return 1.0 - smoothstep(0.72, 1.0, length(q)); }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float paw = blob(p, vec2(0.0, 0.34), vec2(0.34, 0.42));
	for (int i = 0; i < 4; i++) paw = max(paw, blob(p, vec2(-0.48 + 0.32 * float(i), -0.34 - 0.16 * (1.0 - abs(float(i) - 1.5) / 1.5)), vec2(0.13, 0.26)));
	float shoe = max(blob(p, vec2(0.0, -0.28), vec2(0.36, 0.52)), blob(p, vec2(0.0, 0.58), vec2(0.27, 0.30)));
	ALBEDO = wet;
	ALPHA = mix(paw, shoe, step(0.5, tint.r)) * tint.a;
}

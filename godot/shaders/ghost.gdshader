shader_type spatial;
// Hồn làng: pale, see-through, glowing at the edges, fading out towards the feet, flickering slowly.
render_mode blend_add, unshaded, cull_back, depth_draw_never;

uniform vec3 tint : source_color = vec3(0.55, 0.7, 0.85);
uniform float strength = 0.55;
uniform float feet_fade = 0.6;       // metres above the base where the body becomes solid
uniform float flicker = 0.0;         // set by the script (0..1)

varying float h;

void vertex() {
	h = VERTEX.y;
	VERTEX.x += sin(TIME * 1.3 + VERTEX.y * 3.0) * 0.015 * smoothstep(1.0, 0.0, VERTEX.y);
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	float feet = smoothstep(0.0, feet_fade, h);
	float bands = 0.75 + 0.25 * sin(h * 22.0 - TIME * 2.0);
	float a = (0.12 + rim * 0.9) * feet * bands * strength * (1.0 - flicker * 0.7);
	ALBEDO = tint * a;
	EMISSION = tint * a * 1.5;
}

shader_type spatial;
// Hồn làng (playtest 2026-10-10: "not scary"): each part has its own look (set by ghost.gd from the material name):
// grey-blue see-through skin with a cold rim, a dirty white robe whose torn hem dissolves into mist, near-solid black
// hair that sways, one glowing eye. `fade` (0..1) is the whole ghost's presence: the script flickers it and blinks it
// out for a moment when the ghost "skips".
render_mode blend_mix, unshaded, cull_disabled, depth_draw_always;   // parts hide each other properly (hair over the face)

uniform vec3 albedo : source_color = vec3(0.6, 0.6, 0.58);
uniform float alpha = 0.6;
uniform vec3 rim_color : source_color = vec3(0.45, 0.65, 0.9);
uniform float rim = 0.8;
uniform float glow = 0.0;              // emissive parts (the eye)
uniform float sway = 0.0;              // hair / cloth movement (metres)
uniform float hem = 0.0;               // dissolve the bottom (robe): world metres above the feet where it is whole
uniform float fade = 1.0;
uniform float base_y = 0.0;            // the ghost's feet (world y), set by the script

varying vec3 wpos;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

void vertex() {
	if (sway > 0.0) {
		float k = clamp(-VERTEX.y * 1.5, 0.0, 1.0);    // strands move more towards their tips (below the pivot)
		VERTEX.x += sin(TIME * 0.9 + VERTEX.y * 4.0) * sway * k;
		VERTEX.z += cos(TIME * 0.7 + VERTEX.y * 3.0) * sway * 0.6 * k;
	}
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float r = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.0);
	float a = alpha + r * rim * 0.5;
	if (hem > 0.0) {
		float h = wpos.y - base_y;
		float n = noise(wpos.xz * 14.0 + vec2(0.0, TIME * 0.4)) * 0.5 + noise(vec2(wpos.x * 30.0, h * 8.0 - TIME * 0.6)) * 0.5;
		float edge = smoothstep(hem * 0.25, hem, h + (n - 0.5) * hem * 0.8);
		if (edge < 0.02) discard;
		a *= edge;
	}
	a *= fade;
	if (a < 0.02) discard;
	ALBEDO = albedo + rim_color * r * rim + albedo * glow;
	ALPHA = clamp(a, 0.0, 1.0);
}

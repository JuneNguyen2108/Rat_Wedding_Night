shader_type spatial;
// A smell as a rat knows it (scent.gd): wisps that creep along the way it was carried, seen through everything.
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_test_disabled, depth_draw_never;
uniform vec3 tint : source_color = vec3(1.0, 0.72, 0.3);
uniform float strong = 1.0;
varying float seed;
varying float way;
void vertex() {
	seed = INSTANCE_CUSTOM.x;
	way = INSTANCE_CUSTOM.y;
	float t = TIME * (0.25 + 0.2 * seed) + seed * 40.0;
	vec3 c = MODEL_MATRIX[3].xyz + vec3(sin(t * 1.3), 0.5 * sin(t * 1.9 + 1.0), cos(t)) * 0.16;
	mat4 b = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(c, 1.0));
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * b * mat4(vec4(s, 0, 0, 0), vec4(0, s, 0, 0), vec4(0, 0, s, 0), vec4(0, 0, 0, 1));
}
void fragment() {
	vec2 q = UV - 0.5;
	float a = smoothstep(0.5, 0.05, length(q * vec2(1.0, 1.7) + 0.10 * vec2(0.0, sin(UV.x * 9.0 + TIME * 1.7 + seed * 20.0))));
	float flow = 0.55 + 0.45 * sin(way * 1.6 - TIME * 3.2);
	float d = length(VERTEX);
	ALBEDO = tint * a * (0.25 + 0.75 * flow) * strong * smoothstep(0.3, 1.2, d) * (1.0 - 0.8 * smoothstep(9.0, 30.0, d));
}

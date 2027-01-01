shader_type spatial;
// The sky over the valley: two colours, slow cloud, brighter on one side. Hard pixels like everything else.
render_mode unshaded, cull_front, fog_disabled, shadows_disabled, depth_draw_never;
uniform sampler2D cloud : filter_nearest, repeat_enable;
uniform vec3 low : source_color = vec3(0.85, 0.85, 0.82);
uniform vec3 high : source_color = vec3(0.72, 0.75, 0.75);
uniform vec3 side : source_color = vec3(0.9, 0.8, 0.5);
uniform float side_k = 0.0;
uniform float cover = 0.5;
varying vec3 way;
void vertex() { way = normalize(VERTEX); }
void fragment() {
	vec3 d = normalize(way);
	float h = clamp(d.y, 0.0, 1.0);
	vec3 c = mix(low, high, pow(h, 0.55));
	c += side * side_k * pow(max(0.0, dot(normalize(vec2(d.x, d.z)), vec2(-1.0, 0.0))), 2.0) * exp(-h * 5.0);
	float k = texture(cloud, d.xz / (h + 0.25) * 0.22 + vec2(TIME * 0.0012, 0.0)).r;
	c *= 1.0 + (k - 0.5) * cover * smoothstep(0.03, 0.35, h);
	c = floor(sqrt(max(c, vec3(0.0))) * 64.0 + 0.5) / 64.0;
	ALBEDO = c * c;
}

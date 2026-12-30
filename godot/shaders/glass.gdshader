shader_type spatial;
// The face of a mirror: the picture of the reversed camera, dirty glass on top.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D view : source_color, filter_nearest;
uniform vec3 tint = vec3(0.86, 0.92, 0.88);
void fragment() {
	vec2 u = vec2(1.0 - UV.x, UV.y);
	float dirt = fract(sin(dot(floor(UV * 70.0), vec2(12.98, 78.2))) * 43758.5) * 0.05;
	ALBEDO = texture(view, u).rgb * tint * (1.0 - 0.35 * pow(length(UV - 0.5) * 1.3, 3.0)) + dirt * 0.4;
}

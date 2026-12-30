shader_type spatial;
// Things that come out of the walls when his head is gone: red papers, faces in the damp, a crowd in the puddles.
render_mode blend_mix, cull_disabled, shadows_disabled, depth_draw_never, diffuse_lambert, specular_disabled;
#include "body.gdshaderinc"
uniform sampler2D tex : source_color, filter_nearest, repeat_disable;
uniform float from = 0.5;            // appears at this much, fully there a little later
uniform float shy = 0.0;             // only at the edge of the eye
uniform float puddle = 0.0;          // shows what the water gives back instead of its own picture
void vertex() { POSITION = stand(VERTEX, MODEL_MATRIX, VIEW_MATRIX, MODELVIEW_MATRIX, PROJECTION_MATRIX, TIME, 1.0, 0.975, false); }
void fragment() {
	float a = smoothstep(from, from + 0.14, sights);
	if (puddle > 0.5) {
		vec3 d = normalize((INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz);
		vec2 u = vec2(fract(atan(d.x, d.z) / 6.2832 * 7.0 + sin(TIME * 0.4) * 0.01), 1.0 - clamp((-d.y / max(0.05, length(d.xz)) - 0.12) / 0.75, 0.0, 1.0));
		float who = texture(tex, u).a;
		vec2 q = UV * 2.0 - 1.0;
		float edge = smoothstep(1.0, 0.75, length(q + 0.10 * sin(q.yx * 7.0)));
		ALBEDO = vec3(0.0);
		EMISSION = mix(vec3(0.42, 0.05, 0.03), vec3(0.008, 0.004, 0.005), who);
		ALPHA = edge * a * 0.95;
	} else {
		vec4 c = texture(tex, UV);
		if (shy > 0.5) a *= smoothstep(0.10, 0.32, length(SCREEN_UV - 0.5));
		ALBEDO = c.rgb;
		EMISSION = c.rgb * 0.85 * (1.0 - shy);
		ALPHA = c.a * a;
	}
	ROUGHNESS = 1.0;
}

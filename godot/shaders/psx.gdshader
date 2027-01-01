shader_type spatial;
// Surface look: hard pixels, painted corner shade in vertex colours, vertices that tremble more as night comes.
render_mode cull_disabled, diffuse_lambert, specular_disabled;
#include "web.gdshaderinc"
#include "body.gdshaderinc"
uniform float alive = 0.0;        // walls and ground that breathe and flow when his head is gone
uniform sampler2D tex : source_color, filter_nearest_mipmap_anisotropic, repeat_enable;
uniform float cut = 0.0;          // see-through textures; 2 = leaves, which keep their mass far away
uniform float sway = 0.0;         // how far wind bends a plant one metre up
uniform float glow = 0.0;         // lit by itself (outside views)
uniform vec3 glow_tint : source_color = vec3(1.0);
uniform vec2 shift = vec2(0.0);   // which of the four painted faces
uniform float wet = 0.0;          // water lying in the ruts gives back the light of the sky or the lanterns
uniform vec3 wet_tint : source_color = vec3(0.5, 0.08, 0.05);
uniform float black = 0.0;       // only his outline is left (lids.gd)
uniform float blush = 0.0;       // a face that goes red: the cheeks most
uniform vec2 slide = vec2(0.0);   // scenery that runs past a window
void vertex() {
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	if (determinant(mat3(MODEL_MATRIX)) < 0.0) NORMAL = -NORMAL;          // mirrored (the lane that begins again): or it is dark on the lit side
#endif
	if (sway > 0.0) {
		vec3 w = MODEL_MATRIX[3].xyz;
		float up = max(VERTEX.y, 0.0);
		VERTEX.xz += sway * min(up * up, up) * vec2(sin(TIME * 1.25 + w.x * 0.35 + w.z * 0.22) + 0.4 * sin(TIME * 3.1 + w.x * 1.7), 0.6 * cos(TIME * 1.05 + w.z * 0.4));
	}
	POSITION = stand(VERTEX, MODEL_MATRIX, VIEW_MATRIX, MODELVIEW_MATRIX, PROJECTION_MATRIX, TIME, alive, 1.0, IN_SHADOW_PASS);
}
void fragment() {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	if (determinant(mat3(MODEL_MATRIX)) < 0.0) NORMAL = -NORMAL;          // the same for the browser; earlier, and the walls would shade themselves
#endif
	vec2 flow = alive * smoothstep(0.35, 0.95, trip) * 0.085 * vec2(sin(UV.y * 5.0 + TIME * 0.9) + 0.5 * sin(UV.y * 11.0 - TIME * 0.6), cos(UV.x * 6.0 + TIME * 0.7));
	vec4 c = texture(tex, UV + shift + slide + flow);
	if (cut > 0.5 && c.a < (cut > 1.5 ? 0.30 : 0.5)) discard;
	vec3 a = c.rgb * COLOR.rgb;
	if (blush > 0.0) {
		vec2 f = fract((UV + shift) * 2.0);
		vec2 q = vec2((abs(f.x - 0.5) - 0.27) / 0.15, (f.y - 0.58) / 0.11);
		a = mix(a, a * vec3(1.22, 0.50, 0.46), blush * (0.22 + 0.78 * exp(-dot(q, q))));
	}
	ALBEDO = a * (1.0 - glow);
	EMISSION = c.rgb * glow_tint * glow;
	if (wet > 0.0) {
		float water = smoothstep(0.0, 0.05, c.b - c.r + 0.02);
		float edge = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 2.0);
		float ripple = 0.75 + 0.25 * sin(UV.x * 90.0 + TIME * 2.0) * sin(UV.y * 70.0 - TIME * 1.4);
		EMISSION += wet_tint * wet * water * (0.15 + edge) * ripple;
	}
	ALBEDO *= 1.0 - black;
	EMISSION *= 1.0 - black;
	ROUGHNESS = 1.0;
}

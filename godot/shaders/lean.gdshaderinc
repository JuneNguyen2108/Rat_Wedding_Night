// The browser's version of psx.gdshader for surfaces that were joined (tools/web_lean.gd): the texture is one sheet of a stack. UV2 = sheet, and below which alpha there is a hole.
#include "web.gdshaderinc"
#include "body.gdshaderinc"
uniform float alive = 0.0;
uniform float black = 0.0;
uniform sampler2DArray tex : source_color, filter_nearest_mipmap_anisotropic, repeat_enable;
varying flat vec2 sheet;
void vertex() {
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	if (determinant(mat3(MODEL_MATRIX)) < 0.0) NORMAL = -NORMAL;          // mirrored (the lane that begins again): or it is dark on the lit side
#endif
	sheet = vec2(floor(UV2.x + 0.5), UV2.y);
	POSITION = stand(VERTEX, MODEL_MATRIX, VIEW_MATRIX, MODELVIEW_MATRIX, PROJECTION_MATRIX, TIME, alive, 1.0, IN_SHADOW_PASS);
}
void fragment() {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	if (determinant(mat3(MODEL_MATRIX)) < 0.0) NORMAL = -NORMAL;          // the same for the browser; earlier, and the walls would shade themselves
#endif
	vec2 flow = alive * smoothstep(0.35, 0.95, trip) * 0.085 * vec2(sin(UV.y * 5.0 + TIME * 0.9) + 0.5 * sin(UV.y * 11.0 - TIME * 0.6), cos(UV.x * 6.0 + TIME * 0.7));
	vec4 c = texture(tex, vec3(UV + flow, sheet.x));
#ifdef HOLES
	if (c.a < sheet.y) discard;
#endif
	ALBEDO = c.rgb * COLOR.rgb * (1.0 - black);
	ROUGHNESS = 1.0;
}

shader_type spatial;
// The browser's people: eleven parts in one mesh (tools/web_lean.gd). COLOR.a = part, UV2 = sheet of the stack and kind (0 solid, 0.5 with holes, 2 a face).
render_mode cull_disabled, diffuse_lambert, specular_disabled;
#include "web.gdshaderinc"
#include "body.gdshaderinc"
uniform sampler2DArray tex : source_color, filter_nearest_mipmap_anisotropic, repeat_enable;
uniform vec4 bones[33];
uniform vec2 shift = vec2(0.0);   // which of the four painted faces
uniform float blush = 0.0;
uniform float black = 0.0;
uniform float alive = 0.0;
varying flat vec2 sheet;
void vertex() {
	int k = int(COLOR.a * 15.0 + 0.5) * 3;
	vec4 v = vec4(VERTEX, 1.0);
	VERTEX = vec3(dot(bones[k], v), dot(bones[k + 1], v), dot(bones[k + 2], v));
	NORMAL = vec3(dot(bones[k].xyz, NORMAL), dot(bones[k + 1].xyz, NORMAL), dot(bones[k + 2].xyz, NORMAL));
	sheet = vec2(floor(UV2.x + 0.5) + (UV2.y > 1.0 ? shift.x * 2.0 + shift.y * 4.0 : 0.0), UV2.y);
	POSITION = stand(VERTEX, MODEL_MATRIX, VIEW_MATRIX, MODELVIEW_MATRIX, PROJECTION_MATRIX, TIME, alive, 1.0, IN_SHADOW_PASS);
}
void fragment() {
	bool face = sheet.y > 1.0;
	vec4 c = texture(tex, vec3(face ? clamp(UV, 0.004, 0.996) : UV, sheet.x));
	if (!face && c.a < sheet.y) discard;
	vec3 a = c.rgb * COLOR.rgb;
	if (face && blush > 0.0) {
		vec2 q = vec2((abs(UV.x - 0.5) - 0.27) / 0.15, (UV.y - 0.58) / 0.11);
		a = mix(a, a * vec3(1.22, 0.50, 0.46), blush * (0.22 + 0.78 * exp(-dot(q, q))));
	}
	ALBEDO = a * (1.0 - black);
	ROUGHNESS = 1.0;
}

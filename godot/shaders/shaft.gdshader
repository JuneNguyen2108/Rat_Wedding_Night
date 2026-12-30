shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.78, 0.45);
uniform float power = 0.1;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
const float SHARE = 0.12;       // the browser adds light on top of finished colours
#else
const float SHARE = 1.0;
#endif
void fragment() { ALBEDO = tint * power * SHARE * smoothstep(0.0, 0.15, UV.x) * smoothstep(1.0, 0.85, UV.x) * (1.0 - UV.y) * (0.75 + 0.25 * sin(UV.x * 50.0)); }

// Only for the demo in the browser: its renderer adds every light with a shadow on top of the finished colours, so the sun comes out far too strong.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
void light() {
	DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? 0.45 : 1.0);
}
#endif

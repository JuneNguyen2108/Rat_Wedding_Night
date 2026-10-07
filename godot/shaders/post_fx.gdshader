shader_type canvas_item;
// Full-screen finishing pass (cheap, all presets): vignette, film grain, slight chromatic aberration,
// lightning flash and the Blood Moon "gaze" red pulse.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float vignette = 0.42;
uniform float grain = 0.045;
uniform float aberration = 0.0015;
uniform vec3 tint = vec3(1.0);
uniform float red_pulse = 0.0;      // 0..1 Ông Mèo's gaze
uniform float flash = 0.0;          // 0..1 lightning

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 d = uv - 0.5;
	float r2 = dot(d, d);
	vec2 off = d * aberration * (1.0 + r2 * 4.0);
	vec3 c;
	c.r = texture(screen_tex, uv + off).r;
	c.g = texture(screen_tex, uv).g;
	c.b = texture(screen_tex, uv - off).b;
	c *= tint;
	c += flash * vec3(0.55, 0.6, 0.7) * (0.6 + 0.4 * c);
	float v = smoothstep(0.85, 0.15, r2 * (1.0 + vignette * 2.2));
	c *= mix(1.0, v, vignette * 1.6);
	c = mix(c, c * vec3(1.35, 0.35, 0.3) + vec3(0.08, 0.0, 0.0), red_pulse * (0.35 + r2 * 1.5));
	float n = hash(uv * vec2(1920.0, 1080.0) + fract(TIME * 7.13) * 91.0) - 0.5;
	c += n * grain * (1.0 - c * 0.5);
	COLOR = vec4(c, 1.0);
}

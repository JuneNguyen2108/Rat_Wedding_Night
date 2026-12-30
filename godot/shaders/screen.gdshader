shader_type canvas_item;
// The 480 x 360 picture: 15-bit colour with ordered dither; tape wear grows with night.
global uniform float night;
global uniform float trip;           // 0 to 1: drink first, then worse
uniform vec2 size = vec2(480.0, 360.0);   // the film is printed finer: 960 x 720
uniform float drops = 0.0;        // water on the face
uniform float warmth = 0.0;       // steam of hot tea
uniform float beat = 0.0;         // one blow of a drum
uniform float lids = 0.0;         // eyes that close by themselves
uniform float ink = 0.0;          // the picture as a print on shell paper: 1 red, 2 red and yellow, 3 with green, 4 with the black lines, 5 paper only
uniform float stamp = 1.0;        // how much of the ink has taken
uniform float sweep = -1.0;       // a lamp carried over bare paper
uniform float wood = 0.0;         // the back of the block, on its way down
uniform sampler2D plate : source_color, filter_linear, repeat_disable;
uniform float plate_on = 0.0;
uniform float tear = 0.0;         // four claws
uniform float through = 0.0;      // and through the longest cut
uniform sampler2D trail : filter_nearest;
uniform sampler2D view : source_color, filter_nearest;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
vec3 shell(vec2 p) {              // paper with ground shell in it: it glitters when a light goes over it
	vec3 c = vec3(0.90, 0.82, 0.64) * (0.93 + 0.07 * n2(p * 0.02) + 0.05 * (n2(p * vec2(0.5, 0.06)) - 0.5));
	return c + step(0.988, h(floor(p * 0.7))) * vec3(0.09, 0.09, 0.10);
}
float claws(vec2 p) {             // three long and one short
	float m = 0.0;
	for (int i = 0; i < 4; i++) {
		float k = float(i), top = 0.02 + 0.05 * k, len = i == 3 ? 0.40 : 0.92;
		float go = clamp(tear * 4.6 - k * 0.28, 0.0, 1.0) * len;
		float v = (p.y - top) / len;
		float mid = 0.27 + 0.145 * k + 0.10 * v + 0.012 * sin(v * 9.0 + k * 2.0) + 0.006 * (n2(vec2(p.y * 60.0, k)) - 0.5);
		float w = 0.021 * sin(clamp(v, 0.0, 1.0) * 3.1) * (i == 1 ? 1.35 : 1.0) * step(p.y, top + go);
		m = max(m, smoothstep(0.0, 0.0022, w - abs(p.x - mid)));
	}
	return m;
}
vec3 print_of(vec2 uv, vec2 px) {
	vec2 s = 1.0 / size;
	vec3 a = texture(view, uv).rgb;
	float y = pow(dot(a, vec3(0.34, 0.50, 0.16)), 0.62);
	float take = smoothstep(0.0, 0.16, stamp * 1.25 - 0.9 * n2(px * 0.022) - 0.12 * n2(px * 0.4));
	float cut = 0.055 * (n2(px * vec2(0.05, 0.9)) - 0.5) + 0.03 * (n2(px * 0.6) - 0.5);      // the grain of the block eats at every edge
	float dry = step(0.93, n2(px * vec2(0.018, 0.75) + 7.0)) * step(0.35, n2(px * 0.03));
	vec3 paper = shell(px), c = paper;
	float t = y + cut;
	float y2 = pow(dot(texture(view, uv + s * vec2(2.0, 1.0)).rgb, vec3(0.34, 0.50, 0.16)), 0.62) + cut;      // each colour is a little out of its place
	vec3 red = vec3(0.66, 0.11, 0.07), yellow = vec3(0.89, 0.62, 0.16), green = vec3(0.20, 0.36, 0.20), dark = vec3(0.13, 0.08, 0.07);
	float hot = step(0.06, a.r - max(a.g, a.b)), full = 1.0 - dry;
	if (ink > 4.5) return paper;
	if (ink < 1.5) {
		c = mix(c, red, step(t, 0.47) * full * take);
		c = mix(c, red * 0.36, step(t, 0.23) * take);
	} else if (ink < 2.5) {
		c = mix(c, yellow, step(y2, 0.68) * full * take);
		c = mix(c, red, step(t, 0.40) * full * take);
		c = mix(c, red * 0.34, step(t, 0.20) * take);
	} else {
		c = mix(c, yellow, step(y2, 0.70) * step(0.50, y2 + 0.10 * (1.0 - hot)) * full * take);
		c = mix(c, green, step(t, 0.52) * full * take);
		c = mix(c, red, step(t, 0.62) * hot * full * take);
		c = mix(c, dark, step(t, 0.19) * take);
	}
	if (ink > 3.5) {
		float e = 0.0;
		for (int i = 0; i < 4; i++) { vec2 q = vec2(i < 2 ? (i == 0 ? 1.0 : -1.0) : 0.0, i > 1 ? (i == 2 ? 1.0 : -1.0) : 0.0) * 1.5 * s; e += abs(pow(dot(texture(view, uv + q).rgb, vec3(0.34, 0.50, 0.16)), 0.62) - y); }
		c = mix(c, dark, smoothstep(0.16, 0.26, e + cut) * take);
	}
	return c;
}
void fragment() {
	float wear = smoothstep(0.25, 1.0, night);
	vec2 px = floor(UV * size);
	float t = floor(TIME * 24.0);
	float slip = step(0.985 - 0.02 * wear, h(vec2(floor(px.y / 7.0), t))) * wear * 5.0 * (h(vec2(t, px.y)) - 0.3);
	slip += wear * smoothstep(0.955, 1.0, UV.y) * 14.0 * (h(vec2(px.y, t)) - 0.4);
	vec2 run = vec2(px.x * 0.055, px.y * 0.022 - TIME * 0.9);
	float d = smoothstep(0.62, 1.0, h(floor(run)) ) * drops;
	vec2 bend = (fract(run) - 0.5) * vec2(26.0, 12.0) * d;
	vec2 uv = (px + 0.5 + vec2(slip, 0.0) + bend) / size;
	uv = mix(uv, 0.5 + (uv - 0.5) * 0.93, beat);
	float drunk = smoothstep(0.15, 0.5, trip), gone = smoothstep(0.5, 0.85, trip), mad = smoothstep(0.78, 1.0, trip);
	uv += vec2(sin(uv.y * 7.0 + TIME * 1.3), cos(uv.x * 6.0 + TIME * 1.1)) * (0.004 * drunk + 0.010 * gone);
	uv = 0.5 + (uv - 0.5) * (1.0 - 0.05 * drunk - 0.03 * gone * sin(TIME * 0.9));
	vec2 s = vec2(1.0 / size.x, 0.0);
	vec3 c = texture(view, uv).rgb;
	float b = 1.0 + 2.0 * wear;
	vec3 soft = (texture(view, uv - s * b).rgb + texture(view, uv + s * b).rgb + texture(view, uv - s * 2.0 * b).rgb + c) * 0.25;
	float y = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(c, y + (soft - dot(soft, vec3(0.299, 0.587, 0.114))), 0.75 * wear);          // colour bleeds, light stays sharp
	if (trip > 0.001) {
		vec2 two = vec2(sin(TIME * 0.9) * 0.030, cos(TIME * 0.63) * 0.010) * (drunk + gone * 0.7);
		c = mix(c, texture(view, uv + two).rgb, 0.42 * drunk);
		vec2 rim = (UV - 0.5) * 0.032 * gone;
		c.r = mix(c.r, texture(view, uv + rim + two * 0.5).r, gone * 0.8);
		c.b = mix(c.b, texture(view, uv - rim).b, gone * 0.8);
		vec3 past = texture(trail, UV).rgb;
		c = mix(c, max(c, past * 0.96), 0.55 * drunk);
		float g = dot(c, vec3(0.299, 0.587, 0.114));
		c = mix(vec3(g), c, 1.0 + 0.30 * smoothstep(0.0, 0.2, trip) + 0.15 * gone);
		c *= 1.0 + 0.75 * gone;
		vec3 sick = mix(vec3(1.30, 0.80, 0.72), vec3(0.66, 1.22, 0.70), 0.5 + 0.5 * sin(TIME * 0.8));
		c = mix(c, c * sick, 0.75 * mad + 0.18 * gone);
	}
	c.r = mix(c.r, texture(view, uv - s * 2.0).r, 0.35 * wear);
	c += (h(px + t * 7.0) - 0.5) * (0.012 + 0.085 * wear);
	c *= 1.0 - 0.16 * wear * mod(px.y, 2.0);
	c *= 1.0 - (0.18 + 0.35 * wear) * pow(length(UV - 0.5) * 1.35, 3.0);
	c += d * 0.10 + drops * 0.05;
	c = mix(c, c * vec3(1.10, 1.0, 0.86) + 0.05, warmth * 0.8);
	c = mix(c, c * vec3(1.0, 0.72, 0.66), beat);
	if (lids > 0.0) {
		float eye = (1.0 - lids) * 0.62 * (1.0 - 0.75 * pow(abs(UV.x - 0.5) * 2.0, 2.0) * lids);
		c *= smoothstep(eye + 0.01, eye - 0.10, abs(UV.y - 0.5));
	}
	if (ink > 0.5) {
		vec2 q = UV;
		vec2 eye = vec2(0.462, 0.50);                                       // the middle of the longest cut
		float z = 1.0 + 26.0 * through * through * through;
		q = eye + (q - eye) / z;
		vec2 p2 = floor(q * size);
		c = print_of((p2 + 0.5) / size, p2);
		vec4 l = texture(plate, q);
		float take = smoothstep(0.0, 0.12, plate_on * 1.2 - 0.7 * n2(p2 * 0.03) - 0.2 * n2(p2 * 0.4));
		c = mix(c, l.rgb * (0.94 + 0.1 * n2(p2 * 0.3)), l.a * take);
		c *= 1.0 - 0.35 * pow(length(UV - 0.5) * 1.3, 3.0);
		if (sweep > -0.5) {
			float lamp = exp(-pow((UV.x - sweep) / 0.24, 2.0) - pow((UV.y - 0.46) / 0.5, 2.0));
			float spark = step(0.985, h(floor(p2 * 0.7) + 3.0)) * step(0.55, fract(h(floor(p2 * 0.7)) * 9.0 + sweep * 5.0));
			c = c * vec3(1.0, 0.80, 0.55) * lamp + spark * lamp * 0.5;
		}
		if (tear > 0.0) {
			float m = claws(q), lip = claws(q - vec2(0.0045, 0.004));
			vec3 outside = mix(vec3(0.62, 0.70, 0.74), vec3(0.90, 0.93, 0.94), 0.6 * n2(q * vec2(5.0, 9.0) + TIME * 0.12) + 0.5 * q.y);
			c = mix(c, vec3(0.96, 0.92, 0.84), clamp(lip - m, 0.0, 1.0));
			c = mix(c, outside, m);
			c = mix(c, vec3(0.93, 0.95, 0.96), smoothstep(0.75, 1.0, through));
		}
		c = mix(c, vec3(0.10, 0.062, 0.045) * (0.75 + 0.5 * n2(px * vec2(0.01, 0.5))), wood);
	}
	int i = int(mod(px.x, 4.0)) + int(mod(px.y, 4.0)) * 4;
	const float B[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	c = floor(clamp(c, 0.0, 1.0) * 31.0 + (B[i] + 0.5) / 16.0) / 31.0;
	COLOR = vec4(c, 1.0);
}

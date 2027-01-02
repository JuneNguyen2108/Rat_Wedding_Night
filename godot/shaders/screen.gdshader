shader_type canvas_item;
// The 480 x 360 picture: 15-bit colour with ordered dither; tape wear grows with night.
global uniform float night;
global uniform float trip;           // 0 to 1: drink first, then worse
uniform vec2 size = vec2(480.0, 360.0);   // the film is printed finer: 960 x 720
uniform float drops = 0.0;        // water on the face
uniform float warmth = 0.0;       // steam of hot tea
uniform float beat = 0.0;         // one blow of a drum
uniform float shut = 0.0;         // light through closed lids: 1, and up to 2 when something is close
uniform float faded = 0.0;        // an old photograph in which only the red has stayed
uniform float lids = 0.0;         // eyes that close by themselves
uniform float ink = 0.0;          // the picture as a print on shell paper: 1 red, 2 red and yellow, 3 with green, 4 with the black lines, 5 paper only
uniform float calm = 0.0;         // 1: the small dots of the textures do not reach the print (the films of Chapter 1 and 2)
uniform float stamp = 1.0;        // how much of the ink has taken
uniform float sweep = -1.0;       // a lamp carried over bare paper
uniform float wood = 0.0;         // the back of the block, on its way down
uniform sampler2D plate : source_color, filter_linear, repeat_disable;
uniform float plate_on = 0.0;
uniform float tear = 0.0;         // four claws
uniform float flee = 0.0;          // he runs for his life: the world streams past the edges, and they go red when it is near
uniform float blind = 0.0;        // Chapter 4: the eye on the right is gone for good
uniform float through = 0.0;      // and through the longest cut
uniform vec3 c_paper = vec3(0.90, 0.82, 0.64);       // the inks of this picture
uniform vec3 c_red = vec3(0.66, 0.11, 0.07);
uniform vec3 c_yellow = vec3(0.89, 0.62, 0.16);
uniform vec3 c_green = vec3(0.20, 0.36, 0.20);
uniform vec3 c_dark = vec3(0.13, 0.08, 0.07);
uniform float silk = 0.0;         // the thread keeps its own red in every picture
uniform int panels = 0;           // 3 side by side, 4 in the corners
uniform float shown = 9.0;        // how many of them are printed already
uniform sampler2D verse : source_color, filter_linear, repeat_disable;
uniform float verse_on = 0.0;
uniform sampler2D trail : filter_nearest;
uniform sampler2D view : source_color, filter_nearest;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
vec3 shell(vec2 p) {              // paper with ground shell in it: it glitters when a light goes over it
	vec3 c = c_paper * (0.93 + 0.07 * n2(p * 0.02) + 0.05 * (n2(p * vec2(0.5, 0.06)) - 0.5));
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
vec3 seen(vec2 uv) {                 // the picture, or with `calm` the middle of what lies around each dot
	vec3 a = texture(view, uv).rgb;
	if (calm < 0.5) return a;
	vec2 s = 1.0 / size;
	float w = 1.0;
	for (int i = 0; i < 8; i++) {
		float r = float(i) * 0.7854;
		vec3 b = texture(view, uv + vec2(cos(r), sin(r)) * (i % 2 == 0 ? 1.5 : 3.0) * s).rgb;
		float k = exp(-9.0 * length(b - a));         // not across the edge of a figure
		a += b * k;
		w += k;
	}
	return a / w;
}
vec3 print_of(vec2 uv, vec2 px) {
	vec2 s = 1.0 / size;
	vec3 a = seen(uv);
	float y = pow(dot(a, vec3(0.34, 0.50, 0.16)), 0.62);
	float take = smoothstep(0.0, 0.16, stamp * 1.25 - 0.9 * n2(px * 0.022) - 0.12 * n2(px * 0.4));
	float cut = 0.055 * (n2(px * vec2(0.05, 0.9)) - 0.5) + 0.03 * (n2(px * 0.6) - 0.5);      // the grain of the block eats at every edge
	float dry = step(0.93, n2(px * vec2(0.018, 0.75) + 7.0)) * step(0.35, n2(px * 0.03));
	vec3 paper = shell(px), c = paper;
	float t = y + cut;
	float y2 = pow(dot(seen(uv + s * vec2(2.0, 1.0)), vec3(0.34, 0.50, 0.16)), 0.62) + cut;      // each colour is a little out of its place
	vec3 red = c_red, yellow = c_yellow, green = c_green, dark = c_dark;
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
		c = mix(c, dark, smoothstep(0.16 + 0.14 * calm, 0.26 + 0.16 * calm, e + cut) * take);
	}
	if (silk > 0.0) c = mix(c, vec3(0.80, 0.07, 0.05), smoothstep(0.30, 0.42, a.r - max(a.g, a.b)) * step(max(a.g, a.b), 0.16) * take * silk);
	if (panels > 0) {
		vec2 g = panels == 3 ? vec2(3.0, 1.0) : vec2(2.0, 2.0), i = floor(uv * g), f = fract(uv * g);
		float k = i.x + i.y * g.x, rough = 0.004 * (n2(px * 0.12) - 0.5);
		vec2 edge = min(f, 1.0 - f) / g;
		vec3 tint = panels == 4 ? vec3(1.0) : k < 0.5 ? vec3(1.0, 0.82, 0.44) : k < 1.5 ? vec3(0.98, 0.62, 0.50) : vec3(0.66, 0.84, 0.74);
		float ground = smoothstep(0.86, 0.98, dot(c, vec3(1.0)) / dot(paper, vec3(1.0)));
		c = mix(c, paper * tint, ground);
		float in_ = step(0.011 + rough, edge.x) * step(panels == 3 ? 0.030 + rough : 0.011 + rough, edge.y) * step(k + 0.5, shown);
		c = mix(paper, c, in_);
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
	if (flee > 0.001) {
		vec2 o = UV - 0.5;
		float edge = smoothstep(0.12, 0.62, length(o * vec2(1.0, 0.9)));
		vec3 a = vec3(0.0);
		for (int i = 1; i <= 6; i++) a += texture(view, uv - o * (0.018 * float(i)) * (0.5 + flee) * edge).rgb;
		c = mix(c, a / 6.0 * 1.12, min(1.0, edge * 1.3) * (0.5 + 0.5 * flee));
		float blood = 0.5 + 0.5 * sin(TIME * (7.0 + 7.0 * flee));
		c = mix(c, vec3(dot(c, vec3(0.5)) * 0.9 + 0.05, 0.0, 0.0), edge * flee * flee * (0.35 + 0.35 * blood));
		c.r = mix(c.r, texture(view, uv + o * 0.02 * flee).r, 0.6 * flee);
	}
	c += (h(px + t * 7.0) - 0.5) * 0.085 * wear;               // tape noise belongs to the night: by day it made plain walls flicker
	c *= 1.0 - 0.16 * wear * mod(px.y, 2.0);
	c *= 1.0 - (0.18 + 0.35 * wear) * pow(length(UV - 0.5) * 1.35, 3.0);
	c += d * 0.10 + drops * 0.05;
	c = mix(c, c * vec3(1.10, 1.0, 0.86) + 0.05, warmth * 0.8);
	c = mix(c, c * vec3(1.0, 0.72, 0.66), beat);
	if (faded > 0.0) {
		float g = dot(c, vec3(0.299, 0.587, 0.114));
		c = mix(c, mix(vec3(g) * vec3(1.03, 1.0, 0.92), c, smoothstep(0.05, 0.16, c.r - max(c.g, c.b))), faded);
	}
	if (shut > 0.0) {
		vec2 q = px * 0.012;
		float vein = smoothstep(0.80, 1.0, 1.0 - abs(2.0 * n2(q * vec2(1.1, 2.3) + vec2(TIME * 0.05, 0.0)) - 1.0)) * n2(q * 5.0);
		float blot = n2(q * 1.3 + vec2(sin(TIME * 0.21), TIME * 0.17));
		float throb = 0.5 + 0.5 * sin(TIME * (3.2 + 3.0 * (shut - 1.0)));
		c *= 0.72 + 0.50 * blot + 0.10 * throb * shut;
		c = mix(c, c * vec3(0.45, 0.35, 0.35), vein * 0.75);
		c.rg += vec2(0.030, 0.012) * smoothstep(0.93, 1.0, n2(q * 2.2 + TIME * vec2(0.11, -0.07)));
		c *= 1.0 - (0.45 + 0.55 * (shut - 1.0)) * smoothstep(0.30, 0.78, length((UV - 0.5) * vec2(1.0, 1.25)));
	}
	if (lids > 0.0) {
		float eye = (1.0 - lids) * 0.62 * (1.0 - 0.75 * pow(abs(UV.x - 0.5) * 2.0, 2.0) * lids);
		c *= smoothstep(eye + 0.01, eye - 0.10, abs(UV.y - 0.5));
	}
	if (ink > 0.5) {
		vec3 real = c;                                                      // what is behind the paper
		vec2 q = UV;
		vec2 eye = vec2(0.462, 0.50);                                       // the middle of the longest cut
		float z = 1.0 + 26.0 * through * through * through;
		q = eye + (q - eye) / z;
		vec2 p2 = floor(q * size);
		c = print_of((p2 + 0.5) / size, p2);
		vec4 l = texture(plate, q);
		float take = smoothstep(0.0, 0.12, plate_on * 1.2 - 0.7 * n2(p2 * 0.03) - 0.2 * n2(p2 * 0.4));
		c = mix(c, l.rgb * (0.94 + 0.1 * n2(p2 * 0.3)), l.a * take);
		vec4 v = texture(verse, q);
		float roll = smoothstep(-0.02, 0.02, verse_on * 1.10 - q.x - 0.03 * n2(p2 * vec2(0.02, 0.10)));      // rolled on from the left
		c = mix(c, v.rgb * (0.95 + 0.08 * n2(p2 * 0.3)), v.a * roll);
		c *= 1.0 - 0.35 * pow(length(UV - 0.5) * 1.3, 3.0);
		if (sweep > -0.5) {
			float lamp = exp(-pow((UV.x - sweep) / 0.24, 2.0) - pow((UV.y - 0.46) / 0.5, 2.0));
			vec2 w = (UV - vec2(0.60, 0.52)) * vec2(size.x / size.y, 1.0);              // pressed into the paper without ink: a paw. Only the lamp shows it
			float paw = smoothstep(0.004, -0.004, length(w * vec2(0.9, 1.1)) - 0.075);
			for (int i = 0; i < 4; i++) { float k = float(i) - 1.5; paw = max(paw, smoothstep(0.004, -0.004, length((w - vec2(k * 0.068, -0.125 + 0.020 * k * k)) * vec2(1.25, 0.9)) - 0.033)); }
			c *= 1.0 - 0.30 * paw;
			float spark = step(0.985, h(floor(p2 * 0.7) + 3.0)) * step(0.55, fract(h(floor(p2 * 0.7)) * 9.0 + sweep * 5.0));
			c = c * vec3(1.0, 0.80, 0.55) * lamp + spark * lamp * 0.5;
		}
		if (tear > 0.0) {
			float m = claws(q), lip = claws(q - vec2(0.0045, 0.004));
			c = mix(c, vec3(0.96, 0.92, 0.84), clamp(lip - m, 0.0, 1.0));
			c = mix(c, real, max(m, step(0.999, through)));
		}
		c = mix(c, vec3(0.10, 0.062, 0.045) * (0.75 + 0.5 * n2(px * vec2(0.01, 0.5))), wood);
	}
	if (blind > 0.0) {
		float edge = UV.x + 0.035 * sin(UV.y * 5.0 + 0.6) + 0.02 * n2(UV * 9.0 + TIME * 0.15);
		c *= 1.0 - blind * smoothstep(0.80, 0.90, edge);
		c = mix(c, c * vec3(0.80, 0.90, 1.06), blind * 0.5);
	}
	int i = int(mod(px.x, 4.0)) + int(mod(px.y, 4.0)) * 4;
	const float B[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	float steps = mix(63.0, 31.0, wear);                       // finer steps by day, so a wall does not change colour when he moves along it
	c = floor(clamp(c, 0.0, 1.0) * steps + (B[i] + 0.5) / 16.0) / steps;
	COLOR = vec4(c, 1.0);
}

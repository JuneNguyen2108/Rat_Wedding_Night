// How every surface stands in the picture: it trembles at night, and when his head is gone it breathes and the far end moves away.
global uniform float night;
global uniform float trip;           // what the picture does
global uniform float sights;         // what he sees; the same, but never turned down by the comfort setting
global uniform float stretch;
vec4 stand(vec3 v, mat4 model, mat4 eye, mat4 mv, mat4 proj, float t, float live, float lift, bool shadow) {
	vec4 e = mv * vec4(v, 1.0);
	if (!shadow && live > 0.5) {
		if (trip > 0.0) {
			vec3 w = (model * vec4(v, 1.0)).xyz;
			float k = smoothstep(0.02, 0.25, trip) * 0.030 + smoothstep(0.4, 0.9, trip) * 0.085;
			vec3 d = vec3(sin(t * 1.15 + w.z * 0.9 + w.y * 1.3), 0.7 * sin(t * 0.83 + w.z * 1.1 + w.x * 0.8), 0.5 * sin(t * 0.7 + w.x * 1.7 + w.y));
			e.xyz += mat3(eye) * d * k * smoothstep(0.5, 2.5, -e.z);
		}
		e.z -= stretch * smoothstep(3.0, 16.0, -e.z) * 9.0 * (0.7 + 0.3 * sin(t * 0.6));
	}
	e.xyz *= lift;                       // a little nearer on the same line of sight, so papers never sink into their wall
	vec4 p = proj * e;
	if (!shadow && p.w > 0.05) {
		vec2 grid = mix(vec2(480.0, 360.0), vec2(200.0, 150.0), night);
		p.xy = mix(p.xy, round(p.xy / p.w * grid) / grid * p.w, 0.85 * smoothstep(0.1, 0.5, night));      // by day the walls stand still
	}
	return p;
}

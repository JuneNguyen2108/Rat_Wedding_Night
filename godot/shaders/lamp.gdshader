shader_type canvas_item;
render_mode blend_mul;
// The oil lamp over the menu: bright where the choice is, brown and dark away from it.
uniform vec2 lamp = vec2(0.3, 0.4);
uniform float aspect = 1.333;
uniform float flame = 1.0;
void fragment() {
	vec2 d = (SCREEN_UV - lamp) * vec2(aspect, 1.0);
	float l = clamp(exp(-dot(d, d) * 1.9) * flame, 0.0, 1.0);
	COLOR = vec4(mix(vec3(0.50, 0.42, 0.40), vec3(1.0, 0.965, 0.89), l), 1.0);
}

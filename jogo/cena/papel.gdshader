shader_type canvas_item;
render_mode blend_mul;
// Grão de papel e vinheta leve por cima de tudo.
float acaso(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 q = floor(FRAGCOORD.xy / 1.5);
	float g = 1.0 - 0.05 * acaso(q) - 0.03 * acaso(floor(q / 3.0));
	vec2 v = UV - 0.5;
	g *= 1.0 - 0.28 * smoothstep(0.35, 0.8, length(v));
	COLOR = vec4(vec3(g), 1.0);
}

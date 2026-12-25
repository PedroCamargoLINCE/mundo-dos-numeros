shader_type canvas_item;
uniform vec4 agua : source_color;
uniform vec4 onda : source_color;
uniform vec4 tinta : source_color;
varying vec2 mundo;
void vertex() { mundo = VERTEX; }
float linha(vec2 p, float passo, float fase) {
	float fila = floor(p.y / passo);
	float corre = p.x + sin(fila * 12.7) * 90.0 + TIME * (10.0 + 6.0 * sin(fila));
	float y = mod(p.y, passo) - passo * 0.5 + sin(corre * 0.11 + fase) * 4.5;
	float corta = smoothstep(0.15, 0.25, sin(corre * 0.021 + fila * 2.1));
	return (1.0 - smoothstep(1.6, 2.8, abs(y))) * corta;
}
void fragment() {
	vec3 c = agua.rgb;
	c = mix(c, onda.rgb, linha(mundo, 32.0, 0.0));
	c = mix(c, tinta.rgb, 0.55 * linha(mundo + vec2(70.0, 16.0), 64.0, 2.0));
	COLOR = vec4(c, 1.0);
}

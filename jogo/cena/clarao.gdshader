shader_type canvas_item;
// A nevasca: branco por cima de tudo, com buracos redondos de sombra. xy = centro no mapa, z = raio, em pixels.
uniform vec3 sombra[16];
uniform int quantas = 0;
uniform vec2 origem = vec2(0.0);
uniform vec4 branco : source_color = vec4(1.0);
uniform vec4 frio : source_color = vec4(0.78, 0.88, 1.0, 1.0);
varying vec2 mundo;
void vertex() { mundo = VERTEX + origem; }
float risco(vec2 p, float passo, float vel) {
	// flocos que passam de lado, como riscos curtos
	vec2 q = vec2(p.x + p.y * 0.6 - TIME * vel, p.y);
	float fila = floor(q.y / passo);
	float x = q.x + sin(fila * 91.7) * 300.0;
	float corta = smoothstep(0.86, 0.97, sin(x * 0.045 + fila * 1.9));
	return corta * (1.0 - smoothstep(1.0, 2.4, abs(mod(q.y, passo) - passo * 0.5)));
}
void fragment() {
	float a = 1.0; float borda = 0.0;
	for (int i = 0; i < quantas; i++) {
		vec2 d = mundo - sombra[i].xy; d.y *= 1.25; // a sombra deita no chão: é mais larga do que alta
		float ang = atan(d.y, d.x);
		float r = sombra[i].z * (1.0 + 0.035 * sin(ang * 5.0 + TIME * 1.3) + 0.02 * sin(ang * 11.0 - TIME * 2.1));
		float k = smoothstep(r * 0.72, r, length(d));
		a = min(a, k);
		borda = max(borda, k * (1.0 - smoothstep(r, r * 1.22, length(d))));
	}
	vec3 c = mix(branco.rgb, frio.rgb, 0.55 * borda + 0.5 * risco(mundo, 46.0, 260.0) + 0.3 * risco(mundo + vec2(130.0, 23.0), 78.0, 170.0));
	COLOR = vec4(c, a);
}

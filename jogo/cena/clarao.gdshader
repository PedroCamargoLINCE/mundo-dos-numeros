shader_type canvas_item;
// A nevasca: branco por cima de tudo, com buracos de sombra recortados (fio de tinta e retícula, como o resto do jogo). xy = centro no mapa, z = raio, em pixels.
uniform vec3 sombra[16];
uniform int quantas = 0;
uniform vec2 origem = vec2(0.0);
uniform vec4 branco : source_color = vec4(1.0);
uniform vec4 frio : source_color = vec4(0.78, 0.88, 1.0, 1.0);
uniform vec4 tinta : source_color = vec4(0.05, 0.11, 0.23, 1.0);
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
	// distância até a beira da sombra mais próxima, em pixels: negativa dentro, positiva na neve
	float s = 1e6;
	for (int i = 0; i < quantas; i++) {
		vec2 d = mundo - sombra[i].xy; d.y *= 1.25; // a sombra deita no chão: é mais larga do que alta
		float ang = atan(d.y, d.x);
		float r = sombra[i].z * (1.0 + 0.035 * sin(ang * 5.0 + TIME * 1.3) + 0.02 * sin(ang * 11.0 - TIME * 2.1));
		s = min(s, length(d) - r);
	}
	// impressão barata: a beira é um corte seco com um fio de tinta, e a neve vai fechando em retícula, sem esfumado
	float fora = smoothstep(-1.5, 1.5, s);
	float fio = 1.0 - smoothstep(1.6, 3.0, abs(s - 1.0));
	vec2 g = mat2(vec2(0.866, 0.5), vec2(-0.5, 0.866)) * mundo / 12.0;
	float raio = 0.47 * clamp(1.0 - s / 58.0, 0.0, 1.0);
	float ponto = (1.0 - smoothstep(raio - 0.07, raio + 0.07, length(fract(g) - 0.5))) * step(0.02, raio);
	vec3 c = mix(branco.rgb, frio.rgb, 0.5 * risco(mundo, 46.0, 260.0) + 0.3 * risco(mundo + vec2(130.0, 23.0), 78.0, 170.0));
	c = mix(c, frio.rgb, ponto);
	c = mix(c, tinta.rgb, fio);
	COLOR = vec4(c, max(fora, fio));
}

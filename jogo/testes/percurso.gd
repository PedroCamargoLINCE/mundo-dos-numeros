class_name Percurso
## O caminho da história, trecho por trecho, para o robô. Cada trecho começa onde o anterior termina.

static func prologo(r) -> void:
	await r.comecar()
	var m: Mundo = r.m
	await r.ir("m c D s 7 3 P Q R 3 M w f 4 6 q 8 x G")
	if m.e.mapa != "vila": r.falhas.append("o portão abriu para um ímpar")
	await r.ir("c z p s b 9 t s N g 2 4 o t 3 m e k c L X s S 7 4 f b 9 l s G S g F S")

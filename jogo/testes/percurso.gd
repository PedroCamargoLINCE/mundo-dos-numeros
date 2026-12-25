class_name Percurso
## O caminho da história, trecho por trecho, para o robô. Cada trecho começa onde o anterior termina.

const TRECHOS := ["prologo", "desparelha", "porao", "torre"]

static func trecho(r, qual: String) -> void:
	match qual:
		"prologo": await prologo(r)
		"desparelha": await desparelha(r)
		"porao": await porao(r)
		"torre": await torre(r)

static func prologo(r) -> void:
	await r.comecar()
	var m: Mundo = r.m
	await r.ir("m c D s 7 3 P Q R 3 M w f 4 6 q 8 x G")
	if m.e.mapa != "vila": r.falhas.append("o portão abriu para um ímpar")
	await r.ir("c z p s b 9 t s N g 2 4 o t 3 m e k c L X s S 7 4 f b 9 l s G S g F S")

static func desparelha(r) -> void:
	await r.ir("m T 2 3 r 6 5 4 x 7 c")
	await r.ir("B E s S")
	await r.ir("p 4 q d B f v 1 X[+1] 1 4 s q b P p S")
	await r.ir("5 P 7 k a 1 u c p r t M s c A v m s d Q[pao] s f C c l g e s 5 O x g u N")
	await r.ir("d d S u y m U V q")

static func porao(r) -> void:
	await r.ir("q 2 X[+3] c 3 4 m r 1 v M[+9,+1] 5 7 K k Z[base] E 6 2 0 f 1 4 m t 1 4 X[+1] s M s b")
	await r.ir("O 8 3 V x T")

static func torre(r) -> void:
	await r.ir("a b 1 3 e 7 X[+7] 7 X[+7] 4 X[-4] c d f e O")
	await r.ir("z Z a b 1 X[+1] s s S")

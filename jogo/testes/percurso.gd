class_name Percurso
## O caminho da história, trecho por trecho, para o robô. Cada trecho começa onde o anterior termina.

const TRECHOS := ["prologo", "desparelha", "porao", "torre", "parelha", "avulsos", "palacio"]

static func trecho(r, qual: String) -> void:
	match qual:
		"prologo": await prologo(r)
		"desparelha": await desparelha(r)
		"porao": await porao(r)
		"torre": await torre(r)
		"parelha": await parelha(r)
		"avulsos": await avulsos(r)
		"palacio": await palacio(r)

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

static func parelha(r) -> void:
	await r.ir("T e l w v y 3 1 E")
	await r.ir("p 4 c X b P f n O")
	await r.ir("e l 2 E")
	await r.ir("p p 4 X[base] G S")
	await r.ir("b 1 1 2 3 4 5 6 5 6 O q M P Q R U x y z d f j N Z X W e")
	await r.ir("L L V[pao] s E e L s h")
	await r.ir("0 1 2 3 4 5 x x 1 b t 6 c q s V")
	await r.ir("K e e P V p V s 7 c")
	await r.ir("1 2 b n u G m D")

static func avulsos(r) -> void:
	await r.ir("1 2 3 4 b f k 0 6 M[base,*6] A W T e t N[*3] X n")
	await r.ir("y Q W t M[*3] C D a c b f t u N[base,/2] E K")

static func palacio(r) -> void:
	await r.ir("1 b h V 0 D s N")
	await r.ir("= P")
	await r.ir("q = P")
	await r.ir("1 2 q r u b 0 M P")
	await r.ir("= P")
	await r.ir("q X")
	await r.ir("V b K r l S")

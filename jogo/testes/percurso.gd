class_name Percurso
## O caminho da história, trecho por trecho, para o robô. Cada trecho começa onde o anterior termina.

const TRECHOS := ["prologo", "desparelha", "porao", "torre", "parelha", "avulsos", "palacio", "baixa", "cidade", "patio", "agulha", "lago", "vermelho", "leilao", "avesso", "cofre"]

static func trecho(r, qual: String) -> void:
	match qual:
		"prologo": await prologo(r)
		"desparelha": await desparelha(r)
		"porao": await porao(r)
		"torre": await torre(r)
		"parelha": await parelha(r)
		"avulsos": await avulsos(r)
		"palacio": await palacio(r)
		"baixa": await baixa(r)
		"cidade": await cidade(r)
		"patio": await patio(r)
		"agulha": await agulha(r)
		"lago": await lago(r)
		"vermelho": await vermelho(r)
		"leilao": await leilao(r)
		"avesso": await avesso(r)
		"cofre": await cofre(r)

static func prologo(r) -> void:
	await r.comecar()
	var m: Mundo = r.m
	await r.ir("m c D s 7 3 P Q R 3 M w f 4 6 q 8 x G")
	if m.e.mapa != "vila": r.falhas.append("o portão abriu para um ímpar")
	await r.ir("c z p s b 9 t s N g 2 4 o t 3 m e k c L X s S 7 4 f b 9 9! l s G S 8! g F S")

static func desparelha(r) -> void:
	await r.ir("m T 2 3 r 6 5 4 x 7 c")
	await r.ir("B E s S")
	await r.ir("p 4 q d B f v 1 X[+1] 1 4 T /ddddddddcceeeeeebeecdbdcc g /dddddcceeeeeeeebeecdbdcc h x l s z s s s q b P p S")
	await r.ir("5 P 7 k a 1 u c p r t M s c A v m s d Q[pao] s f C c l g e s 5 O # x g u N")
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
	await r.ir("b 1 1 2 3 W 4 5 6 5 6 O q M P Q R U x y z d f j N Z X e")
	await r.ir("L L V[pao] s e L s h")
	await r.ir("0 1 2 3 4 5 x x 1 b t 6 c q s V")
	await r.ir("K e e P V p V s 7 c")
	await r.ir("1 2 b n u G m D")

static func avulsos(r) -> void:
	await r.ir("1 2 3 4 E b f k 0 6 M[base,*6] A W T e t N[*3] X n")
	await r.ir("y Q W t M[*3] C D a c b f t u N[base,/2] E K")

static func palacio(r) -> void:
	await r.ir("1 b h V 0 D s N")
	await r.ir("= P")
	await r.ir("q = P")
	await r.ir("1 2 q r u b 0 M P")
	await r.ir("= P")
	await r.ir("q X")
	await r.ir("V b K r l S")

static func baixa(r) -> void:
	await r.ir("T m g v 1 2 w S")
	await r.ir("t 9 7 6 z e")
	await r.ir("c v r g t M[base] s")
	await r.ir("2 w o v u i y x l q a b c d f m 7 6 t t t g G S")

static func cidade(r) -> void:
	await r.ir("u n α β γ ε ζ в г δ N")
	await r.ir("S")
	await r.ir("1 2 3 4 5 v w x y z q g a e d B c а ν")
	await r.ir("a l a l a f g M[+5] P S d o k M[base] a s")
	await r.ir("б")
	await r.ir("d m M b s")
	await r.ir("a б")
	await r.ir("d d s")
	await r.ir("δ")
	await r.ir("S r R p t 1 g q m J G M[+9] 1 M[base] 1 b s")
	await r.ir("b δ")
	await r.ir("t t V")

static func patio(r) -> void:
	await r.ir("x t y v c P")
	await r.ir("m a b c")
	await r.ir("r x t t P")
	await r.ir("1 2 3 g")
	await r.ir("x t P")
	await r.ir("~")

static func agulha(r) -> void:
	await r.ir("а")
	await r.ir("n c d v 1 z")
	await r.ir("h g M[+11] P 1 2 q n x z")
	await r.ir("t")
	await r.ir("7 9 d e г n e l x s δ")
	await r.ir("p 1 V i V s")
	await r.ir("а z z k i k g s s s д")

# ---------- ato 4: Abaixo de Zero ----------
static func lago(r) -> void:
	await r.ir("c") # o buraco do Pátio: a queda
	await r.ir("g c A B C F f")
	await r.ir("i G m[base,-9] p S")

static func vermelho(r) -> void:
	await r.ir("i o r 1 2 3 4 5 6 M 8 n p")
	await r.ir("e 1 2 w T O C s")
	await r.ir("f")
	await r.ir("t V w s")
	await r.ir("9 9 v")
	r.respostas["Duas parcelas, nove anos"] = 1 # toma o café e não cobra
	await r.ir("K r t V s")
	await r.ir("k E")
	r.respostas["Ele abre a mala"] = 1 # perdoa
	await r.ir("Z 7 i v W")
	r.respostas["Quem não deve nada a ninguém"] = 2 # o próprio Menos Zero
	await r.ir("1 5 p C")

static func leilao(r) -> void:
	await r.ir("L")
	await r.ir("a b c d e T s")
	await r.ir("w s h")
	await r.ir("6 8 R D m C 8 o s")
	await r.ir("p w s 7 S")

static func avesso(r) -> void:
	await r.ir("7 4 2 3 w M i b")
	await r.ir("K t 9 9 s N")
	await r.ir("L c k X[base] k s")
	await r.ir("b 9 9 9 s S")

static func cofre(r) -> void:
	await r.ir("p O K")
	await r.ir("z K T s")
	await r.ir("w s")
	await r.ir("9 K s")

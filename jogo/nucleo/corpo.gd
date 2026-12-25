class_name Corpo
## Dentro da caixa, cada um desvia do seu jeito. Você tem a Una; os outros têm o que a vida ensinou.
## cinco: de cinco em cinco tempos bate palma, e o que estiver perto some · meia: ocupa metade do lugar e anda um pouco menos
## treze: pulando, varre para longe o que estiver em volta · menosQuatro: atravessa as coisas por mais tempo

const FALA := {
	"cinco": "Deixa que eu danço. No *cinco*, sai de perto.",
	"meia": "Eu sou metade. Metade das coisas passa reto.",
	"treze": "Com licença. Desculpa. *Com licença.* Eu varro enquanto pulo.",
	"menosQuatro": "Já passei por dentro de coisa pior.",
}
## O que cada um diz na primeira vez que cai e aparece deitado na caixa de outro.
const CHAO := {
	"voce": "Eu estou bem. Eu só estou *deitado*.",
	"una": "Se você me deixar aqui eu te assombro. Por *dentro*.",
	"cinco": "Me deixa. O chão me entende. …Não, volta. *Volta.*",
	"meia": "Fica do meu lado um segundo. Eu desconto depois.",
	"treze": "Não precisa parar por minha causa. Mas se der…",
	"menosQuatro": "Daqui de baixo eu conheço tudo. Me puxa assim mesmo.",
}
const TEMPO := 0.42 ## um tempo do compasso do Cinco
const PALMA := 92.0
const VASSOURA := 88.0

static func raio(id: String) -> float: return 5.5 if id == "meia" else Golpes.RAIO
static func passo(id: String) -> float: return 0.88 if id == "meia" else 1.0
static func pulo(id: String) -> float: return 0.36 if id == "menosQuatro" else Golpes.PULO
## O que dá para tirar do caminho com palma ou vassoura: coisa solta, não parede nem sino.
static func leve(b: Dictionary) -> bool: return not b.has("caixa") and not b.has("larga") and not b.has("pendulo")
static func perto(g: Golpes, raio: float) -> Array: return g.balas.filter(func(b): return leve(b) and b.p.distance_to(g.eu) < raio + b.r)

static func varrer(g: Golpes) -> bool:
	var q := perto(g, VASSOURA)
	for b in q:
		b.v = (b.p - g.eu).normalized() * maxf(b.v.length(), 260.0); for k in ["mira", "acel", "cai", "onda", "balanca", "parte"]: b.erase(k)
	return q.size() > 0
## Em que tempo do compasso ele está, de 0 a 5.
static func compasso(t: float) -> float: return fposmod(t, TEMPO * 5) / TEMPO
static func palma(g: Golpes, antes: float) -> bool:
	if floorf(g.tempo / (TEMPO * 5)) == floorf(antes / (TEMPO * 5)): return false
	for b in perto(g, PALMA): g.balas.erase(b)
	return true

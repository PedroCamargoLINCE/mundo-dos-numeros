class_name Duplas
## Quem faz conluio junto vira dupla, e dupla tem nome, como toda dupla de violeiro. A luta conta quantas vezes cada par bateu junto
## (em `habitos`, com "dupla:" na frente). Na noite seguinte os dois conversam, e o nome pega.
## Em cada luta, a primeira conta da dupla não paga o conluio. Falas em dados/cenas/x_progressao_duplas.txt: `dupla_<par>`.

const VEZES := 3 ## conluios até a conversa
const NOMES := {
	"voce_cinco": "Cinco & Companhia",
	"voce_meia": "Sem Nota",
	"voce_treze": "Licença & Desculpa",
	"voce_menosQuatro": "Devo & Não Nego",
	"cinco_meia": "Cinco & Meia",
	"cinco_treze": "Azar no Jogo & Azar no Amor",
	"cinco_menosQuatro": "Couvert Artístico",
	"meia_treze": "Este Lado Para Cima",
	"meia_menosQuatro": "À Vista & A Prazo",
	"treze_menosQuatro": "Os Tagarelas",
}

## O par, sempre na mesma ordem, não importa quem puxou a conta.
static func par(a: String, b: String) -> String: return "%s_%s" % [a, b] if NOMES.has("%s_%s" % [a, b]) else "%s_%s" % [b, a]

## Nesta conta a dupla já tem nome e ainda não se apresentou nesta luta?
static func estreia(b: Batalha, um: String, outro: String) -> bool: return par(um, outro) in b.duplas and not b.conta.get("duplas", {}).has(par(um, outro))

static func bateu(b: Batalha, um: String, outro: String, ev: Array) -> void:
	var p := par(um, outro)
	if not NOMES.has(p): return
	b.habitos["dupla:" + p] = b.habitos.get("dupla:" + p, 0) + 1
	if not estreia(b, um, outro): return
	b.conta.get_or_add("duplas", {})[p] = 1
	ev.append({ "t": "dupla", "nome": NOMES[p] })

static func de(e: Estado) -> Array: return NOMES.keys().filter(func(p): return e.bandeiras.has("dupla:" + p))

## O par que está para conversar, com os dois ali: primeiro quem mais bateu junto.
static func vez(e: Estado) -> String:
	var r := ""
	for p in NOMES:
		if e.bandeiras.has("dupla:" + p) or e.habitos.get("dupla:" + p, 0) < VEZES or not Array(p.split("_")).all(func(id): return id in e.grupo): continue
		if r == "" or e.habitos["dupla:" + p] > e.habitos["dupla:" + r]: r = p
	return r

## Uma conversa por noite.
static func noite(m: Mundo) -> bool:
	var p := vez(m.e)
	if p == "": return false
	m.e.bandeiras["dupla:" + p] = 1
	await Roteiro.rodar("dupla_" + p, m)
	await m.ui.efeito("dom", { "nome": NOMES[p], "sobre": "Em cada luta, a primeira conta da dupla não gasta tinta com o conluio." })
	return true

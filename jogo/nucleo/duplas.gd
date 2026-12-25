class_name Duplas
## Quem faz conluio junto vira dupla, e dupla tem nome, como toda dupla de violeiro. A luta conta quantas vezes cada par bateu junto
## (em `habitos`, com "dupla:" na frente). Na noite seguinte os dois conversam, e o nome pega.
## Em cada luta, a primeira conta da dupla não paga o conluio. Falas em dados/cenas/x_progressao_duplas.txt: `dupla_<par>`.
## Dupla que continua batendo junto conversa de novo (`dupla2_<par>`) e passa a dividir o prato: comida rende mais para os dois.
## A marca `dupla:<par>` diz em que conversa estão: 1 com nome, 2 dividindo o prato.

const VEZES := 3 ## conluios até a conversa
const ANTIGA := 9 ## conluios até a segunda
const PRATO := 1.25 ## quanto a comida rende para quem divide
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

## Quem está no grupo com alguém com quem já divide o prato?
static func prato(e: Estado, id: String) -> float:
	for p in NOMES:
		var os_dois := Array(p.split("_"))
		if e.bandeiras.get("dupla:" + p, 0) >= 2 and id in os_dois and os_dois.all(func(q): return q in e.grupo): return PRATO
	return 1.0

## O par que está para conversar, com os dois ali: quem ainda não tem nome passa na frente, e depois quem mais bateu junto.
static func vez(e: Estado) -> String:
	for passo in 2:
		var r := ""
		for p in NOMES:
			if e.bandeiras.get("dupla:" + p, 0) != passo or e.habitos.get("dupla:" + p, 0) < [VEZES, ANTIGA][passo] or not Array(p.split("_")).all(func(id): return id in e.grupo): continue
			if r == "" or e.habitos["dupla:" + p] > e.habitos["dupla:" + r]: r = p
		if r != "": return r
	return ""

## Uma conversa por noite.
static func noite(m: Mundo) -> bool:
	var p := vez(m.e)
	if p == "": return false
	var segunda: bool = m.e.bandeiras.has("dupla:" + p)
	m.e.bandeiras["dupla:" + p] = 2 if segunda else 1
	await Roteiro.rodar(("dupla2_" if segunda else "dupla_") + p, m)
	await m.ui.efeito("dom", { "nome": NOMES[p], "sobre": "Os dois agora dividem o prato. Juntos, comer rende um quarto a mais para eles." if segunda else "Em cada luta, a primeira conta da dupla não gasta tinta com o conluio." })
	return true

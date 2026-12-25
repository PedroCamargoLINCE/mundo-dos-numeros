class_name Boato
## O que contam de vocês. Cada bando (dados/testemunhas.gd) guarda o que viu, e a luta seguinte com ele começa sabendo:
## quem vocês deixaram fugir contou como vocês brigam (o maior já chega fechado para a conta que vocês mais fizeram);
## muita gente zerada põe medo no menor; muita gente igualada põe dúvida. Uma coisa por luta, e contada uma vez só.
const SINAIS := ["+", "−", "×", "÷"]
const VERBO := { "+": "somar", "−": "tirar", "×": "multiplicar", "÷": "dividir" }
const MEDO := 4
const DUVIDA := 3

static func anotar(e: Estado, b: Batalha) -> void:
	var mais := 0
	for k in SINAIS.size(): if b.conta.sinais.get(SINAIS[k], 0) > b.conta.sinais.get(SINAIS[mais], 0): mais = k
	for i in b.inimigos:
		var bando := Testemunhas.bando(i)
		if bando == "" or i.resto: continue
		match i.saida:
			"fugiu": if b.conta.sinais.size(): e.bandeiras["contou_" + bando] = mais + 1
			"zerado": _mais(e, "zerou_" + bando)
			"igualado": _mais(e, "igualou_" + bando)
static func _mais(e: Estado, f: String) -> void: e.bandeiras[f] = e.bandeiras.get(f, 0) + 1

## O que um bando sabe agora: { "t": "contou" | "medo" | "duvida" | "", "sinal" }
static func de(e: Estado, bando: String) -> Dictionary:
	var c := int(e.bandeiras.get("contou_" + bando, 0))
	if c > 0: return { "t": "contou", "sinal": SINAIS[c - 1] }
	if e.bandeiras.get("zerou_" + bando, 0) >= MEDO: return { "t": "medo" }
	if e.bandeiras.get("igualou_" + bando, 0) >= DUVIDA: return { "t": "duvida" }
	return { "t": "" }

## Para o caderno: o que está correndo por aí agora.
static func sabem(e: Estado) -> Array:
	var r := []
	for bando in Testemunhas.QUEM:
		var s := de(e, bando)
		match s.t:
			"contou": r.append("Alguém fugiu e contou: %s espera que vocês venham %s." % [Testemunhas.QUEM[bando], VERBO[s.sinal]])
			"medo": r.append("Já se fala dos esvaziados. Tem gente com medo de vocês: %s." % Testemunhas.QUEM[bando])
			"duvida": r.append("Já se fala dos que voltaram sorrindo. Tem gente curiosa: %s." % Testemunhas.QUEM[bando])
	return r

## Leva o boato para dentro da luta. Quem sabe fica em b.boato: { uid, texto }.
static func levar(e: Estado, b: Batalha) -> void:
	for x in b.vivos():
		var bando := Testemunhas.bando(x); var s := de(e, bando)
		if s.t == "" or x.resto: continue
		var gente := b.vivos().filter(func(i): return Testemunhas.bando(i) == bando and not i.resto)
		gente.sort_custom(func(i, j): return absf(N.real(i.valor)) < absf(N.real(j.valor)))
		var i: Dictionary = gente[0]
		match s.t:
			"contou":
				if not s.sinal in b.sinais or b.sinais.size() < 2: continue
				i = gente[-1]; i.fechado = s.sinal; i.intencao = { "t": "fechar", "sinal": s.sinal }; i.memoria.sabe = 1
				e.bandeiras.erase("contou_" + bando)
			"medo":
				if gente.size() < 2: continue # sozinho ninguém tem para quem deixar a briga
				i.memoria.animo = "medo"; i.intencao = { "t": "fugir" }; i.fechado = ""; e.bandeiras.erase("zerou_" + bando)
			"duvida": i.memoria.animo = "duvida"; i.forca *= 0.5; e.bandeiras.erase("igualou_" + bando)
		b.boato = { "uid": i.uid, "texto": Testemunhas.BOATO[bando][s.t].replace("{verbo}", VERBO.get(s.get("sinal", ""), "")) }
		return

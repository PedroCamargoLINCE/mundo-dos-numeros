extends SceneTree
## Mede as lutas com um jogador distraído, que acha a melhor jogada só parte das vezes, no resto só tenta diminuir alguém, e não gasta vestígio.
## godot --headless --path . -s testes/equilibrio.gd [-- começo do nome do trecho [mao]]   (mao: a esquiva jogada por alguém que reage devagar)

const Esquiva := preload("res://testes/esquiva.gd")
var VEZES := 120
var mao := false
const ACERTO := 0.45
## trecho: [valor, nível, companheiros, lutas]
const TRECHOS := {
	"1 vila": ["1", 1, [], ["resto@2", "resto@2 resto@1"]],
	"1 vila, com a Una": ["1", 2, ["una"], ["resto@3 resto@2", "fiscalSeis", "oito"]],
	"2 estrada": ["2", 3, [], ["resto@2 resto@1", "resto@3 resto@3", "resto@4 resto@2", "dado dado@2", "resto@5", "fiscalTres resto@4", "restao@9"]],
	"2 cidade": ["3", 4, [], ["resto@10 resto@1", "fiscalTres resto@3", "fiscalNove"]],
	"2 porão": ["3", 4, ["cinco"], ["resto@4 resto@3 resto@2", "dado dado@5 dado@3", "relogio@3 resto@6", "restao@8 resto@3"]],
	"2 torre": ["3", 5, ["cinco"], ["relogio@9 relogio@8", "fiscalTres fiscalNove fiscalTres", "relogio@6 dado dado@6", "relogio@11 fiscalNove", "onze"]],
}

func _init() -> void: _ir.call_deferred()
func _ir() -> void:
	Roteiro.carregar(); Mapas.carregar()
	var so: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() else ""
	if OS.get_cmdline_user_args().size() > 1: mao = true; VEZES = 24
	for t in TRECHOS:
		if not t.begins_with(so): continue
		print("— %s —" % t)
		for l in TRECHOS[t][3]: _medir(TRECHOS[t], l)
	quit()

func _medir(t: Array, l: String) -> void:
	var vence := 0; var rodadas := []; var perda := 0.0; var caiu := 0
	for s in VEZES:
		var est := Estado.new()
		est.valor = t[0]; est.nivel = t[1]; est.grupo = ["voce"] + t[2]; est.sinais = ["+", "−"]; est.pode_igualar = true
		est.pode_conluio = t[1] >= 4; est.bandeiras = { "somou": 1 if t[1] >= 3 else 0 }; est.curar()
		var r := Distraido.new(s, est)
		r.dado.seed = s * 7919; r.mao = mao
		await r.m.batalhar(Array(l.split(" ")), { "perder": "pode" })
		var b: Batalha = r.m.ultima
		if b.fim == "vitoria": vence += 1
		rodadas.append(b.rodada)
		var vida := 0.0; var cheia := 0.0
		for h in b.herois:
			vida += h.vida; cheia += h.vida_max
			if h.vida == 0: caiu += 1
		perda += 1 - vida / cheia
	rodadas.sort()
	print("  %-34s vence %3d%%  rodadas %d a %d, meio %d  perde %2d%% da vida  quedas %d" % [l, 100 * vence / VEZES, rodadas[VEZES / 10], rodadas[VEZES * 9 / 10], rodadas[VEZES / 2], 100 * perda / VEZES, caiu])

class Distraido extends Robo:
	var mao := false
	var dado := RandomNumberGenerator.new()
	func batalha(b: Batalha, _op: Dictionary) -> void:
		b.vestigios = {}
		while b.fim == "" and b.rodada < 60:
			var j := b.melhor_jogada()
			if j.t == "operar" and dado.randf() > ACERTO: j = _qualquer(b, j)
			match j.t:
				"igualar": b.igualar(j.alvo)
				"operar": b.agir(j.acao)
				"respirar": b.respirar(j.heroi)
				"levantar": b.levantar(j.heroi, j.quem)
				"passar": b.passar(_desviar(b) if mao else null)
	func _desviar(b: Batalha) -> Dictionary:
		var g := Golpes.new(b.atacantes(), dado.randi_range(1, 99999)); var q := 0; var r := [Vector2.ZERO, false]
		if b.atacantes().is_empty(): return {}
		while not g.acabou():
			q += 1
			if q % 22 == 0: r = Esquiva.pensar(g, false)
			g.passo(1 / 60.0, r[0], r[1])
		if g.pegou_gota: b.pingo()
		return g.acertos
	func _qualquer(b: Batalha, j: Dictionary) -> Dictionary:
		var r := []
		for h in b.de_pe():
			if h.agiu: continue
			for op in b.operandos(h.id):
				for s in b.sinais:
					for i in b.vivos():
						var a: Dictionary = op.duplicate(); a.sinal = s; a.alvo = i.uid
						var p := b.prever(a)
						if p.ok and absf(N.real(p.valor)) < absf(N.real(i.valor)): r.append({ "t": "operar", "acao": a })
		return r[dado.randi() % r.size()] if r.size() else j

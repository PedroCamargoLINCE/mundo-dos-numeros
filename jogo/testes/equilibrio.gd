extends SceneTree
## Mede as lutas com um jogador distraído, que acha a melhor jogada só parte das vezes, no resto só tenta diminuir alguém, e não gasta vestígio.
## godot --headless --path . -s testes/equilibrio.gd [-- começo do nome do trecho [mao]]   (mao: a esquiva jogada por alguém que reage devagar; manias, roupa, duplas, tudo: com tudo o que dá para ter)

const Esquiva := preload("res://testes/esquiva.gd")
var VEZES := 120
var mao := false
var uma := ""
const ACERTO := 0.45
const ROUPA := { 5: ["gorro", "luvaAvulsa"], 8: ["cachecol", "alianca", "espelhados"], 10: ["colcha", "colete", "paleto", "compacto", "guardaChuva", "aventalVo", "vidroBotoes"] } ## nível → adereços, com o argumento "roupa"
## trecho: [valor, nível, companheiros, lutas, juros da arena]
const TRECHOS := {
	"1 vila": ["1", 1, [], ["resto@2", "resto@2 resto@1"]],
	"1 vila, com a Una": ["1", 2, ["una"], ["resto@3 resto@2", "fiscalSeis", "oito"]],
	"2 estrada": ["2", 3, [], ["resto@2 resto@1", "resto@3 resto@3", "resto@4 resto@2", "maoLeve@5", "dado dado@2", "resto@5", "fiscalTres resto@4", "restao@9"]],
	"2 cidade": ["3", 4, [], ["resto@10 resto@1", "fiscalTres resto@3", "fiscalNove"]],
	"2 porão": ["3", 4, ["cinco"], ["resto@4 resto@3 resto@2", "dado dado@5 dado@3", "relogio@3 resto@6", "restao@8 resto@3"]],
	"2 torre": ["3", 5, ["cinco"], ["relogio@9 relogio@8", "fiscalTres fiscalNove fiscalTres", "relogio@6 dado dado@6", "relogio@11 fiscalNove", "onze"]],
	"3 rua": ["2", 6, ["cinco"], ["grude@14 grude@21", "maoLeve@14 resto@6", "grude@16 parenteses@24", "duplaA duplaB", "juros@12 juros@5", "juros@12 juros@7 juros@3 empreitada=penhora", "intimacao resto@6", "juros duplaA duplaB"]],
	"3 motel": ["6", 7, ["cinco", "meia"], ["cupido grude@9 grude@6", "intimacao juros cupido@20", "duplaA duplaB intimacao@14", "duplaA duplaB juros@7 resto@9"]],
	"3 avulsos": ["4", 8, ["cinco", "meia"], ["juros@8 juros@3 juros@5", "intimacao@24 porcento@40", "reflexo@12 parenteses@36 intimacao@28", "intimacao@24 cupido resto@11 resto@7", "duplaA@30 duplaB@42 intimacao@15", "carcereiro cadeado@24 cadeado@45"]],
	"4 estrada": ["1", 9, ["cinco", "meia"], ["riscado", "riscado@21 riscado@33", "riscado@35", "capanga@17 capanga@19"]],
	"4 cidade": ["2", 9, ["cinco", "meia"], ["gemeo@29 gemeo@31", "testador@23 capanga@17", "falsoPrimo@49 falsoPrimo@77", "gemeo@41 gemeo@43 capanga@17", "capanga@19 testador@23", "seguranca capanga@17", "seguranca capanga@17 empreitada=salao", "capanga@17 capanga@19 empreitada=velho"]],
	"4 pátio": ["2", 10, ["cinco", "meia", "treze"], ["capanga@17 capanga@19", "capanga@43 testador@23", "capanga@19 capanga@17 capanga@43", "noventaUm"]],
	"4 torre": ["13", 10, ["cinco", "meia", "treze"], ["gemeo@59 gemeo@61 capanga@43", "capanga@19 testador@23 seguranca", "gemeo@71 gemeo@73 falsoPrimo@91", "madrinha"]],
	"5 lago": ["-3", 11, ["cinco", "treze", "menosQuatro"], ["bolaNeve@-14 cobrador@-26 cobrador@-38", "cobrador@-26 cobrador@-38 bolaNeve@-14 frenteFria@-34"], 3],
	"5 cobranças": ["-3", 12, ["cinco", "treze", "menosQuatro"], ["cobrador@-47 cobrador@-62 cobrador@-35", "fiador@-70 devedor@-45 devedor@-53 cobrador@-38", "boleto@-58 avaliador@-66 cobrador@-47", "conta"], 3],
	"3 palácio": ["8", 9, ["cinco", "meia"], ["reflexo@30 grude@15 grude@27", "reflexo@12 reflexo@20 intimacao@28", "duplaA@40 duplaB@27 cupido@49", "prefeito prefeitoVidro"]],
}

func _init() -> void: _ir.call_deferred()
func _ir() -> void:
	Roteiro.carregar(); Mapas.carregar()
	var so: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() else ""
	if "so" in OS.get_cmdline_user_args(): uma = OS.get_cmdline_user_args()[2]
	elif "mao" in OS.get_cmdline_user_args(): mao = true; VEZES = 24
	for t in TRECHOS:
		if not t.begins_with(so): continue
		print("— %s —" % t)
		for l in TRECHOS[t][3]: if uma == "" or l.begins_with(uma): _medir(TRECHOS[t], l)
	quit()

## "tudo" liga manias, roupa e duplas juntas.
func _liga(q: String) -> bool: return q in OS.get_cmdline_user_args() or "tudo" in OS.get_cmdline_user_args()

func _medir(t: Array, l: String) -> void:
	var VEZES := mini(VEZES, 40) if t[2].size() > 1 else VEZES
	var vence := 0; var rodadas := []; var perda := 0.0; var caiu := 0; var caixas := 0
	for s in VEZES:
		var est := Estado.new()
		est.valor = t[0]; est.nivel = t[1]; est.grupo = ["voce"] + t[2]; est.sinais = ["+", "−"] if t[1] < 7 else ["+", "−", "×", "÷"] if t[1] > 7 else ["+", "−", "×"]; est.pode_igualar = true
		est.pode_conluio = t[1] >= 4; est.bandeiras = { "somou": 1 if t[1] >= 3 else 0 }; 
		for k in t[1] - 1: var q: String = est.grupo[k % est.grupo.size()]; est.riscos[q] = est.riscos.get(q, 0) + 1 # mede todo mundo por igual
		if _liga("manias"): est.manias = Manias.TODAS.keys() # o pior caso: todas de uma vez
		if _liga("duplas"): for p in Duplas.NOMES: est.bandeiras["dupla:" + p] = 1
		if _liga("roupa"): # o que dá para ter comprado e achado até ali
			for k in ROUPA: if t[1] >= k: for id in ROUPA[k]: est.itens[id] = 1
			est.retalhos = t[1]; est.zerados = t[1] * 2; Vestir.arrumar(est); est.bandeiras.erase("bolsoAntigo")
		est.curar()
		var r := Distraido.new(s, est)
		r.dado.seed = s * 7919; r.desvia = mao
		var op := { "perder": "pode", "juros": t[4] if t.size() > 4 else 0 }
		for x in l.split(" "): if "=" in x: op[x.get_slice("=", 0)] = x.get_slice("=", 1)
		await r.m.batalhar(Array(l.split(" ")).filter(func(x): return not "=" in x), op)
		var b: Batalha = r.m.ultima
		if b.fim == "vitoria": vence += 1
		rodadas.append(b.rodada); caixas += r.caixas
		if b.fim == "" and s < 40: print("    travou com ", b.vivos().map(func(i): return "%s %s" % [i.nome, N.texto(i.valor)]), " heróis ", b.herois.map(func(h): return N.texto(h.valor)), " tinta ", b.tinta)
		var vida := 0.0; var cheia := 0.0
		for h in b.herois:
			vida += h.vida; cheia += h.vida_max
			if h.vida == 0: caiu += 1
		perda += 1 - vida / cheia
	rodadas.sort()
	print("  %-34s vence %3d%%  rodadas %d a %d, meio %d  perde %2d%% da vida  quedas %d  esquivas %.1f" % [l, 100 * vence / VEZES, rodadas[VEZES / 10], rodadas[VEZES * 9 / 10], rodadas[VEZES / 2], 100 * perda / VEZES, caiu, caixas / float(VEZES)])

class Distraido extends Robo:
	var desvia := false ## a esquiva jogada por alguém que reage devagar (o Robo já tem um "mao", que é a mão esquerda)
	var caixas := 0
	var dado := RandomNumberGenerator.new()
	func batalha(b: Batalha, _op: Dictionary) -> void:
		b.vestigios = {}
		if b.largar(): caixas += 1; b.chegada(_desviar(b) if desvia else null)
		while b.fim == "" and b.rodada < 40:
			var j := b.melhor_jogada()
			if j.t == "operar" and dado.randf() > ACERTO: j = _qualquer(b, j)
			match j.t:
				"igualar": b.igualar(j.alvo)
				"operar": b.agir(j.acao)
				"respirar": b.respirar(j.heroi)
				"levantar": b.levantar(j.heroi, j.quem)
				"passar":
					if b.atacantes().size(): caixas += 1
					b.passar(_desviar(b) if desvia else null)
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

class_name Maos
extends RefCounted
## Joga pela interface de verdade: clica no chão, aperta teclas, passa as falas e deixa a luta se jogar.
## Entende os mesmos pedidos do Robo, então faz o mesmo Percurso.

const Esquiva := preload("res://testes/esquiva.gd")
var desvia := false ## joga também a esquiva, em vez do dano automático
var pr: Principal
var m: Mundo:
	get: return pr.m
var falhas: Array[String] = []
var respostas := {}
var guardar := "" ## pasta onde anotar o estado em cada lugar novo
var _quadro := 0
var _mexeu = null
var _vistos := {}
var quadros := 0
var pedidos: Array = []
var m_conta := false ## no meio de uma conta de mesa

func _init(p: Principal) -> void: pr = p; pr.robo = true; pr.palco.mexer.connect(func(c): _mexeu = c)

func comecar() -> void:
	pr.jogar(3)
	await um()
	while m == null: await um()
	await sossegar()

func tecla(k: Key) -> void:
	for ap in [true, false]:
		var ev := InputEventKey.new(); ev.physical_keycode = k; ev.keycode = k; ev.pressed = ap; Input.parse_input_event(ev)

func um() -> void:
	## Um quadro do jogo, fazendo o que a tela pedir.
	await pr.get_tree().process_frame
	quadros += 1; _quadro += 1
	if pr.luta != null:
		pr.luta.robo = true; pr.luta.b.apego = 60.0 # os vestígios são para as mesas do percurso
		if desvia: pr.luta.piloto = func(g): return Esquiva.pensar(g, true)
	if pr.m == null: return
	if guardar != "": _anotar()
	if _quadro % 7: return
	if pr.aberto is Balcao and pedidos.size() and pr.aberto.visible and not m_conta: _atender(pedidos.pop_front())
	elif pr.aberto != null and not m_conta: tecla(KEY_X)
	elif m_conta: tecla(KEY_Z)
	elif pr.fala_.visible and pr.fala_.ops.get_child_count() and not pr.fala_.ops.get_child(0).is_queued_for_deletion():
		var r := 0
		for k in respostas: if pr.fala_.texto.get_parsed_text().contains(k): r = respostas[k]
		pr.fala_.ops.get_child(r).grab_focus(); tecla(KEY_Z)
	elif m.ocupado and pr.luta == null: tecla(KEY_Z)

## Guarda o estado na primeira vez em cada mapa e em cada luta, para o telas.gd fotografar depois.
func _anotar() -> void:
	var nome := ""; var extra := {}
	if pr.luta != null:
		if pr.luta.has_meta("anotada"): return
		pr.luta.set_meta("anotada", 1)
		nome = "luta_" + "+".join(pr.luta.b.inimigos.map(func(i): return "%s@%s" % [i.get("tipo", i.nome), N.chave(i.original)])); extra = { "luta": pr.luta.b.inimigos.map(func(i): return "%s@%s" % [i.get("tipo", ""), N.chave(i.original)]), "op": pr.luta.op }
	elif calmo(): nome = "mapa_" + m.e.mapa
	if nome == "" or _vistos.has(nome): return
	_vistos[nome] = 1
	var f := FileAccess.open("%s/%02d_%s.json" % [guardar, _vistos.size(), nome], FileAccess.WRITE)
	f.store_string(JSON.stringify({ "estado": m.e.para_dados() }.merged(extra)))

## Aperta o botão certo da mesa ou da loja.
func _atender(x: String) -> void:
	var b: Balcao = pr.aberto
	if b.tipo == "loja":
		if not m.comprar(b.c, x): falhas.append("não deu para comprar %s" % x)
		b._loja(); return
	var alvo := "Desfazer"
	if x == "base" and m.e.valor == m.e.valor_base: return
	if x != "base":
		if m.e.vestigios.get(x.substr(1), 0) < 1: falhas.append("mesa em %s: falta o vestígio de %s" % [m.e.mapa, x.substr(1)]); return
		b.sinal = Robo.SINAL[x[0]]; b.vest = x.substr(1); b._mesa(); alvo = "Fazer a conta"
	for f in b.corpo.get_children(): if f is Button and f.text.begins_with(alvo):
		if f.disabled: falhas.append("mesa em %s recusou %s sendo %s" % [m.e.mapa, x, m.e.valor]); return
		m_conta = true; f.pressed.emit()
		while not b.visible: await um()
		m_conta = false; return
	falhas.append("mesa em %s sem botão para %s" % [m.e.mapa, x])

func calmo() -> bool: return not m.ocupado and pr.aberto == null and pr.luta == null and not pr.palco.travado
func sossegar(max_ := 60 * 240) -> void:
	var seguidos := 0
	for i in max_:
		await um()
		seguidos = seguidos + 1 if calmo() else 0
		if seguidos > 4: return
	falhas.append("a tela ficou presa em %s (fala aberta: %s “%s”)" % [m.e.mapa, pr.fala_.visible, pr.fala_.texto.text])

func ate(id: String) -> void:
	var mapa0 := m.e.mapa
	for tentativa in 25:
		await sossegar()
		if m.e.mapa != mapa0 or falhas.size() > 3: return
		var melhor = null; var alvo = null
		for c in m.coisas:
			if c.id != id or not m.ativa(c): continue
			var k = m.caminho(Vector2i(c.x, c.y))
			if k != null and (melhor == null or k.size() < melhor.size()): melhor = k; alvo = c
		if alvo == null and m.coisas.any(func(c): return c.id == id and c.tipo == "bicho" and not m.ativa(c)): return # já lutamos no caminho
		if alvo == null and tentativa < 12 and m.coisas.any(func(c): return c.id == id and m.ativa(c)): # alguém parado no único caminho: espera sair
			for i in 40: await um()
			continue
		if alvo == null: falhas.append("sem caminho até %s em %s saindo de %s" % [id, m.e.mapa, m.aqui()]); return
		var onde := Palco.pe(alvo.x, alvo.y); var tranca := "visto.%s" % alvo.get("trancada", ""); var vista: int = m.e.bandeiras.get(tranca, 0)
		_mexeu = null
		if m.patio != null and not m.v("patioParado"): await _pelo_patio(alvo)
		if not calmo(): continue
		pr.palco.clicar(onde)
		var parado := 0; var antes := pr.palco.eu.position
		while parado < 40 and calmo() and _mexeu == null and m.e.mapa == mapa0:
			await um()
			parado = parado + 1 if pr.palco.eu.position == antes else 0
			antes = pr.palco.eu.position
		await sossegar()
		if m.e.mapa != mapa0: return
		if _mexeu != null and _mexeu.id == id or m.e.bandeiras.get(tranca, 0) > vista: return
		if alvo.tipo in ["gatilho", "porta"] and (m.aqui() == Vector2i(alvo.x, alvo.y) or not m.ativa(alvo)): return
		if alvo.tipo == "bicho" and not m.ativa(alvo): return
	falhas.append("não consegui chegar em %s (%s), parei em %s" % [id, mapa0, m.aqui()])

func espelho() -> void:
	await sossegar()
	var passos = m.resolver_espelho()
	if passos == null: falhas.append("espelho sem solução em " + m.e.mapa); return
	for d in passos:
		var para := m.aqui() + (d as Vector2i); pr.palco.clicar(Palco.pe(para.x, para.y))
		for i in 90: if m.aqui() != para or pr.palco.rota.size(): await um()
		if m.aqui() != para: falhas.append("não pisei em %s em %s" % [para, m.e.mapa]); return
		if m.v("chapas:" + m.e.mapa): break
	await sossegar()
	if not m.v("chapas:" + m.e.mapa): falhas.append("as chapas não acenderam em " + m.e.mapa)

## Atravessa o Pátio sem cair: planeja no tempo, casa por casa, sabendo quando cada uma some.
const PISADA := 0.3
func _pelo_patio(alvo: Dictionary) -> bool:
	var fim := Vector2i(alvo.x, alvo.y)
	for n in 400:
		if not calmo() or m.patio == null: return false
		var perto: bool = absi(m.aqui().x - fim.x) + absi(m.aqui().y - fim.y) == 1 and not m.livre(fim) or m.aqui() == fim
		if perto: return true
		var ini := [m.aqui(), 0]; var veio := { ini: null }; var fila := [ini]; var k := 0; var achou = null
		while k < fila.size() and achou == null:
			var s: Array = fila[k]; k += 1
			var a: Vector2i = s[0]; var q: float = s[1] * PISADA
			if a == fim or not m.livre(fim) and absi(a.x - fim.x) + absi(a.y - fim.y) == 1: achou = s; break
			if s[1] > 70: continue
			for d in [Vector2i.ZERO] + Mundo.DIRS.values():
				var b: Vector2i = a + d
				if veio.has([b, s[1] + 1]) or d != Vector2i.ZERO and (not m.livre(b) or b != fim and m.coisa_em(b) != null and m.coisa_em(b).tipo in ["porta", "gatilho", "bicho"]): continue
				if [-0.05, 0.15, 0.3, 0.42].any(func(x): return m.patio.buraco_em(b, maxf(0, q + x))) or [0.0, 0.15].any(func(x): return m.patio.buraco_em(a, q + x)): continue
				veio[[b, s[1] + 1]] = s; fila.append([b, s[1] + 1])
		if achou == null: for w in 12: await um()
		else:
			while veio[achou] != null and veio[achou] != ini: achou = veio[achou]
			var para: Vector2i = achou[0]
			if para == m.aqui(): for w in 6: await um()
			else:
				pr.palco.parar(); pr.palco.rota = [para] as Array[Vector2i]
				for w in 40:
					await um()
					if not calmo() or m.aqui() == para and pr.palco.rota.is_empty(): break
	return false

## A última noite: vai para cima de um primo e fica até a lista acabar.
func esperar_patio() -> void:
	await sossegar(); var mapa0 := m.e.mapa; var c := m.patio.casa(19)
	if not await _pelo_patio({ "x": c.x, "y": c.y }): falhas.append("não cheguei à casa 19, parei em %s" % m.aqui()); return
	for i in 60 * 60:
		await um()
		if m.e.mapa != mapa0: await sossegar(); return
	falhas.append("o Pátio não acabou")

## A mão esquerda: vai para um lado de onde ninguém vê e aperta X.
func mao(id: String) -> void:
	await sossegar()
	var q = Robo.lugar_da_mao(m, id)
	if q == null: falhas.append("a mão não alcança %s em %s sem ser vista" % [id, m.e.mapa]); return
	var feitos: int = m.v("afanados") + m.v("devolvidos") + m.v("deixados")
	if m.aqui() != q[0]: pr.palco.parar(); pr.palco.rota = m.caminho(q[0]) # clicar na casa de cima de alguém é falar com a pessoa
	for i in 600: if m.aqui() != q[0] or pr.palco.rota.size(): await um()
	if m.aqui() != q[0]: falhas.append("não cheguei às costas de %s em %s" % [id, m.e.mapa]); return
	m.e.dir = q[1]; pr.palco.virar(q[1])
	for i in 8: await um()
	if not pr.palco.mao.visible: falhas.append("o selo da mão não apareceu para %s em %s (%s)" % [id, m.e.mapa, Mao.olhar(m, m.ao_lado()).t])
	tecla(KEY_X)
	for i in 8: await um()
	await sossegar()
	if m.v("afanados") + m.v("devolvidos") + m.v("deixados") != feitos + 1: falhas.append("a mão não fez nada com %s em %s" % [id, m.e.mapa])

## Passos contados (c b e d). Com um caixote na frente, segura a seta até ele andar, como quem joga; depois pisa onde ele estava.
const SETAS := { "c": "cima", "b": "baixo", "e": "esquerda", "d": "direita" }
func passos(letras: String) -> void:
	for l in letras:
		await sossegar()
		var p: Vector2i = m.aqui() + Mundo.DIRS[l]
		var cx = Caixote.em(m, p)
		if cx != null:
			var antes := [cx.x, cx.y, cx.sumiu]
			Input.action_press(SETAS[l])
			for i in 120: if [cx.x, cx.y, cx.sumiu] == antes: await um()
			Input.action_release(SETAS[l])
			if [cx.x, cx.y, cx.sumiu] == antes: falhas.append("o caixote de %s não foi para %s em %s %s" % [cx.caixote, l, m.e.mapa, p]); return
			await sossegar()
			for i in 240: if pr.palco.escorrega != null: await um() # no gelo você vai atrás do caixote até onde der
			await sossegar()
			if m.aqui() != p - Mundo.DIRS[l]: continue # já escorregou atrás dele
		var casas := Gelo.passo(m, m.aqui(), Mundo.DIRS[l]) # no gelo um passo vai até onde o gelo deixar
		if casas.is_empty(): falhas.append("passo %s em %s bateu em %s" % [l, m.e.mapa, p]); return
		p = casas[-1]
		pr.palco.clicar(Palco.pe(p.x, p.y))
		for i in 240: if m.aqui() != p or pr.palco.rota.size() or pr.palco.escorrega != null: await um()
		if m.aqui() != p: falhas.append("passo %s em %s não chegou em %s (parei em %s)" % [l, m.e.mapa, p, m.aqui()]); return

## O estalo, pela tecla: espera a música acabar e o aplauso passar.
func viola() -> void:
	await sossegar()
	for i in 60 * 12: if m.viola.tocando() or m.viola.folego > 0: await um()
	await sossegar()
	if m.ao_lado() != null: falhas.append("tem alguém ao alcance da mão em %s: o estalo não sai" % m.e.mapa); return
	var antes: int = m.v("violas")
	tecla(KEY_X)
	for i in 30: await um()
	if not m.viola.tocando() or m.v("violas") != antes + 1: falhas.append("o estalo não chamou a viola em %s" % m.e.mapa); return
	var n = pr.palco.viola.cinco()
	if n == null or n.position.distance_to(Palco.pe(m.viola.onde.x, m.viola.onde.y)) > 40: falhas.append("o Cinco não foi tocar onde o estalo pegou")
	for i in 60 * 14: if m.viola.tocando(): await um()
	if m.viola.tocando(): falhas.append("a música não acabou em %s" % m.e.mapa)
	await sossegar()

func ir(ids: String) -> void:
	for id in ids.split(" ", false):
		if falhas.size() > 3: return
		if id == "=": await espelho(); continue
		if id == "~": await esperar_patio(); continue
		if id == "#": await viola(); continue
		if id.begins_with("/"): await passos(id.substr(1)); continue
		if id.ends_with("!"): await mao(id[0]); continue
		if id.contains("["): pedidos = Array(id.get_slice("[", 1).trim_suffix("]").split(","))
		if id.begins_with("+"): await ate(id.get_slice("[", 0)) # coisa posta por um bloco “em mapa”: o nome inteiro
		else: for i in (int(id.substr(2)) if id.length() > 2 and id[1] == "*" else 1): await ate(id[0])
		if pedidos.size(): falhas.append("em %s, %s não abriu mesa nem loja" % [m.e.mapa, id]); pedidos = []

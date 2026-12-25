class_name Maos
extends RefCounted
## Joga pela interface de verdade: clica no chão, aperta teclas, passa as falas e deixa a luta se jogar.
## Entende os mesmos pedidos do Robo, então faz o mesmo Percurso.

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

func _init(p: Principal) -> void: pr = p; pr.palco.mexer.connect(func(c): _mexeu = c)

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
	if pr.luta != null: pr.luta.robo = true
	if pr.m == null: return
	if guardar != "": _anotar()
	if _quadro % 7: return
	if pr.aberto != null: tecla(KEY_X)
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
		if alvo == null: falhas.append("sem caminho até %s em %s saindo de %s" % [id, m.e.mapa, m.aqui()]); return
		var onde := Palco.pe(alvo.x, alvo.y)
		_mexeu = null
		pr.palco.clicar(onde)
		var parado := 0; var antes := pr.palco.eu.position
		while parado < 40 and calmo() and _mexeu == null and m.e.mapa == mapa0:
			await um()
			parado = parado + 1 if pr.palco.eu.position == antes else 0
			antes = pr.palco.eu.position
		await sossegar()
		if m.e.mapa != mapa0: return
		if _mexeu != null and _mexeu.id == id: return
		if alvo.tipo in ["gatilho", "porta"] and (m.aqui() == Vector2i(alvo.x, alvo.y) or not m.ativa(alvo)): return
		if alvo.tipo == "bicho" and not m.ativa(alvo): return
	falhas.append("não consegui chegar em %s (%s), parei em %s" % [id, mapa0, m.aqui()])

func ir(ids: String) -> void:
	for id in ids.split(" "):
		if falhas.size() > 3: return
		await ate(id)

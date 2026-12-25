class_name Caderno
extends Control
## O caderno da Una: tudo o que não precisa estar na tela de jogo mora aqui (docs/INTERFACE.md).
## Uma página só ganha aba quando o jogador tem motivo para abri-la.

signal fechou
var casa: Principal
var aba := 0
var paginas: Array = []
var botoes := []
var corpo := VBoxContainer.new()
var rolagem := ScrollContainer.new()
var _cartao := false ## uma memória aberta por cima

## Página nova: uma linha aqui, sempre no fim (os números das páginas não mudam). "quando" diz se a aba já existe para quem joga.
func _paginas() -> Array: return [
	{ "nome": "Grupo", "pagina": _grupo },
	{ "nome": "Bolso", "pagina": _bolso },
	{ "nome": "Missões", "pagina": _missoes, "quando": func(e: Estado) -> bool: return e.ordem_missoes.size() > 0 },
	{ "nome": "Memórias", "pagina": _memorias, "quando": func(e: Estado) -> bool: return e.memorias.size() > 0 },
	{ "nome": "Encontros", "pagina": _encontros, "quando": func(e: Estado) -> bool: return e.codice.size() > 0 },
	{ "nome": "Ajustes", "pagina": _ajustes, "fim": true },
	{ "nome": "Costumes", "pagina": _costumes, "quando": _tem_costumes },
]

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	paginas = _paginas()
	var f := ColorRect.new(); f.color = Color(Color(casa.palco.p.tinta), 0.9); f.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(f)
	var folha := Folha.new(); add_child(folha); folha.set_anchors_and_offsets_preset(PRESET_CENTER); folha.offset_left = -560; folha.offset_right = 560; folha.offset_top = -315; folha.offset_bottom = 315
	var ab := VBoxContainer.new(); ab.add_theme_constant_override("separation", 10); folha.add_child(ab); ab.position = Vector2(56, 44); ab.custom_minimum_size.x = 190
	var fim := []
	for i in paginas.size():
		var b := Estilo.botao(paginas[i].nome, 22); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size = Vector2(190, 50); ab.add_child(b); botoes.append(b)
		b.visible = not paginas[i].has("quando") or paginas[i].quando.call(casa.m.e)
		b.focus_entered.connect(func(): _abrir(i)); b.pressed.connect(func(): _entrar())
		if paginas[i].get("fim", false): fim.append(b)
	for b in fim: ab.move_child(b, -1) # ajustes ficam por último, por mais páginas que entrem
	var s := Estilo.botao("Fechar", 22, Color("#ffd2c4")); s.alignment = HORIZONTAL_ALIGNMENT_LEFT; ab.add_child(s); s.pressed.connect(func(): fechou.emit())
	folha.add_child(rolagem); rolagem.position = Vector2(292, 44); rolagem.size = Vector2(790, 545); rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; rolagem.follow_focus = true
	rolagem.add_child(corpo); corpo.size_flags_horizontal = SIZE_EXPAND_FILL; corpo.add_theme_constant_override("separation", 14)
	await get_tree().process_frame
	botoes[0].grab_focus()

func _input(ev: InputEvent) -> void:
	if _cartao: return
	if _pede != "": _ouvir_tecla(ev); return
	if ev.is_action_pressed("voltar") or ev.is_action_pressed("caderno"): get_viewport().set_input_as_handled(); Som.toque("pagina"); fechou.emit()

class Folha extends Control:
	func _draw() -> void:
		draw_style_box(Estilo.caixa(Color("#fffdf2"), 16, 10, 6), Rect2(Vector2.ZERO, size))
		for i in range(1, 18): draw_line(Vector2(272, 20 + i * 34), Vector2(size.x - 14, 20 + i * 34), Color("#d5e3f8"), 2)
		draw_line(Vector2(272, 6), Vector2(272, size.y - 6), Color("#ff9d92"), 3)
		for i in 9: var o := Vector2(22, 50 + i * 66); draw_circle(o, 10, Color(Estilo.TINTA, 0.9), true, -1, true); draw_arc(o + Vector2(-14, 0), 15, -0.4, PI * 1.1, 18, Color("#8b98b8"), 6, true)

func _entrar() -> void:
	for x in _focaveis(corpo): x.grab_focus(); return
func _focaveis(n: Node) -> Array:
	var r := []
	for x in n.get_children():
		if x is Control and x.focus_mode == FOCUS_ALL and not (x is Button and x.disabled): r.append(x)
		r.append_array(_focaveis(x))
	return r

# ---------- peças de página ----------
func _txt(t: String, tam := 22, cor := Estilo.TINTA, fonte: Font = null) -> Label:
	var l := Estilo.rotulo(t, tam, cor, fonte); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = SIZE_EXPAND_FILL; corpo.add_child(l); return l
func _tit(t: String) -> void: _txt(t, 32, Estilo.TINTA, Estilo.titulo())
## Título de um bloco dentro da página.
func _sec(t: String) -> void: _txt(t, 23, Estilo.TINTA, Estilo.titulo())

func _abrir(i: int) -> void:
	aba = i; _pede = ""
	for k in botoes.size(): botoes[k].add_theme_stylebox_override("normal", Estilo.caixa(Estilo.FOCO if k == i else Estilo.PAPEL, 11, 4, 4, 11))
	for x in corpo.get_children(): corpo.remove_child(x); x.queue_free()
	rolagem.scroll_vertical = 0
	_tit(paginas[i].nome)
	paginas[i].pagina.call()

func _retrato(q: Dictionary, tam := 84.0) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(tam * 1.25, tam * 1.18)
	var g := Pessoa.criar(q, casa.palco.p, tam); g.position = Vector2(tam * 0.62, tam * 1.1); g.sombra = false; c.add_child(g)
	if g._f.larg * g.escala() > tam * 1.15: g.scale = Vector2.ONE * tam * 1.15 / (g._f.larg * g.escala())
	return c
## Uma linha da página: retrato (ou nada), título, texto de apoio e, se houver, um botão. Devolve a coluna do meio, para quem quiser pôr mais coisa.
## As linhas aceitam foco, para o teclado e o controle conseguirem rolar páginas compridas.
func _linha(q, titulo: String, sub: String, botao: Button = null) -> VBoxContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", StyleBoxEmpty.new()); corpo.add_child(p)
	if botao == null:
		p.focus_mode = FOCUS_ALL; p.focus_neighbor_left = botoes[aba].get_path()
		p.focus_entered.connect(func(): p.add_theme_stylebox_override("panel", Estilo.caixa(Color(Estilo.FOCO, 0.55), 10, 0, 0, 0)))
		p.focus_exited.connect(func(): p.add_theme_stylebox_override("panel", StyleBoxEmpty.new()))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); p.add_child(h)
	if q != null: h.add_child(_retrato(q))
	var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_vertical = SIZE_SHRINK_CENTER; v.add_theme_constant_override("separation", 1); h.add_child(v)
	v.add_child(Estilo.rotulo(titulo, 24, Estilo.TINTA, Estilo.texto(800)))
	if sub != "":
		var l := Estilo.rotulo(sub, 20, Estilo.TINTA_FRACA); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(l)
	if botao != null:
		botao.size_flags_vertical = SIZE_SHRINK_CENTER; botao.focus_neighbor_left = botoes[aba].get_path(); h.add_child(botao)
		botao.custom_minimum_size.x = maxf(botao.custom_minimum_size.x, 150) # botões da mesma coluna com a mesma largura
		var folga := Control.new(); folga.custom_minimum_size.x = 4; h.add_child(folga) # a sombra do botão não encosta na barra de rolar
	return v

# ---------- páginas ----------
func _grupo() -> void:
	var e := casa.m.e
	# o que é do grupo inteiro: nível, tinta e os sinais que vocês sabem
	var topo := HFlowContainer.new(); topo.add_theme_constant_override("h_separation", 22); topo.add_theme_constant_override("v_separation", 6); corpo.add_child(topo) # com muita tinta e todos os sinais, os sinais descem para a linha de baixo
	var nv := Estilo.rotulo("Nível %d" % e.nivel, 22, Estilo.TINTA, Estilo.texto(800)); topo.add_child(nv)
	var xp := Estilo.Barra.new(); xp.custom_minimum_size = Vector2(170, 30); xp.cheio = e.xp / float(e.xp_para()); xp.cor = Estilo.SOL; xp.texto = "%d de %d" % [e.xp, e.xp_para()]; xp.size_flags_vertical = SIZE_SHRINK_CENTER; topo.add_child(xp)
	var t := Luta.Tinteiro.new(); t.max_ = e.tinta_max(); t.tem = e.tinta_max(); t.size_flags_vertical = SIZE_SHRINK_CENTER; topo.add_child(t)
	var ss := HBoxContainer.new(); ss.add_theme_constant_override("separation", 2); ss.size_flags_vertical = SIZE_SHRINK_CENTER; topo.add_child(ss)
	for s in e.sinais + (["="] if e.pode_igualar else []):
		var i := TextureRect.new(); i.texture = Arte.sinal(s, "#ff5a47" if s != "=" else "#ffc21f", "#17246b"); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.custom_minimum_size = Vector2(38, 38); ss.add_child(i)
	for id in e.grupo + e.reserva:
		var g := Vestir.heroi(e, id)
		var q := g.merged({ "valor": e.valor_de(id) }, true)
		var b: Button = null
		if e.reserva.size() and id != "voce":
			b = Estilo.botao("Descansar" if id in e.grupo else "Chamar", 20); b.pressed.connect(func(): _trocar(id))
		var v := _linha(q, "%s%s" % [N.nome(e.valor) if id == "voce" else g.nome, "" if id in e.grupo else "  (na reserva)"], g.get("sobre", "Já foi: " + ", ".join(e.valores.map(func(x): return N.nome(x)))), b)
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); v.add_child(h); v.move_child(h, 1)
		var vida := Estilo.Barra.new(); vida.custom_minimum_size = Vector2(170, 26); vida.cheio = e.vida.get(id, 0) / float(e.vida_max(id)); vida.texto = "%d de %d" % [e.vida.get(id, 0), e.vida_max(id)]; vida.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(vida)
		h.add_child(Estilo.faccoes(q.valor))
		var cresceu := Batente.resumo(e, id)
		if cresceu != "": var r := Estilo.rotulo(cresceu, 19, Estilo.TINTA_FRACA); v.add_child(r); v.move_child(r, 2)

## O que o grupo pegou pelo caminho e não é coisa de bolso: duplas, receitas, manias. Cada bloco só existe depois que a história trouxe o primeiro.
static func _tem_costumes(e: Estado) -> bool: return Duplas.de(e).size() > 0 or bool(e.bandeiras.get("receitas", 0)) or not e.manias.is_empty()
func _costumes() -> void:
	var e := casa.m.e
	var duplas := Duplas.de(e)
	if duplas.size():
		_sec("Duplas"); _txt("A primeira conta de cada dupla, em cada luta, não gasta tinta com o conluio.", 19, Estilo.TINTA_FRACA)
		for p in duplas:
			var par: Array = Array(p.split("_")).map(func(id): return N.nome(e.valor) if id == "voce" else str(Vestir.heroi(e, id).nome))
			var v := _linha(null, Duplas.NOMES[p], ""); var nome := v.get_child(0); v.remove_child(nome) # nome e quem são na mesma linha: com dez duplas, a página não vira rolo
			var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16); v.add_child(h); h.add_child(nome)
			var quem := Estilo.rotulo(" e ".join(par), 20, Estilo.TINTA_FRACA); quem.size_flags_vertical = SIZE_SHRINK_END; h.add_child(quem)
	if e.bandeiras.get("receitas", 0):
		_sec("Receitas da Vó")
		for r in Receitas.TODAS: if Receitas.tem(e, r.id): _linha(null, r.nome, r.sobre)
	if not e.manias.is_empty():
		_sec("Manias")
		for id in e.manias: _linha(null, Manias.TODAS[id].nome, Manias.TODAS[id].sobre)

func _trocar(id: String) -> void:
	var e := casa.m.e
	if id in e.grupo: e.grupo.erase(id); e.reserva.append(id)
	else:
		if e.grupo.size() >= Estado.GRUPO: e.reserva.append(e.grupo.pop_back())
		e.reserva.erase(id); e.grupo.append(id)
	_abrir(0); _entrar()

## O adereço vai para a próxima pessoa do grupo, e depois da última volta para o bolso.
func _passar(id: String) -> void:
	var e := casa.m.e; var ordem: Array = e.grupo + [""]
	Vestir.por(e, id, ordem[(ordem.find(e.vestidos.get(id, "")) + 1) % ordem.size()])
	Som.toque("pega"); casa.palco.grupo(); _abrir(1)
	var b := corpo.find_child("de_" + id, true, false)
	if b != null: b.grab_focus()

func _bolso() -> void:
	var e := casa.m.e
	var hv := HBoxContainer.new(); hv.add_theme_constant_override("separation", 8); corpo.add_child(hv)
	hv.add_child(Painel.Moeda.new()); hv.add_child(Estilo.rotulo(Estilo.virgulas(e.virgulas), 22, Estilo.TINTA if e.virgulas >= 0 else Color("#c02a1c"), Estilo.texto(750)))
	# três gavetas: o que se gasta, o que se veste, o que é da história
	var grupos := { "De comer e beber": [], "Para usar": [], "Da história": [] }
	for id in e.itens:
		var d: Dictionary = Itens.TODOS[id]
		grupos["De comer e beber" if d.has("cura") or d.has("tinta") else "Da história" if d.get("chave", false) else "Para usar"].append(id)
	for nome in grupos:
		if grupos[nome].is_empty(): continue
		_sec(nome)
		for id in grupos[nome]:
			var d: Dictionary = Itens.TODOS[id]; var b: Button = null
			if d.has("cura"):
				b = Estilo.botao("Dividir com o grupo" if e.grupo.size() > 1 else "Comer", 20); b.disabled = e.grupo.all(func(h): return e.vida[h] >= e.vida_max(h))
				b.pressed.connect(func():
					e.guardar_item(id, -1); Som.toque("respira")
					for h in e.grupo: e.vida[h] = mini(e.vida_max(h), e.vida[h] + ceili(Receitas.cura(e, d.cura) / float(e.grupo.size())))
					_abrir(1); botoes[1].grab_focus())
			if Vestir.e_adereco(id):
				var com: String = e.vestidos.get(id, "")
				b = Estilo.botao("No bolso" if com == "" else "Com você" if com == "voce" else "Com %s" % Gente.HEROIS[com].nome, 20); b.name = "de_" + id
				b.pressed.connect(func(): _passar(id))
			_linha(null, "%s%s" % [d.nome, " ×%d" % e.itens[id] if e.itens[id] > 1 else ""], d.sobre.replace("*", ""), b)
	_sec("Vestígios")
	if e.vestigios.is_empty(): _txt("Nenhum. Eles ficam para trás quando alguém opera ou quando você iguala um inimigo.", 20, Estilo.TINTA_FRACA)
	else:
		_txt("Na luta, valem no lugar do seu número. Numa mesa de conta, mudam quem você é.", 20, Estilo.TINTA_FRACA)
		var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 14); corpo.add_child(f)
		var ks: Array = e.vestigios.keys(); ks.sort_custom(func(a, b): return N.real(a) < N.real(b))
		for k in ks:
			var v := VBoxContainer.new(); f.add_child(v); v.add_child(_retrato({ "valor": k, "cor": "cor3" }, 62))
			var l := Estilo.rotulo("×%d" % e.vestigios[k], 20); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)

func _missoes() -> void:
	var e := casa.m.e
	if e.ordem_missoes.is_empty(): _txt("Nada anotado ainda.")
	var feitas := []; var fora := []
	for id in e.ordem_missoes:
		var d: Dictionary = Missoes.TODAS[id]
		if e.missoes[id] == "feita": feitas.append(d.nome)
		elif d.get("principal", false): # a de agora vai em destaque, no alto
			var c := PanelContainer.new(); c.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.AVISO, 10, 4, 4, 14)); corpo.add_child(c)
			var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); c.add_child(v)
			v.add_child(Estilo.rotulo(d.nome, 24, Estilo.TINTA, Estilo.texto(800)))
			var l := Estilo.rotulo(d.passos[e.missoes[id]], 21); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(l)
		else: fora.append(id)
	if fora.size(): _sec("Por fora")
	for id in fora: _linha(null, Missoes.TODAS[id].nome, Missoes.TODAS[id].passos.get(e.missoes[id], ""))
	if feitas.size():
		_sec("Feitas")
		_txt(" · ".join(feitas.map(func(n): return "✓ " + n)), 20, Estilo.TINTA_FRACA)
func _memorias() -> void:
	var e := casa.m.e
	_txt("O que você ainda sabe da Una. Abra uma para lembrar de novo.", 20, Estilo.TINTA_FRACA)
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 12); corpo.add_child(g)
	for id in e.memorias:
		var b := Estilo.botao(Memorias.TODAS[id].titulo, 22, Color("#ffe3ea")); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size = Vector2(370, 54); b.clip_text = true; g.add_child(b)
		b.pressed.connect(func():
			_cartao = true; await Cartoes.memoria(casa, id); _cartao = false
			if is_instance_valid(b): b.grab_focus())
func _encontros() -> void:
	var e := casa.m.e
	_txt("Igualados: %d · zerados: %d · contas feitas: %d" % [e.igualados, e.zerados, e.contas], 20, Estilo.TINTA_FRACA)
	for x in Boato.sabem(e): _txt(x, 20, Estilo.TINTA_FRACA)
	for t in e.codice: if Bichos.TODOS.has(t): _linha(Bichos.TODOS[t], Bichos.TODOS[t].nome, Bichos.TODOS[t].get("sobre", ""))

func _fila() -> HBoxContainer:
	var l := HBoxContainer.new(); l.add_theme_constant_override("separation", 14); corpo.add_child(l); return l

## Trocar as teclas: escolhe o que quer mudar e aperta a tecla (ou o botão do controle) nova.
const FAZ := [["cima", "Andar para cima"], ["baixo", "Andar para baixo"], ["esquerda", "Andar para a esquerda"], ["direita", "Andar para a direita"], ["confirmar", "Falar, escolher, atravessar"], ["voltar", "Voltar"], ["correr", "Correr"], ["caderno", "Abrir o caderno"]]
var _pede := "" ## a ação que está esperando a tecla nova
var _apertar := {} ## ação → botão da lista
var _aviso_tecla: Label
func _teclas() -> void:
	for x in corpo.get_children(): corpo.remove_child(x); x.queue_free()
	rolagem.scroll_vertical = 0; _apertar = {}; _tit("Teclas")
	_aviso_tecla = _txt("Escolha uma linha e aperte a tecla nova, ou o botão do controle.", 20, Estilo.TINTA_FRACA)
	var linhas := VBoxContainer.new(); linhas.add_theme_constant_override("separation", 4); corpo.add_child(linhas)
	for q in FAZ:
		var l := HBoxContainer.new(); linhas.add_child(l); var r := Estilo.rotulo(q[1], 22); r.custom_minimum_size.x = 340; l.add_child(r)
		var b := Estilo.botao("", 20); b.custom_minimum_size.x = 300; _baixo(b); l.add_child(b); _apertar[q[0]] = b
		b.pressed.connect(func(): _pedir_tecla(q[0]))
	var f := _fila()
	var v := Estilo.botao("Voltar", 22); f.add_child(v); v.pressed.connect(func(): _abrir(aba); _entrar())
	var o := Estilo.botao("Como veio de fábrica", 22); f.add_child(o); o.pressed.connect(func(): casa.ajustes.teclas = {}; casa.aplicar_ajustes(); _rotular())
	_rotular(); _entrar()
func _rotular() -> void:
	for a in _apertar:
		var c := Teclas.principal(a, true)
		_apertar[a].text = "aperte a tecla nova" if _pede == a else Teclas.nome(Teclas.principal(a)) + ("  ·  controle %s" % Teclas.nome(c) if c >= 0 and not a in Teclas.DIRECOES else "")
func _pedir_tecla(a: String) -> void:
	await get_tree().process_frame # a tecla que escolheu a linha não vale como resposta
	_pede = a; _aviso_tecla.text = "Esc desiste."; _rotular()
func _ouvir_tecla(ev: InputEvent) -> void:
	if not (ev is InputEventKey or ev is InputEventJoypadButton): return
	get_viewport().set_input_as_handled()
	if not ev.pressed or ev.is_echo(): return
	var a := _pede; var k := Teclas.codigo(ev); _pede = ""
	if k == KEY_ESCAPE: _rotular(); return
	var de := Teclas.acao_de(k)
	if not Teclas.trocar(a, k): Som.toque("nao"); _aviso_tecla.text = "Essa já tem dono fixo. Escolha outra."; _rotular(); return
	casa.ajustes.teclas = Teclas.trocas(); casa.aplicar_ajustes(); Som.toque("confirma"); _rotular()
	if de != "" and de != a: _aviso_tecla.text = "“%s” agora fica em %s." % [FAZ.filter(func(q): return q[0] == de)[0][1], Teclas.nome(Teclas.principal(de, Teclas.do_controle(k)))]

## Botão baixo: a página inteira cabe sem rolar.
func _baixo(b: Button) -> void:
	for k in ["normal", "hover", "pressed", "focus"]:
		var cx := b.get_theme_stylebox(k) as StyleBoxFlat
		if cx != null: cx.content_margin_top = 5; cx.content_margin_bottom = 5
func _ajustes() -> void:
	# uma coisa por linha: o nome à esquerda, o valor à direita, todos na mesma coluna
	var lista := VBoxContainer.new(); lista.add_theme_constant_override("separation", 4); corpo.add_child(lista)
	var par := func(nome: String, c: Control) -> void:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 20); lista.add_child(h)
		var l := Estilo.rotulo(nome, 22); l.custom_minimum_size.x = 280; h.add_child(l); h.add_child(c)
	for q in [["Música", "musica", 0.0, 1.0], ["Efeitos", "efeitos", 0.0, 1.0], ["Velocidade do texto", "texto", 0.5, 3.0]]:
		var s := HSlider.new(); s.min_value = q[2]; s.max_value = q[3]; s.step = 0.1; s.value = casa.ajustes[q[1]]; s.custom_minimum_size = Vector2(340, 32)
		var trilho := Estilo.caixa(Color.WHITE, 8, 0, 4, 6); s.add_theme_stylebox_override("slider", trilho); s.add_theme_stylebox_override("grabber_area", Estilo.caixa(Estilo.SOL, 8, 0, 4, 6)); s.add_theme_stylebox_override("grabber_area_highlight", Estilo.caixa(Estilo.CORAL, 8, 0, 4, 6))
		s.value_changed.connect(func(v): casa.ajustes[q[1]] = v; casa.aplicar_ajustes(); Som.toque("foco"))
		par.call(q[0], s)
	for q in ["cheia", "treme", "esquiva", "ritmo", "una", "corre", "vibra", "painel"]: # o texto vem de Pausa.rotulo, "nome: valor": o botão mostra só o valor
		var b := Estilo.botao(Pausa.rotulo(casa, q).get_slice(": ", 1), 20); b.custom_minimum_size.x = 340
		_baixo(b)
		b.pressed.connect(func(): Pausa.girar(casa, q); b.text = Pausa.rotulo(casa, q).get_slice(": ", 1))
		par.call(Pausa.rotulo(casa, q).get_slice(": ", 0), b)
	var tc := Estilo.botao("trocar", 20); tc.custom_minimum_size.x = 340; _baixo(tc); tc.pressed.connect(_teclas); par.call("Teclas e controle", tc)
	var l2 := HBoxContainer.new(); l2.add_theme_constant_override("separation", 14); corpo.add_child(l2)
	var s := Estilo.botao("Salvar agora", 22); l2.add_child(s); s.pressed.connect(func(): casa.salvar(); s.text = "Salvo"; Som.toque("confirma"))
	var t := Estilo.botao("Salvar e voltar ao começo", 22); l2.add_child(t); t.pressed.connect(func(): casa.salvar(); fechou.emit(); casa.mostrar_titulo())
	_txt("O jogo salva sozinho toda vez que você troca de lugar ou descansa.", 19, Color("#3d4a85"))
	_txt("Na luta, %s atravessa os golpes e Esc para tudo. Segurar %s passa depressa as conversas e a vez dos outros." % [Controle.nome("confirmar"), Controle.nome("voltar")], 19, Color("#3d4a85"))

class_name Caderno
extends Control
## O caderno da Una: grupo, bolso, missões, memórias, quem você já enfrentou e ajustes.

signal fechou
const ABAS := ["Grupo", "Bolso", "Missões", "Memórias", "Encontros", "Ajustes"]
var casa: Principal
var aba := 0
var botoes := []
var corpo := VBoxContainer.new()
var rolagem := ScrollContainer.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var f := ColorRect.new(); f.color = Color(Color(casa.palco.p.tinta), 0.72); f.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(f)
	var folha := Folha.new(); add_child(folha); folha.set_anchors_and_offsets_preset(PRESET_CENTER); folha.offset_left = -560; folha.offset_right = 560; folha.offset_top = -315; folha.offset_bottom = 315
	var ab := VBoxContainer.new(); ab.add_theme_constant_override("separation", 10); folha.add_child(ab); ab.position = Vector2(56, 44); ab.custom_minimum_size.x = 190
	for i in ABAS.size():
		var b := Estilo.botao(ABAS[i], 22); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size = Vector2(190, 50); ab.add_child(b); botoes.append(b)
		b.focus_entered.connect(func(): _abrir(i)); b.pressed.connect(func(): _entrar())
	var s := Estilo.botao("Fechar", 22, Color("#ffd2c4")); s.alignment = HORIZONTAL_ALIGNMENT_LEFT; ab.add_child(s); s.pressed.connect(func(): fechou.emit())
	folha.add_child(rolagem); rolagem.position = Vector2(292, 44); rolagem.size = Vector2(790, 545); rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; rolagem.follow_focus = true
	rolagem.add_child(corpo); corpo.size_flags_horizontal = SIZE_EXPAND_FILL; corpo.add_theme_constant_override("separation", 14)
	await get_tree().process_frame
	botoes[0].grab_focus()

func _input(ev: InputEvent) -> void:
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

func _txt(t: String, tam := 22, cor := Estilo.TINTA, fonte: Font = null) -> Label:
	var l := Estilo.rotulo(t, tam, cor, fonte); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = SIZE_EXPAND_FILL; corpo.add_child(l); return l
func _tit(t: String) -> void: _txt(t, 32, Estilo.TINTA, Estilo.titulo())

func _abrir(i: int) -> void:
	aba = i
	for k in botoes.size(): botoes[k].add_theme_stylebox_override("normal", Estilo.caixa(Color("#bfe9fb") if k == i else Estilo.PAPEL, 11, 4, 4, 11))
	for x in corpo.get_children(): corpo.remove_child(x); x.queue_free()
	rolagem.scroll_vertical = 0
	_tit(ABAS[i])
	[_grupo, _bolso, _missoes, _memorias, _encontros, _ajustes][i].call()

func _retrato(q: Dictionary, tam := 84.0) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(tam * 1.25, tam * 1.18)
	var g := Pessoa.criar(q, casa.palco.p, tam); g.position = Vector2(tam * 0.62, tam * 1.1); g.sombra = false; c.add_child(g)
	if g._f.larg * g.escala() > tam * 1.15: g.scale = Vector2.ONE * tam * 1.15 / (g._f.larg * g.escala())
	return c
func _linha(q, titulo: String, sub: String, botao: Button = null) -> void:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); corpo.add_child(h)
	if q != null: h.add_child(_retrato(q))
	var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_vertical = SIZE_SHRINK_CENTER; v.add_theme_constant_override("separation", 1); h.add_child(v)
	v.add_child(Estilo.rotulo(titulo, 24, Estilo.TINTA, Estilo.texto(800)))
	if sub != "":
		var l := Estilo.rotulo(sub, 20, Color("#3d4a85")); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(l)
	if botao != null: botao.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(botao)

func _grupo() -> void:
	var e := casa.m.e
	_txt("Nível %d · %d de %d de experiência · tinta %d · sinais: %s%s" % [e.nivel, e.xp, e.xp_para(), e.tinta_max(), " ".join(e.sinais) if e.sinais.size() else "nenhum", " =" if e.pode_igualar else ""], 20, Color("#3d4a85"))
	for id in e.grupo + e.reserva:
		var g: Dictionary = Gente.HEROIS[id]
		var q := g.merged({ "valor": e.valor_de(id) }, true)
		var b: Button = null
		if e.reserva.size() and id != "voce":
			b = Estilo.botao("Descansar" if id in e.grupo else "Chamar", 20); b.pressed.connect(func(): _trocar(id))
		_linha(q, "%s%s" % [N.nome(e.valor) if id == "voce" else g.nome, "" if id in e.grupo else "  (na reserva)"], "Integridade %d de %d · %s\n%s" % [e.vida.get(id, 0), e.vida_max(id), Estilo.faccao(q.valor), g.get("sobre", "Já foi: " + ", ".join(e.valores.map(func(x): return N.nome(x))))], b)
func _trocar(id: String) -> void:
	var e := casa.m.e
	if id in e.grupo: e.grupo.erase(id); e.reserva.append(id)
	else:
		if e.grupo.size() >= Estado.GRUPO: e.reserva.append(e.grupo.pop_back())
		e.reserva.erase(id); e.grupo.append(id)
	_abrir(0); _entrar()

func _bolso() -> void:
	var e := casa.m.e
	_txt("%d vírgulas" % e.virgulas, 22, Color("#3d4a85"), Estilo.texto(750))
	for id in e.itens:
		var d: Dictionary = Itens.TODOS[id]; var b: Button = null
		if d.has("cura"):
			b = Estilo.botao("Dividir com o grupo" if e.grupo.size() > 1 else "Comer", 20); b.disabled = e.grupo.all(func(h): return e.vida[h] >= e.vida_max(h))
			b.pressed.connect(func():
				e.guardar_item(id, -1); Som.toque("respira")
				for h in e.grupo: e.vida[h] = mini(e.vida_max(h), e.vida[h] + ceili(d.cura / float(e.grupo.size())))
				_abrir(1); botoes[1].grab_focus())
		_linha(null, "%s%s" % [d.nome, " ×%d" % e.itens[id] if e.itens[id] > 1 else ""], d.sobre, b)
	_txt("Vestígios", 26, Estilo.TINTA, Estilo.titulo())
	if e.vestigios.is_empty(): _txt("Nenhum. Eles ficam para trás quando alguém opera ou quando você iguala um inimigo.", 20)
	else:
		_txt("Na luta, valem no lugar do seu número. Numa mesa de conta, mudam quem você é.", 20)
		var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 14); corpo.add_child(f)
		var ks: Array = e.vestigios.keys(); ks.sort_custom(func(a, b): return N.real(a) < N.real(b))
		for k in ks:
			var v := VBoxContainer.new(); f.add_child(v); v.add_child(_retrato({ "valor": k, "cor": "cor3" }, 62))
			var l := Estilo.rotulo("×%d" % e.vestigios[k], 20); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)

func _missoes() -> void:
	var e := casa.m.e
	if e.ordem_missoes.is_empty(): _txt("Nada anotado ainda.")
	for feita in [false, true]:
		for id in e.ordem_missoes:
			if (e.missoes[id] == "feita") != feita: continue
			var d: Dictionary = Missoes.TODAS[id]
			_linha(null, ("✓ " if feita else "") + d.nome, "Feita." if feita else d.passos[e.missoes[id]])
func _memorias() -> void:
	var e := casa.m.e
	_txt("O que você ainda sabe da Una: %d lembranças." % e.memorias.size() if e.memorias.size() != 1 else "O que você ainda sabe da Una: uma lembrança.", 20, Color("#3d4a85"))
	for id in e.memorias: _linha(null, Memorias.TODAS[id].titulo, Memorias.TODAS[id].texto)
func _encontros() -> void:
	var e := casa.m.e
	_txt("Igualados: %d · zerados: %d · contas feitas: %d" % [e.igualados, e.zerados, e.contas], 20, Color("#3d4a85"))
	for t in e.codice: if Bichos.TODOS.has(t): _linha(Bichos.TODOS[t], Bichos.TODOS[t].nome, Bichos.TODOS[t].get("sobre", ""))

func _ajustes() -> void:
	for q in [["Música", "musica", 0.0, 1.0], ["Efeitos", "efeitos", 0.0, 1.0], ["Velocidade do texto", "texto", 0.5, 3.0]]:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 20); corpo.add_child(h)
		var l := Estilo.rotulo(q[0], 23); l.custom_minimum_size.x = 260; h.add_child(l)
		var s := HSlider.new(); s.min_value = q[2]; s.max_value = q[3]; s.step = 0.1; s.value = casa.ajustes[q[1]]; s.custom_minimum_size = Vector2(340, 40); h.add_child(s)
		var trilho := Estilo.caixa(Color.WHITE, 8, 0, 4, 6); s.add_theme_stylebox_override("slider", trilho); s.add_theme_stylebox_override("grabber_area", Estilo.caixa(Estilo.SOL, 8, 0, 4, 6)); s.add_theme_stylebox_override("grabber_area_highlight", Estilo.caixa(Estilo.CORAL, 8, 0, 4, 6))
		s.value_changed.connect(func(v): casa.ajustes[q[1]] = v; casa.aplicar_ajustes(); Som.toque("foco"))
	var l1 := HBoxContainer.new(); var l2 := HBoxContainer.new()
	for l in [l1, l2]: l.add_theme_constant_override("separation", 14); corpo.add_child(l)
	var c := Estilo.botao("Tela cheia: %s (F11)" % ("sim" if casa.ajustes.cheia else "não"), 22); l1.add_child(c); c.pressed.connect(func(): casa.ajustes.cheia = not casa.ajustes.cheia; casa.aplicar_ajustes(); _abrir(5); _entrar())
	var d := Estilo.botao("Desviar dos golpes: %s" % ("você, na mão" if casa.ajustes.esquiva else "automático"), 22); l1.add_child(d); d.pressed.connect(func(): casa.ajustes.esquiva = not casa.ajustes.esquiva; casa.aplicar_ajustes(); _abrir(5); _entrar())
	var s := Estilo.botao("Salvar agora", 22); l2.add_child(s); s.pressed.connect(func(): casa.salvar(); s.text = "Salvo"; Som.toque("confirma"))
	var t := Estilo.botao("Salvar e voltar ao começo", 22); l2.add_child(t); t.pressed.connect(func(): casa.salvar(); fechou.emit(); casa.mostrar_titulo())
	for par in [["una", "corre"], ["vibra"]]:
		var l := HBoxContainer.new(); l.add_theme_constant_override("separation", 14); corpo.add_child(l)
		for q in par:
			var b := Estilo.botao(Pausa.rotulo(casa, q), 22); l.add_child(b); b.pressed.connect(func(): Pausa.girar(casa, q); b.text = Pausa.rotulo(casa, q))
	_txt("O jogo salva sozinho toda vez que você troca de lugar ou descansa.", 19, Color("#3d4a85"))
	_txt("Teclas: setas ou WASD andam, Z ou Enter confirma, X volta, C abre o caderno, Shift corre. Na luta, setas desviam e Z atravessa; aperte Z quando o anel fechar no inimigo e Esc para pausar. Nas conversas, segure X para passar depressa. Mouse e controle também funcionam.", 19, Color("#3d4a85"))

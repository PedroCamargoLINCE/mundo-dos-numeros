class_name Balcao
extends Control
## Mesa de conta (muda o seu valor) e lojas.

signal fechou
var casa: Principal
var tipo := ""
var c := {}
var corpo := VBoxContainer.new()
var sinal := ""
var vest := ""
var figura: Pessoa
var _segura := false ## a mão está no botão
var _forca := 0.0 ## quanto falta para a conta acontecer (0 a 1)
var _bate := 0.0
var _conta: Array[Control] = [] ## você, o sinal e o vestígio, que se aproximam enquanto a mão aperta
var _ok: Button
var _tecla: Tecla

static func mesa(x: Principal) -> Balcao:
	var b := Balcao.new(); b.casa = x; b.tipo = "mesa"; return b
static func loja(x: Principal, coisa: Dictionary) -> Balcao:
	var b := Balcao.new(); b.casa = x; b.tipo = "loja"; b.c = coisa; return b

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var f := ColorRect.new(); f.color = Color(Color(casa.palco.p.tinta), 0.72); f.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(f)
	var q := PanelContainer.new(); q.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.PAPEL, 18, 10, 6, 30)); add_child(q)
	q.set_anchors_and_offsets_preset(PRESET_CENTER); q.grow_horizontal = GROW_DIRECTION_BOTH; q.grow_vertical = GROW_DIRECTION_BOTH; q.custom_minimum_size = Vector2(900, 0)
	q.add_child(corpo); corpo.add_theme_constant_override("separation", 16)
	if tipo == "mesa": _mesa()
	else: _loja()

func _input(ev: InputEvent) -> void:
	if visible and ev.is_action_pressed("voltar"): get_viewport().set_input_as_handled(); fechou.emit()
const APERTA := 1.05 ## segundos com a mão na mesa
## Mudar quem você é não é um clique: a mão fica na mesa, os dois chegam perto, o coração sobe. Soltou antes, não aconteceu.
func _process(d: float) -> void:
	if _ok == null or not is_instance_valid(_ok): return
	if _segura and not (Input.is_action_pressed("confirmar") or Input.is_action_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)): _segura = false
	_forca = clampf(_forca + d / (APERTA if _segura else -0.3), 0, 1)
	if _conta.size() == 3:
		var k := _forca * _forca * (3 - 2 * _forca); var treme := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 5 * k * k
		_conta[0].get_child(0).position = Vector2(75 + 82 * k, 152) + treme; _conta[2].get_child(0).position = Vector2(75 - 82 * k, 152) - treme; _conta[1].modulate.a = 1 - k
	_ok.queue_redraw()
	if _segura:
		_bate -= d
		if _bate <= 0: _bate = lerpf(0.42, 0.2, _forca); Som.toque("e_coracao", 0.9 + 0.35 * _forca, 0.5 + 0.5 * _forca); Controle.vibrar(0.2, 0.5 * _forca, 0.08)
	if _forca >= 1: _forca = 0.0; _segura = false; _fazer()
func _fazer() -> void:
	if _ok != null and _ok.disabled: return
	_ok = null; visible = false
	await casa.m.usar_mesa(sinal, vest)
	visible = true; _mesa()

func _limpar() -> void: for x in corpo.get_children(): corpo.remove_child(x); x.queue_free()
func _focar(b: Control) -> void: await get_tree().process_frame; if is_instance_valid(b) and b.is_inside_tree(): b.grab_focus()

func _mesa() -> void:
	_limpar()
	var m := casa.m; var e := m.e
	corpo.add_child(Estilo.rotulo("Mesa de conta", 36, Estilo.TINTA, Estilo.titulo()))
	var ks: Array = e.vestigios.keys(); ks.sort_custom(func(a, b): return N.real(a) < N.real(b))
	if ks.is_empty() or e.sinais.is_empty():
		corpo.add_child(Estilo.rotulo("Você precisa de um vestígio para fazer conta aqui.", 24)); _voltar_a_ser(); _sair(); return
	if not sinal in e.sinais: sinal = e.sinais[0]
	if not vest in ks: vest = ks[0]
	var conta := HBoxContainer.new(); conta.alignment = BoxContainer.ALIGNMENT_CENTER; conta.add_theme_constant_override("separation", 14); corpo.add_child(conta)
	var r := m.prever_mesa(sinal, vest)
	_conta = [_gente(e.valor, "voce"), _sinal(sinal), _gente(vest)]
	for x in _conta: conta.add_child(x)
	conta.add_child(_sinal("="))
	conta.add_child(_gente(N.chave(r.valor), "voce") if r.ok else _gente("?"))
	var t := Estilo.rotulo("Você viraria *%s*: %s." % [N.nome(r.valor), Estilo.faccao(r.valor)] if r.ok else r.motivo, 23); t.text = t.text.replace("*", ""); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; corpo.add_child(t)
	var primeiro: Button
	for linha in [["Sinal", e.sinais, "sinal"], ["Vestígio", ks, "vest"]]:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); corpo.add_child(h)
		var l := Estilo.rotulo(linha[0], 22); l.custom_minimum_size.x = 110; h.add_child(l)
		var fl := HFlowContainer.new(); fl.size_flags_horizontal = SIZE_EXPAND_FILL; fl.add_theme_constant_override("h_separation", 10); fl.add_theme_constant_override("v_separation", 10); h.add_child(fl)
		for k in linha[1]:
			var b := Estilo.botao(N.texto(k) + ("" if linha[2] == "sinal" or e.vestigios[k] < 2 else " ×%d" % e.vestigios[k]) if linha[2] == "vest" else k, 25, Color("#bfe9fb") if get(linha[2]) == k else Estilo.PAPEL); b.custom_minimum_size = Vector2(66, 54); fl.add_child(b)
			b.pressed.connect(func(): set(linha[2], k); Som.toque("confirma"); _mesa())
			if get(linha[2]) == k and linha[2] == "vest": primeiro = b
	var ok := Estilo.botao("Fazer a conta", 25, Estilo.SOL); ok.disabled = not r.ok; corpo.add_child(ok)
	_ok = ok; _forca = 0.0
	ok.button_down.connect(func(): _segura = true; _bate = 0.0; ok.set_meta("mao", true))
	ok.pressed.connect(func(): if not ok.has_meta("mao"): _fazer()) # só o robô aperta sem pôr a mão
	ok.draw.connect(func(): if _forca > 0: ok.draw_rect(Rect2(6, ok.size.y - 13, (ok.size.x - 12) * _forca, 7), Estilo.CORAL))
	if e.contas == 0 and r.ok: _tecla = Tecla.criar("confirmar"); ok.add_child(_tecla); _tecla.position = Vector2(ok.size.x - 40, 26); ok.resized.connect(func(): if is_instance_valid(_tecla): _tecla.position.x = ok.size.x - 40)
	_voltar_a_ser(); _sair(); _focar(primeiro)

func _voltar_a_ser() -> void:
	var m := casa.m
	if m.e.valor == m.e.valor_base: return
	var b := Estilo.botao("Desfazer tudo e voltar a ser %s" % N.nome(m.e.valor_base), 21); corpo.add_child(b)
	b.pressed.connect(func(): visible = false; await m.voltar_a_base(); visible = true; _mesa())
func _sair() -> void:
	var b := Estilo.botao("Sair", 23, Color("#ffd2c4")); b.pressed.connect(func(): fechou.emit()); corpo.add_child(b)
	if corpo.get_child_count() < 4: _focar(b)
func _gente(v, quem := "") -> Control:
	var x := Control.new(); x.custom_minimum_size = Vector2(150, 160)
	var q := { "valor": v, "cor": "cor3" }
	if quem != "": q = Vestir.heroi(casa.m.e, quem).merged({ "valor": v }, true)
	var g := Pessoa.criar(q, Paletas.TODAS.vila, 136); g.position = Vector2(75, 152); x.add_child(g)
	if g._f.larg * g.escala() > 150: g.scale = Vector2.ONE * 150 / (g._f.larg * g.escala())
	return x
func _sinal(s: String) -> TextureRect:
	var t := TextureRect.new(); t.texture = Arte.sinal(s, "#ff5a47", "#17246b"); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.custom_minimum_size = Vector2(76, 160); return t

var _item := 0 ## em que linha da loja o foco estava
func _loja() -> void:
	_limpar()
	var e := casa.m.e
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); corpo.add_child(h)
	var a := Estilo.rotulo(c.nome, 34, Estilo.TINTA, Estilo.titulo()); a.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(a)
	var mo := Painel.Moeda.new(); mo.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(mo)
	h.add_child(Estilo.rotulo(Estilo.virgulas(e.virgulas), 24, Estilo.TINTA if e.virgulas >= 0 else Color("#c02a1c"), Estilo.texto(750)))
	# uma linha por coisa; o que ela faz aparece embaixo, só para a linha em foco. A lista rola quando a loja é grande.
	var ids: PackedStringArray = c.vende.split(",")
	var rola := ScrollContainer.new(); rola.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; rola.follow_focus = true; rola.custom_minimum_size.y = mini(ids.size(), 5) * 64 + 4; corpo.add_child(rola)
	var lista := VBoxContainer.new(); lista.size_flags_horizontal = SIZE_EXPAND_FILL; lista.add_theme_constant_override("separation", 10); rola.add_child(lista)
	var sobre := Estilo.rotulo("", 21, Estilo.TINTA_FRACA); sobre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; sobre.custom_minimum_size.y = 62; corpo.add_child(sobre)
	var linhas: Array[Button] = []
	for k in ids.size():
		var id := ids[k]
		var d := casa.m.mercadoria(c, id); var preco: int = d.preco; var unico: bool = d.tem and Vestir.e_adereco(id); var como := "tem" if unico else Fiado.como(casa.m, c, preco)
		var b := Estilo.botao("%s%s" % [d.nome, "   (você tem %d)" % d.tem if d.tem and not unico else ""], 23); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size.y = 54; lista.add_child(b); linhas.append(b)
		var p := Estilo.rotulo("já é de vocês" if unico else str(preco), 20 if unico else 24, Estilo.TINTA_FRACA if unico else Estilo.TINTA if como == "compra" else Color("#c02a1c"), Estilo.titulo()); p.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(p)
		p.set_anchors_and_offsets_preset(PRESET_CENTER_RIGHT); p.grow_horizontal = GROW_DIRECTION_BEGIN; p.offset_right = -18; p.offset_left = -18; p.offset_top = -17
		b.focus_entered.connect(func(): _item = k; sobre.text = d.sobre.replace("*", "") + { "compra": "", "tem": "", "fiado": "  Vai para a caderneta.", "cheia": "  Não cabe na sua página da caderneta." }.get(como, "  Faltam %d vírgulas." % (preco - maxi(0, e.virgulas))))
		b.pressed.connect(func():
			if como == "oferece":
				visible = false
				var assinou := await Fiado.oferecer(casa.m, c)
				visible = true
				if not assinou: _loja(); return
			if casa.m.comprar(c, id):
				Som.toque("moeda")
				if Vestir.e_adereco(id): visible = false; await Vestir.oferecer(casa.m, id); visible = true
				_loja()
			else: Som.toque("nao"))
	var notas := []
	if c.has("dobro") and Roteiro.vale(c.dobro, casa.m): notas.append("Para gente da sua facção, aqui tudo custa o dobro.")
	if Procurado.caro(casa.m): notas.append("Com tanta vigilância em cima de você, tudo fica mais caro.")
	if notas.size(): corpo.add_child(Estilo.rotulo(" ".join(notas), 20, Color("#c02a1c")))
	var s := Estilo.botao("Sair", 23, Color("#ffd2c4")); s.pressed.connect(func(): fechou.emit()); corpo.add_child(s)
	_focar(linhas[clampi(_item, 0, linhas.size() - 1)] if linhas.size() else s)

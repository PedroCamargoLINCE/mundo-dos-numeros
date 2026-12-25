class_name Dialogo
extends Control
## Caixa de fala com retrato, letra por letra, e escolhas.

signal confirmou
var caixa := Panel.new()
var texto := Estilo.rico("", 27)
var nome := Label.new()
var faccao := Label.new()
var _cores: HBoxContainer
var seta := Label.new()
var ops := VBoxContainer.new()
var retrato: Pessoa
var paleta: Dictionary = Paletas.TODAS.vila
var velocidade := 1.0
var esperando := false
var _voz := 0

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false
	add_child(caixa)
	caixa.mouse_filter = MOUSE_FILTER_IGNORE
	caixa.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.PAPEL, 18, 8, 5))
	caixa.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	caixa.offset_left = -500; caixa.offset_right = 500; caixa.offset_top = -200; caixa.offset_bottom = -30
	caixa.add_child(texto)
	texto.set_anchors_and_offsets_preset(PRESET_FULL_RECT); texto.offset_left = 30; texto.offset_right = -34; texto.offset_top = 34; texto.offset_bottom = -14
	nome.add_theme_font_override("font", Estilo.titulo()); nome.add_theme_font_size_override("font_size", 23); nome.add_theme_color_override("font_color", Color.WHITE)
	nome.add_theme_stylebox_override("normal", _etiqueta(Estilo.CORAL)); nome.position = Vector2(200, -24)
	caixa.add_child(nome)
	faccao.add_theme_font_override("font", Estilo.texto(700)); faccao.add_theme_font_size_override("font_size", 17); faccao.add_theme_color_override("font_color", Estilo.TINTA)
	faccao.add_theme_stylebox_override("normal", _etiqueta(Estilo.PAPEL)); caixa.add_child(faccao)
	seta.text = "▼"; seta.add_theme_color_override("font_color", Estilo.CORAL); seta.add_theme_font_size_override("font_size", 22)
	caixa.add_child(seta); seta.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT); seta.offset_left = -46; seta.offset_top = -42
	add_child(ops)
	ops.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM); ops.grow_vertical = GROW_DIRECTION_BEGIN; ops.grow_horizontal = GROW_DIRECTION_BEGIN
	ops.offset_right = 494; ops.offset_left = 494; ops.offset_bottom = -222; ops.offset_top = -222
	ops.add_theme_constant_override("separation", 10)

func _etiqueta(c: Color) -> StyleBoxFlat:
	var s := Estilo.caixa(c, 9, 0, 4, 5); s.content_margin_left = 14; s.content_margin_right = 14
	return s

## Segurar X passa as falas depressa. Para nas escolhas.
var _preso := 0.0
func _process(d: float) -> void:
	_preso = _preso + d if visible and esperando and Input.is_action_pressed("voltar") else (_preso if visible and Input.is_action_pressed("voltar") else 0.0)
	if _preso > 0.45: _preso -= 0.07; confirmou.emit()
	if visible: seta.position.y = caixa.size.y - 44 + sin(Time.get_ticks_msec() / 160.0) * 4

func _unhandled_input(ev: InputEvent) -> void:
	if not visible or not esperando: return
	if ev.is_action_pressed("confirmar") or ev.is_action_pressed("voltar") or (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled(); confirmou.emit()

func _montar(q, t: String) -> void:
	visible = true
	caixa.visible = t != ""
	texto.text = Estilo.realce(t); texto.visible_ratio = 0; seta.visible = false
	if retrato != null: retrato.queue_free(); retrato = null
	nome.visible = q != null; faccao.visible = q != null and q.has("valor")
	if _cores != null: _cores.visible = false
	_voz = 0
	# quem fala de dentro da sua cabeça fala no escuro
	var dentro: bool = q != null and q.get("dentro", false)
	caixa.add_theme_stylebox_override("panel", Estilo.caixa(Color("#1b2350") if dentro else Estilo.PAPEL, 18, 8, 5))
	texto.offset_left = 38 if q == null else 204
	texto.add_theme_color_override("default_color", Color("#4a5388") if q == null else Color("#fff6dc") if dentro else Estilo.TINTA)
	# a caixa cresce para cima quando a fala é comprida
	var alto := maxf(170, texto.get_content_height() + 60)
	caixa.offset_top = -30 - alto; ops.offset_top = caixa.offset_top - 22; ops.offset_bottom = ops.offset_top
	if q == null: return
	nome.text = q.nome; nome.reset_size()
	if q.has("valor"):
		retrato = Pessoa.criar(q, paleta, 176); retrato.sombra = false
		retrato.position = Vector2(104, alto - 16); caixa.add_child(retrato)
		if retrato._f.larg * retrato.escala() > 176: retrato.scale = Vector2.ONE * 176 / (retrato._f.larg * retrato.escala())
		faccao.text = "dentro de você" if dentro else Estilo.faccao(q.valor); faccao.reset_size(); faccao.position = Vector2(nome.position.x + nome.size.x + 10, -19)
		# as facções de quem fala, cada uma na sua cor (a mesma do caderno)
		if _cores != null: _cores.queue_free(); _cores = null
		faccao.visible = dentro
		if not dentro: _cores = Estilo.faccoes(q.valor, 3); caixa.add_child(_cores); _cores.position = Vector2(nome.position.x + nome.size.x + 10, -17)
		_voz = int(absf(N.real(q.valor)) if not q.valor is String or q.valor != "∞" else 0) + 1

func _escrever() -> void:
	var n := texto.get_total_character_count()
	var letra := 0.0
	esperando = true
	var pulou := [false]
	var pula := func(): pulou[0] = true
	confirmou.connect(pula, CONNECT_ONE_SHOT)
	var ultimo := 0
	var limpo := texto.get_parsed_text()
	while letra < n and not pulou[0]:
		await get_tree().process_frame
		var pausa := 1.0
		if ultimo > 0 and ultimo < n and limpo[ultimo - 1] in ".!?…": pausa = 0.12
		elif ultimo > 0 and limpo[ultimo - 1] in ",:;": pausa = 0.3
		letra += get_process_delta_time() * 52.0 * velocidade * pausa
		texto.visible_characters = int(letra)
		if int(letra) / 3 != ultimo / 3 and _voz: Som.voz(_voz)
		ultimo = int(letra)
		if retrato != null: retrato.estica = Vector2(1, 1.0 + 0.035 * absf(sin(letra * 0.7)))
	if confirmou.is_connected(pula): confirmou.disconnect(pula)
	texto.visible_ratio = 1
	if retrato != null: retrato.estica = Vector2.ONE

func dizer(q, t: String) -> void:
	_montar(q, t)
	await _escrever()
	seta.visible = true
	await confirmou
	Som.toque("passa")
	esperando = false; visible = false

func escolher(q, t: String, lista: Array) -> int:
	_montar(q, t)
	if t != "": await _escrever()
	esperando = false
	var r := await opcoes(lista)
	visible = false
	return r

## Quem vinha apertando para passar a fala não escolhe sem querer: a escolha só pega a tecla depois que a mão descansa.
const DESCANSO := 0.28
func _mao_parar(feito: Array) -> void:
	var quieta := 0.0; var total := 0.0
	while quieta < DESCANSO and total < 4.0 and feito[0] < 0:
		var d := get_process_delta_time(); total += d
		quieta = 0.0 if Input.is_action_pressed("confirmar") or Input.is_action_pressed("voltar") else quieta + d
		if Input.get_vector("esquerda", "direita", "cima", "baixo") != Vector2.ZERO: return # já está escolhendo
		await get_tree().process_frame

func opcoes(lista: Array) -> int:
	for f in ops.get_children(): f.queue_free()
	var feito := [-1]
	var botoes := []
	for i in lista.size():
		var b := Estilo.botao(lista[i], 25); b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(300, 52)
		b.pressed.connect(func(): feito[0] = i)
		ops.add_child(b); botoes.append(b)
	for i in botoes.size():
		botoes[i].focus_neighbor_top = botoes[i - 1].get_path(); botoes[i].focus_neighbor_bottom = botoes[(i + 1) % botoes.size()].get_path()
	await get_tree().process_frame
	await _mao_parar(feito)
	if feito[0] < 0 and not botoes.any(func(b): return b.has_focus()): botoes[0].grab_focus()
	while feito[0] < 0: await get_tree().process_frame
	Som.toque("confirma")
	for b in botoes: b.queue_free()
	return feito[0]

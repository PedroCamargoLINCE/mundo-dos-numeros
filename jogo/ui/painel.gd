class_name Painel
extends Control
## O painel do mapa, quieto. Só quem você é fica sempre à vista. O resto (vírgulas, vigilância,
## o que fazer) aparece quando muda, fica uns segundos e some. Parar de andar traz tudo de volta.
## As regras estão em docs/INTERFACE.md.

const FICA := { "bolso": 5.0, "olho": 6.0, "obj": 9.0 } ## segundos à vista depois de mudar
const PARADO := 3.0 ## segundos sem andar até o painel inteiro voltar

var cartao := PanelContainer.new()
var nome := Estilo.rotulo("", 24, Estilo.TINTA, Estilo.titulo())
var faccao := Estilo.rotulo("", 17, Estilo.TINTA_FRACA, Estilo.texto(650))
var selos := HBoxContainer.new()
var bolso := PanelContainer.new()
var dinheiro := Estilo.rotulo("", 19, Estilo.TINTA, Estilo.texto(750))
var vigia := PanelContainer.new()
var olho := Olho.new()
var objetivo := Estilo.rotulo("", 19, Estilo.TINTA)
var caixa_obj := PanelContainer.new()
var lugar_ := Estilo.rotulo("", 40, Color.WHITE, Estilo.titulo())
var dicas := VBoxContainer.new() ## encaixe vazio, embaixo à direita: teclas que aparecem na hora em que servem
var sempre := false ## para quem prefere tudo à vista o tempo todo
var _falta := { "bolso": 0.0, "olho": 0.0, "obj": 0.0 }
var _antes := {}
var _mundo: Mundo
var _parado := 0.0
var _onde := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	add_child(cartao); cartao.position = Vector2(20, 18); cartao.mouse_filter = MOUSE_FILTER_IGNORE
	cartao.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.PAPEL, 12, 5, 4, 12))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); cartao.add_child(v)
	v.add_child(nome); v.add_child(faccao)
	add_child(selos); selos.add_theme_constant_override("separation", 10); selos.mouse_filter = MOUSE_FILTER_IGNORE
	for q in [[bolso, [Moeda.new(), dinheiro]], [vigia, [olho]]]:
		var c: PanelContainer = q[0]; c.mouse_filter = MOUSE_FILTER_IGNORE; c.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.PAPEL, 10, 0, 3, 7)); c.modulate.a = 0; c.visible = false
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 7); c.add_child(h)
		for x in q[1]: h.add_child(x)
		selos.add_child(c)
	add_child(caixa_obj); caixa_obj.mouse_filter = MOUSE_FILTER_IGNORE; caixa_obj.modulate.a = 0
	caixa_obj.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.AVISO, 10, 0, 3, 10))
	objetivo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; objetivo.custom_minimum_size.x = 400; caixa_obj.add_child(objetivo)
	add_child(dicas); dicas.mouse_filter = MOUSE_FILTER_IGNORE; dicas.alignment = BoxContainer.ALIGNMENT_END; dicas.add_theme_constant_override("separation", 8)
	dicas.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT); dicas.grow_horizontal = GROW_DIRECTION_BEGIN; dicas.grow_vertical = GROW_DIRECTION_BEGIN
	dicas.offset_right = -22; dicas.offset_left = -22; dicas.offset_top = -22; dicas.offset_bottom = -22
	add_child(lugar_); lugar_.set_anchors_and_offsets_preset(PRESET_CENTER_TOP); lugar_.grow_horizontal = GROW_DIRECTION_BOTH; lugar_.offset_top = 128; lugar_.modulate.a = 0
	lugar_.add_theme_constant_override("outline_size", 20); lugar_.add_theme_color_override("font_outline_color", Estilo.TINTA)

func lugar(t: String) -> void:
	lugar_.text = t
	var w := create_tween(); w.tween_property(lugar_, "modulate:a", 1.0, 0.35); w.tween_interval(1.7); w.tween_property(lugar_, "modulate:a", 0.0, 0.6)

## Traz o painel inteiro de volta por uns segundos (ao fechar o caderno, ao sair de uma loja).
func lembrar(s := 4.0) -> void:
	for k in _falta: _falta[k] = maxf(_falta[k], s)

## eu: onde você aparece na tela. A caixa que ficar por cima de você some um pouco.
func mostrar(m: Mundo, livre: bool, eu := Vector2(-999, -999)) -> void:
	var d := get_process_delta_time()
	var o := m.objetivo()
	var agora := { "bolso": m.e.virgulas, "olho": m.e.vigilancia, "obj": o, "mapa": m.e.mapa }
	if m != _mundo: # jogo aberto agora: nada "mudou", mas o que fazer aparece
		_mundo = m; _antes = agora.duplicate(); _falta = { "bolso": 0.0, "olho": 0.0, "obj": FICA.obj }
	for k in FICA: if agora[k] != _antes[k]: _falta[k] = FICA[k]
	if agora.mapa != _antes.mapa: _falta.obj = maxf(_falta.obj, 5.0)
	_antes = agora
	_parado = _parado + d if livre and eu.distance_to(_onde) < 2.0 else 0.0
	_onde = eu
	var tudo: bool = sempre or _parado > PARADO
	var no_tabuleiro: bool = m.patio != null and m.patio.numero(m.aqui()) > 0 # no Pátio, cada casa precisa aparecer
	var ve := { # o que está à vista agora
		"bolso": tudo and m.e.virgulas > 0 or _falta.bolso > 0,
		"olho": tudo and m.e.vigilancia > 0 or _falta.olho > 0 or m.e.vigilancia >= 50, # perigo não se esconde
		"obj": (tudo or _falta.obj > 0) and o != "" and not no_tabuleiro,
	}
	for k in _falta: _falta[k] = maxf(0.0, _falta[k] - d)
	modulate.a = move_toward(modulate.a, 1.0 if livre else 0.0, d * 5.5)
	nome.text = N.nome(m.e.valor); faccao.text = Estilo.faccao(m.e.valor)
	dinheiro.text = "%d vírgulas" % m.e.virgulas if m.e.virgulas != 1 else "1 vírgula"
	olho.nivel = m.e.vigilancia
	objetivo.text = o if o != "" else objetivo.text
	selos.position = Vector2(22, cartao.position.y + cartao.size.y + 12)
	caixa_obj.size = caixa_obj.get_combined_minimum_size(); caixa_obj.position = Vector2(20, size.y - caixa_obj.size.y - 22)
	for q in [[bolso, ve.bolso], [vigia, ve.olho], [caixa_obj, ve.obj], [cartao, true]]:
		var c: Control = q[0]
		var em_cima: bool = c.get_global_rect().grow_individual(34, 6, 34, 40).has_point(eu)
		if q[1] and not c.visible: c.visible = true; c.modulate.a = 0.0
		c.modulate.a = move_toward(c.modulate.a, 0.0 if not q[1] else 0.18 if em_cima else 1.0, d * 4.0)
		if not q[1] and c.modulate.a <= 0.0 and c != cartao: c.visible = false

## A moeda do mundo é a vírgula.
class Moeda extends Control:
	func _init() -> void: custom_minimum_size = Vector2(24, 24); mouse_filter = MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var c := Vector2(12, 13)
		draw_circle(c, 11, Estilo.TINTA, true, -1, true); draw_circle(c, 8.2, Estilo.SOL, true, -1, true)
		draw_circle(c + Vector2(0.5, -1.5), 3.1, Estilo.TINTA, true, -1, true)
		draw_colored_polygon(PackedVector2Array([c + Vector2(3.4, -1), c + Vector2(-2.2, 6.4), c + Vector2(-0.6, 0.4)]), Estilo.TINTA)

## O olho da Régua: abre conforme a vigilância.
class Olho extends Control:
	var nivel := 0: set = _n
	func _init() -> void: custom_minimum_size = Vector2(108, 26); mouse_filter = MOUSE_FILTER_IGNORE
	func _n(v: int) -> void: if v != nivel: nivel = v; queue_redraw()
	func _draw() -> void:
		var a := nivel / 100.0; var c := Vector2(16, 14); var ink := Estilo.TINTA
		var ab := 2.0 + a * 9.0
		var pts := PackedVector2Array()
		for i in 25: var k := i / 24.0 * TAU; pts.append(c + Vector2(cos(k) * 15, sin(k) * ab))
		draw_colored_polygon(pts, Color.WHITE); draw_polyline(pts, ink, 3, true)
		draw_circle(c, minf(6, ab), Estilo.CORAL if nivel >= 50 else ink, true, -1, true)
		draw_rect(Rect2(38, 9, 68, 11), Color.WHITE); draw_rect(Rect2(38, 9, 68 * a, 11), Estilo.CORAL if nivel >= 50 else Estilo.SOL); draw_rect(Rect2(38, 9, 68, 11), ink, false, 3)

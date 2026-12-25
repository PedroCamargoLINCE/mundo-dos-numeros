class_name Painel
extends Control
## Alto da tela: quem você é agora, vírgulas, vigilância e o que fazer.

var cartao := PanelContainer.new()
var nome := Estilo.rotulo("", 24, Estilo.TINTA, Estilo.titulo())
var faccao := Estilo.rotulo("", 17, Color("#3d4a85"), Estilo.texto(650))
var dinheiro := Estilo.rotulo("", 20, Estilo.TINTA, Estilo.texto(750))
var olho := Olho.new()
var objetivo := Estilo.rotulo("", 19, Estilo.TINTA)
var caixa_obj := PanelContainer.new()
var lugar_ := Estilo.rotulo("", 40, Color.WHITE, Estilo.titulo())
var dica := Estilo.rotulo("C  caderno     Z  falar     Shift  correr", 17, Estilo.TINTA, Estilo.texto(650))

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	add_child(cartao); cartao.position = Vector2(20, 18); cartao.mouse_filter = MOUSE_FILTER_IGNORE
	cartao.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.PAPEL, 12, 5, 4, 12))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); cartao.add_child(v)
	v.add_child(nome); v.add_child(faccao)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16); v.add_child(h)
	h.add_child(dinheiro); h.add_child(olho)
	add_child(caixa_obj); caixa_obj.mouse_filter = MOUSE_FILTER_IGNORE
	caixa_obj.add_theme_stylebox_override("panel", Estilo.caixa(Color("#fff3c4"), 10, 0, 3, 10))
	objetivo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; objetivo.custom_minimum_size.x = 400; caixa_obj.add_child(objetivo)
	add_child(dica); dica.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT); dica.grow_horizontal = GROW_DIRECTION_BEGIN; dica.offset_right = -22; dica.offset_left = -22; dica.offset_top = -56; dica.offset_bottom = -22
	dica.add_theme_stylebox_override("normal", Estilo.caixa(Color("#fffdf2"), 9, 0, 3, 7))
	add_child(lugar_); lugar_.set_anchors_and_offsets_preset(PRESET_CENTER_TOP); lugar_.grow_horizontal = GROW_DIRECTION_BOTH; lugar_.offset_top = 128; lugar_.modulate.a = 0
	lugar_.add_theme_constant_override("outline_size", 20); lugar_.add_theme_color_override("font_outline_color", Estilo.TINTA)

func lugar(t: String) -> void:
	lugar_.text = t
	var w := create_tween(); w.tween_property(lugar_, "modulate:a", 1.0, 0.35); w.tween_interval(1.7); w.tween_property(lugar_, "modulate:a", 0.0, 0.6)

## eu: onde você aparece na tela. A caixa que ficar por cima de você some um pouco.
func mostrar(m: Mundo, livre: bool, eu := Vector2(-999, -999)) -> void:
	var no_tabuleiro: bool = m.patio != null and m.patio.numero(m.aqui()) > 0 # no Pátio, cada casa precisa aparecer
	for c in [cartao, caixa_obj]: c.modulate.a = move_toward(c.modulate.a, 0.0 if no_tabuleiro and c == caixa_obj else 0.18 if Rect2(c.position, c.size).grow_individual(34, 6, 34, 40).has_point(eu) else 1.0, 0.07)
	modulate.a = move_toward(modulate.a, 1.0 if livre else 0.0, 0.09)
	nome.text = N.nome(m.e.valor); faccao.text = Estilo.faccao(m.e.valor)
	dinheiro.text = "%d vírgulas" % m.e.virgulas
	olho.nivel = m.e.vigilancia
	var o := m.objetivo()
	caixa_obj.visible = o != ""
	objetivo.text = o
	caixa_obj.size = caixa_obj.get_combined_minimum_size(); caixa_obj.position = Vector2(20, size.y - caixa_obj.size.y - 22)
	dica.modulate.a = 1.0 if m.e.passos < 160 else move_toward(dica.modulate.a, 0.0, 0.01)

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

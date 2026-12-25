class_name Painel
extends Control
## O painel do mapa, quieto. Só quem você é fica sempre à vista. O resto (vírgulas, vigilância,
## o que fazer) aparece quando muda, fica uns segundos e some. Parar de andar traz tudo de volta.
## As regras estão em docs/INTERFACE.md.

const FICA_OBJ := 9.0 ## segundos que o recado fica à vista depois de mudar
const PARADO := 3.0 ## segundos sem andar até o painel inteiro voltar

var cartao := PanelContainer.new()
var nome := Estilo.rotulo("", 24, Estilo.TINTA, Estilo.titulo())
var faccao := HBoxContainer.new() ## as facções de agora, cada uma na sua cor
var _valor = null
var selos := HBoxContainer.new()
var dinheiro := Estilo.rotulo("", 19, Estilo.TINTA, Estilo.texto(750))
var olho := Olho.new()
var _selos := {} ## id -> { caixa, le, pinta, fixo, fica, falta, antes }
var objetivo := Estilo.rotulo("", 19, Estilo.TINTA)
var caixa_obj := PanelContainer.new()
var lugar_ := Estilo.rotulo("", 40, Color.WHITE, Estilo.titulo())
var dicas := VBoxContainer.new() ## encaixe vazio, embaixo à direita: teclas que aparecem na hora em que servem
var sempre := false ## para quem prefere tudo à vista o tempo todo
var _falta_obj := 0.0
var _antes := {}
var _mundo: Mundo
var _parado := 0.0
var _onde := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	add_child(cartao); cartao.position = Vector2(20, 18); cartao.mouse_filter = MOUSE_FILTER_IGNORE
	cartao.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.PAPEL, 12, 5, 4, 12))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); cartao.add_child(v)
	v.add_child(nome); v.add_child(faccao); faccao.add_theme_constant_override("separation", 6); v.add_theme_constant_override("separation", 2)
	add_child(selos); selos.add_theme_constant_override("separation", 10); selos.mouse_filter = MOUSE_FILTER_IGNORE
	selo("bolso", [Moeda.new(), dinheiro], func(m: Mundo): return m.e.virgulas, func(m: Mundo): dinheiro.text = Estilo.virgulas(m.e.virgulas); dinheiro.add_theme_color_override("font_color", Estilo.TINTA if m.e.virgulas >= 0 else Color("#c02a1c")))
	selo("olho", [olho], func(m: Mundo): return m.e.vigilancia * 8 + Procurado.lista(m).size() * 2 + int(Procurado.disfarce(m)), func(m: Mundo): olho.nivel = m.e.vigilancia; _cartaz(m), func(m: Mundo): return m.e.vigilancia >= 50, 6.0) # perigo não se esconde; o selo também volta quando o cartaz ganha número ou você deixa de ser um deles
	add_child(caixa_obj); caixa_obj.mouse_filter = MOUSE_FILTER_IGNORE; caixa_obj.modulate.a = 0
	caixa_obj.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.AVISO, 10, 0, 3, 10))
	objetivo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; objetivo.custom_minimum_size.x = 400; caixa_obj.add_child(objetivo)
	add_child(dicas); dicas.mouse_filter = MOUSE_FILTER_IGNORE; dicas.alignment = BoxContainer.ALIGNMENT_END; dicas.add_theme_constant_override("separation", 8)
	dicas.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT); dicas.grow_horizontal = GROW_DIRECTION_BEGIN; dicas.grow_vertical = GROW_DIRECTION_BEGIN
	dicas.offset_right = -22; dicas.offset_left = -22; dicas.offset_top = -22; dicas.offset_bottom = -22
	add_child(lugar_); lugar_.set_anchors_and_offsets_preset(PRESET_CENTER_TOP); lugar_.grow_horizontal = GROW_DIRECTION_BOTH; lugar_.offset_top = 128; lugar_.modulate.a = 0
	lugar_.add_theme_constant_override("outline_size", 20); lugar_.add_theme_color_override("font_outline_color", Estilo.TINTA)

func lugar(t: String) -> void:
	lugar_.text = t; lugar_.add_theme_font_size_override("font_size", 40 if t.length() <= 24 else 31) # nome comprido não atravessa a tela inteira
	var w := create_tween(); w.tween_property(lugar_, "modulate:a", 1.0, 0.35); w.tween_interval(1.7); w.tween_property(lugar_, "modulate:a", 0.0, 0.6)

## Um recurso novo do jogo ganha um selo aqui, e não um mostrador fixo. O selo aparece quando o valor muda e some sozinho.
## pecas: os desenhos e rótulos, lado a lado. le(m): o valor vigiado (0 ou "" quer dizer "não tem": nem parado aparece).
## pinta(m): atualiza as peças. fixo(m): verdadeiro enquanto o selo não pode se esconder. Chame depois de a história apresentar o recurso.
func selo(id: String, pecas: Array, le: Callable, pinta: Callable, fixo := Callable(), fica := 5.0) -> void:
	if _selos.has(id): return
	var c := PanelContainer.new(); c.mouse_filter = MOUSE_FILTER_IGNORE; c.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.PAPEL, 10, 0, 3, 7)); c.modulate.a = 0; c.visible = false
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 7); c.add_child(h)
	for x in pecas: h.add_child(x)
	selos.add_child(c)
	_selos[id] = { "caixa": c, "le": le, "pinta": pinta, "fixo": fixo, "fica": fica, "falta": 0.0, "antes": null }

## O que a Régua procura (nucleo/procurado.gd), para o olho mostrar.
func _cartaz(m: Mundo) -> void: olho.procura = Procurado.no_cartaz(m).replace(" ", ", "); olho.fechado = Procurado.disfarce(m)

## Traz o painel inteiro de volta por uns segundos (ao fechar o caderno, ao sair de uma loja).
func lembrar(s := 4.0) -> void:
	_falta_obj = maxf(_falta_obj, s)
	for k in _selos: _selos[k].falta = maxf(_selos[k].falta, s)

## eu: onde você aparece na tela. A caixa que ficar por cima de você some um pouco.
func mostrar(m: Mundo, livre: bool, eu := Vector2(-999, -999)) -> void:
	var d := get_process_delta_time()
	var o := m.objetivo()
	var novo: bool = m != _mundo # jogo aberto agora: nada "mudou", mas o que fazer aparece
	if novo: _mundo = m; _antes = { "obj": o, "mapa": m.e.mapa }; _falta_obj = FICA_OBJ
	if o != _antes.obj: _falta_obj = FICA_OBJ
	if m.e.mapa != _antes.mapa: _falta_obj = maxf(_falta_obj, 5.0)
	_antes = { "obj": o, "mapa": m.e.mapa }
	_parado = _parado + d if livre and eu.distance_to(_onde) < 2.0 else 0.0
	_onde = eu
	var tudo: bool = sempre or _parado > PARADO
	var no_tabuleiro: bool = m.patio != null and m.patio.numero(m.aqui()) > 0 # no Pátio, cada casa precisa aparecer
	modulate.a = move_toward(modulate.a, 1.0 if livre else 0.0, d * 5.5)
	nome.text = N.nome(m.e.valor)
	if m.e.valor != _valor: # mudou de valor: as etiquetas de facção trocam
		_valor = m.e.valor
		for x in faccao.get_children(): faccao.remove_child(x); x.queue_free()
		for x in Estilo.faccoes(m.e.valor).get_children(): x.get_parent().remove_child(x); faccao.add_child(x)
	objetivo.text = o if o != "" else objetivo.text
	selos.position = Vector2(22, cartao.position.y + cartao.size.y + 12)
	caixa_obj.size = caixa_obj.get_combined_minimum_size(); caixa_obj.position = Vector2(20, size.y - caixa_obj.size.y - 22)
	var ve := [[cartao, true], [caixa_obj, (tudo or _falta_obj > 0) and o != "" and not no_tabuleiro]] # o que está à vista agora
	_falta_obj = maxf(0.0, _falta_obj - d)
	for k in _selos:
		var q: Dictionary = _selos[k]; var v = q.le.call(m)
		if novo: q.antes = v; q.falta = 0.0
		if v != q.antes: q.falta = q.fica; q.antes = v
		q.pinta.call(m)
		var tem: bool = not (v is int and v == 0 or v is String and v == "")
		ve.append([q.caixa, tudo and tem or q.falta > 0 or q.fixo.is_valid() and q.fixo.call(m)])
		q.falta = maxf(0.0, q.falta - d)
	for q in ve:
		var c: Control = q[0]
		var em_cima: bool = c.get_global_rect().grow_individual(34, 6, 34, 40).has_point(eu)
		if q[1] and not c.visible: # chega com um pulinho, para o olho achar
			c.visible = true; c.modulate.a = 0.0
			if c != caixa_obj: c.pivot_offset = c.get_combined_minimum_size() / 2; c.scale = Vector2.ONE * 0.6; c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.02)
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

## O olho da Régua: abre conforme a vigilância. Quando há número no cartaz, ele vem numa etiqueta ao lado;
## se você não é nenhum deles, o olho fecha e a etiqueta perde a cor: ela procura outro.
class Olho extends Control:
	var nivel := 0: set = _n
	var procura := "": set = _p ## os números do cartaz, como "5 12"; vazio quando a Régua não procura ninguém
	var fechado := false: set = _f ## você não é nenhum deles
	func _init() -> void: custom_minimum_size = Vector2(108, 26); mouse_filter = MOUSE_FILTER_IGNORE
	func _n(v: int) -> void: if v != nivel: nivel = v; queue_redraw()
	func _p(v: String) -> void:
		if v == procura: return
		procura = v; custom_minimum_size.x = 108 if v == "" else 108 + 22 + _larg(); queue_redraw()
	func _f(v: bool) -> void: if v != fechado: fechado = v; queue_redraw()
	func _larg() -> float: return Estilo.titulo().get_string_size(procura, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	func _draw() -> void:
		var a := nivel / 100.0; var c := Vector2(16, 14); var ink := Estilo.TINTA
		var ab := 2.0 + a * 9.0
		var pts := PackedVector2Array()
		for i in 25: var k := i / 24.0 * TAU; pts.append(c + Vector2(cos(k) * 15, sin(k) * ab))
		if fechado: # pálpebra descida e três cílios: está de olho fechado para você
			var arco := PackedVector2Array()
			for i in 13: var k := i / 12.0 * PI; arco.append(c + Vector2(-cos(k) * 15, sin(k) * 6 - 2))
			draw_polyline(arco, ink, 3, true)
			for x in [-8.0, 0.0, 8.0]: draw_line(c + Vector2(x, 5 - absf(x) * 0.2), c + Vector2(x * 1.25, 10 - absf(x) * 0.2), ink, 2.5, true)
		else:
			draw_colored_polygon(pts, Color.WHITE); draw_polyline(pts, ink, 3, true)
			draw_circle(c, minf(6, ab), Estilo.CORAL if nivel >= 50 else ink, true, -1, true)
		draw_rect(Rect2(38, 9, 68, 11), Color.WHITE); draw_rect(Rect2(38, 9, 68 * a, 11), Estilo.CORAL if nivel >= 50 and not fechado else Estilo.SOL); draw_rect(Rect2(38, 9, 68, 11), ink, false, 3)
		if procura == "": return
		var r := Rect2(116, 2, _larg() + 14, 24)
		draw_style_box(Estilo.caixa(Color.WHITE if fechado else Estilo.CORAL, 6, 0, 3, 0), r)
		draw_string(Estilo.titulo(), r.position + Vector2(7, 18), procura, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ink if fechado else Color.WHITE)

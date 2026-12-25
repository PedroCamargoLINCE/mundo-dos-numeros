class_name MaoNo
extends Node2D
## O que se vê da mão esquerda no mapa (regras em nucleo/mao.gd): um selo ao lado do balão de quem está ao alcance,
## um olho em cima de quem está vendo, e a mão que vai até o bolso e volta. Nada disso aparece antes de a história soltar a mão.

var tipo := "" ## "" · "mao" · "devolve" · "olho"
var tecla := false ## nas primeiras vezes, mostra o X
var tinta := Color.BLACK
var _voa: Node2D

## Alguém virado para `dir` enxerga quem está a `d` dele? É o mesmo leque das regras, sem alcance: serve para os olhos seguirem você só de frente.
static func de_frente(c: Dictionary, d: Vector2) -> bool:
	var f := Vector2(Mundo.DIRS[c.get("dir", "b")])
	var frente := d.dot(f)
	return frente > 8 and absf(d.dot(Vector2(f.y, f.x))) <= frente + 24

func mostrar(palco, c) -> void:
	var m: Mundo = palco.m
	var o := Mao.olhar(m, c if c != null and c.tipo in ["npc", "loja"] and Vector2i(c.x, c.y) == m.aqui() + Mundo.DIRS[m.e.dir] else null)
	var novo: String = { "afanar": "mao", "deixar": "devolve", "devolver": "devolve", "olho": "olho" }.get(o.t, "")
	visible = novo != "" and _voa == null
	if not visible: tipo = ""; return
	var alvo: Dictionary = o.quem if o.t == "olho" else o.c
	var onde := Palco.pe(alvo.x, alvo.y) + (Vector2(0, -128) if o.t == "olho" and alvo != o.c else Vector2(48, -52))
	if novo != tipo: tipo = novo; scale = Vector2(0.3, 0.3); create_tween().tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	position = onde; tinta = Color(palco.p.tinta); tecla = tipo != "olho" and m.v("afanados") + m.v("devolvidos") < 3
	queue_redraw()

func _process(_d: float) -> void: if visible: queue_redraw()
func _draw() -> void:
	var o := Vector2(0, sin(Time.get_ticks_msec() / 220.0 + 1.3) * 3.0)
	draw_circle(o, 19, tinta, true, -1, true); draw_circle(o, 15.5, Color("#fff6da") if tipo != "olho" else Color.WHITE, true, -1, true)
	if tipo == "olho": olho(self, o, tinta)
	else: luva(self, o + Vector2(-1, 2), tinta, 0.56, tipo == "devolve")
	if tecla:
		var f: Font = Estilo.titulo(); var q := o + Vector2(15, 13)
		draw_circle(q, 10.5, tinta, true, -1, true); draw_string(f, q + Vector2(-5.5, 6), Controle.curto("voltar"), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)

## Uma luva branca, a esquerda (polegar para a direita de quem vê as costas dela). aberta = de palma para cima, com uma vírgula, devolvendo.
static func luva(n: CanvasItem, o: Vector2, tinta: Color, e := 1.0, aberta := false) -> void:
	var dedos := [[-10.5, -15.0], [-4.0, -21.0], [3.0, -21.5], [9.5, -17.0]]
	for k in [[tinta, 3.2], [Color.WHITE, 0.0]]:
		var g: float = k[1] * e
		n.draw_line(o + Vector2(-5, 12) * e, o + Vector2(5, 12) * e, k[0], 10 * e + g * 2, true) # punho
		n.draw_circle(o + Vector2(0, 2) * e, 11.0 * e + g, k[0], true, -1, true)
		for d in dedos:
			n.draw_line(o + Vector2(d[0] * 0.8, -3) * e, o + Vector2(d[0], d[1]) * e, k[0], 5.6 * e + g * 2, true)
			n.draw_circle(o + Vector2(d[0], d[1]) * e, 2.8 * e + g, k[0], true, -1, true)
		var p := o + (Vector2(18, -6) if not aberta else Vector2(19, 1)) * e
		n.draw_line(o + Vector2(8, 3) * e, p, k[0], 6.2 * e + g * 2, true); n.draw_circle(p, 3.1 * e + g, k[0], true, -1, true)
	if aberta: n.draw_circle(o + Vector2(0, 2) * e, 5.0 * e, Estilo.SOL, true, -1, true); n.draw_arc(o + Vector2(0, 2) * e, 5.0 * e, 0, TAU, 16, tinta, 2.2 * e, true)
	else: for i in 3: n.draw_line(o + Vector2(-5.5 + i * 5.5, 3) * e, o + Vector2(-5.5 + i * 5.5, 9) * e, tinta, 1.6 * e, true) # as três costuras da luva

## A mesma luva, fechada em volta do que pegou.
static func punho(n: CanvasItem, o: Vector2, tinta: Color, e := 1.0) -> void:
	for k in [[tinta, 3.2], [Color.WHITE, 0.0]]:
		var g: float = k[1] * e
		n.draw_line(o + Vector2(-5, 12) * e, o + Vector2(5, 12) * e, k[0], 10 * e + g * 2, true)
		n.draw_circle(o + Vector2(0, 1) * e, 11.5 * e + g, k[0], true, -1, true)
		for i in 4: n.draw_circle(o + Vector2(-9 + i * 6, -8) * e, 4.2 * e + g, k[0], true, -1, true)
		n.draw_circle(o + Vector2(11, 0) * e, 4.0 * e + g, k[0], true, -1, true)
	for i in 3: n.draw_line(o + Vector2(-6 + i * 6, -8) * e, o + Vector2(-6 + i * 6, -2) * e, tinta, 1.6 * e, true)

static func olho(n: CanvasItem, o: Vector2, tinta: Color, e := 1.0) -> void:
	var pts := PackedVector2Array()
	for i in 21: var k := i / 20.0 * TAU; pts.append(o + Vector2(cos(k) * 12, sin(k) * 7.5) * e)
	n.draw_colored_polygon(pts, Color.WHITE); n.draw_polyline(pts, tinta, 3 * e, true); n.draw_circle(o, 4.6 * e, Estilo.CORAL, true, -1, true); n.draw_circle(o, 2 * e, tinta, true, -1, true)

## A mão sai de você, vai até o bolso e, se pegou, volta fechada.
func voar(de: Node2D, para: Node2D, volta: bool) -> void:
	var l := Luva.new(); l.tinta = tinta; _voa = l; visible = false; get_parent().add_child(l); l.z_index = 52
	var a := de.position + Vector2(-16, -46); var b := para.position + Vector2(0, -34)
	l.position = a; l.rotation = (b - a).angle() + PI / 2
	Som.toque("passa", 1.5, 0.5)
	var t := l.create_tween()
	t.tween_property(l, "position", b, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.22)
	t.tween_callback(func(): l.fechada = volta; l.queue_redraw(); Som.toque("pega", 1.25, 0.7))
	if volta: t.tween_property(l, "position", a, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	else: t.tween_property(l, "modulate:a", 0.0, 0.25)
	await t.finished
	l.queue_free(); _voa = null

## Alguém viu: o olho cresce em cima de quem viu, e a mão desiste.
func flagrar(quem: Node2D) -> void:
	var l := Luva.new(); l.tinta = tinta; l.so_olho = true; _voa = l; visible = false; get_parent().add_child(l); l.z_index = 52
	l.position = quem.position + Vector2(0, -128); l.scale = Vector2(0.4, 0.4)
	Som.toque("nao", 1.0, 0.7)
	var t := l.create_tween()
	t.tween_property(l, "scale", Vector2(1.9, 1.9), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_interval(0.4); t.tween_property(l, "modulate:a", 0.0, 0.18)
	await t.finished
	l.queue_free(); _voa = null

class Luva extends Node2D:
	var tinta := Color.BLACK; var fechada := false; var so_olho := false
	func _draw() -> void:
		if so_olho: MaoNo.olho(self, Vector2.ZERO, tinta, 1.5)
		elif fechada: MaoNo.punho(self, Vector2.ZERO, tinta, 1.25)
		else: MaoNo.luva(self, Vector2.ZERO, tinta, 1.25)

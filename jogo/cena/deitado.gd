class_name Deitado
extends Node2D
## O jogo começa com você na cama. O primeiro toque em qualquer direção é levantar.

var palco: Palco
var _cama := Vector2.ZERO
var _chao := Vector2.ZERO
var _t := 0.0
var _sai := false

## cama: o símbolo da coisa no mapa. Devolve null se ela não existe.
static func criar(p: Palco, cama: String) -> Deitado:
	var c = null
	for x in p.m.coisas: if x.id == cama: c = x
	if c == null: return null
	var n := Deitado.new(); n.palco = p; n._cama = Palco.pe(c.x, c.y); n._chao = p.eu.position; n.position = n._cama + Vector2(0, 2)
	p.pilha.add_child(n)
	n.z_index = 1; p.eu.z_index = 1; p.eu.position = n._cama + Vector2(0, -10); p.eu.scale = Vector2.ONE * 0.66; p.eu.humor = "dorme"; p.eu.sombra = false; p.eu.olhar = Vector2.ZERO
	return n

func passo(d: float) -> void:
	_t += d
	if _sai: return
	palco.eu.estica.y = 1.0 + 0.035 * sin(_t * 1.9); queue_redraw()
	if palco.m.ocupado or palco.travado: return
	if Input.get_vector("esquerda", "direita", "cima", "baixo", 0.3) != Vector2.ZERO: levantar()

func levantar() -> void:
	if _sai or palco.m.ocupado: return
	_sai = true; var eu := palco.eu; eu.humor = ""; eu.estica = Vector2(1.25, 0.7); Som.toque("passa", 1.2, 0.7); queue_redraw()
	var t := create_tween(); t.tween_property(eu, "estica", Vector2(0.85, 1.2), 0.12)
	t.tween_method(func(k: float): eu.position = (_cama + Vector2(0, -10)).lerp(_chao, k) + Vector2(0, -70 * sin(PI * k)); eu.scale = Vector2.ONE * lerpf(0.66, 1.0, k), 0.0, 1.0, 0.42)
	t.tween_callback(func(): eu.sombra = true; eu.z_index = 0; eu.position = _chao; palco.poeira.solta(_chao, Vector2.DOWN, 6); Som.toque("cai", 1.5, 0.35))
	t.tween_property(eu, "estica", Vector2(1.25, 0.75), 0.06); t.tween_property(eu, "estica", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished
	palco.deitado = null; queue_free()

## A coberta por cima de você, e o sono subindo.
func _draw() -> void:
	var tinta := Color(palco.p.tinta); var k := 1.0 + 0.05 * sin(_t * 1.9)
	if _sai: return
	draw_style_box(Estilo.caixa(Color(palco.p.cor1), 7, 0, 4, 0, tinta), Rect2(-29, -34 * k, 58, 32 * k + 2)); draw_line(Vector2(-25, -26 * k), Vector2(25, -26 * k), Color.WHITE, 3)
	var f: Font = Estilo.titulo()
	for i in 3:
		var q := fmod(_t * 0.4 + i / 3.0, 1.0); var o := Vector2(20 + 26 * q + 5 * sin(q * 9), -52 - 54 * q)
		draw_string_outline(f, o, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(14 + 14 * q), 7, Color(tinta, sin(PI * q))); draw_string(f, o, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(14 + 14 * q), Color(1, 1, 1, sin(PI * q)))

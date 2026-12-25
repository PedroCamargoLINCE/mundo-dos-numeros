class_name Elo
extends Node2D
## Enquanto a conta escolhida é um conluio, uma linha liga os dois e o resultado espera no meio, no alto.

var luta: Luta
var _abre := 0.0
var _de := Vector2.ZERO
var _ate := Vector2.ZERO
var _valor := ""

func _process(d: float) -> void:
	var c: Dictionary = luta.conta; var liga: bool = luta.modo != "" and c.has("parceiro") and luta.her.has(c.parceiro)
	if liga and _abre <= 0: Som.toque("elo", 1.0, 0.6)
	if liga:
		var a: Lugar = luta.her[c.heroi]; var b: Lugar = luta.her[c.parceiro]
		_de = a.position + Vector2(0, -a.alto_() * 0.55); _ate = b.position + Vector2(0, -b.alto_() * 0.55)
		var t := N.texto(luta.b.operando(c).get("valor", N.de(0)))
		if t != _valor: _valor = t; _abre = minf(_abre, 0.35)
	_abre = move_toward(_abre, 1.0 if liga else 0.0, d * 5.5)
	visible = _abre > 0; if visible: queue_redraw()

func _draw() -> void:
	var meio := (_de + _ate) / 2 + Vector2(0, -128); var tt := Time.get_ticks_msec() / 1000.0; var q := PackedVector2Array()
	for i in 25: var k := i / 24.0; q.append(_de.lerp(meio, k).lerp(meio.lerp(_ate, k), k))
	draw_polyline(q, Color(Estilo.TINTA, _abre), 9, true)
	for i in 24: if int(i + tt * 9) % 3: draw_line(q[i], q[i + 1], Color(Estilo.SOL, _abre), 4, true)
	var o := q[12]; var r := 30 * _abre * (2 - _abre) + 1.5 * sin(tt * 6)
	draw_circle(o, r + 5, Estilo.TINTA, true, -1, true); draw_circle(o, r, Estilo.SOL, true, -1, true)
	var f: Font = Estilo.titulo(); var tam := 30 if _valor.length() < 3 else 22; var w := f.get_string_size(_valor, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	if _abre > 0.6: draw_string(f, o + Vector2(-w / 2, tam * 0.36), _valor, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Estilo.TINTA)

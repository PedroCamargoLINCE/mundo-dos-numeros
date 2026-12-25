class_name Poeira
extends Node2D
## Pó de giz: levanta quando você arranca, corre, vira de repente ou para.

var cor := Color.WHITE
var _g: Array[Dictionary] = []

func solta(onde: Vector2, contra: Vector2, n := 3) -> void:
	for i in n: _g.append({ "p": onde + Vector2(randf_range(-9, 9), randf_range(-3, 3)), "v": -contra * randf_range(18, 60) + Vector2(randf_range(-22, 22), randf_range(-30, -8)), "r": randf_range(4, 9), "t": 0.0 })
func _process(d: float) -> void:
	if _g.is_empty(): return
	for q in _g: q.t += d; q.p += q.v * d; q.v *= exp(-3.5 * d)
	_g = _g.filter(func(q): return q.t < 0.45); queue_redraw()
func _draw() -> void: for q in _g: draw_circle(q.p, q.r * (0.6 + q.t), Color(cor, 0.55 * (1 - q.t / 0.45)), true, -1, true)

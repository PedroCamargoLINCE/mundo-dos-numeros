class_name PlacaCrivo
extends Control
## A peneira pendurada no alto da tela: diz que primo foi chamado. Serve na luta e no Pátio.

var ks: Array = []
var titulo := "" ## outra coisa que acontece no fim de toda rodada (os juros do Abaixo de Zero). Sem crivo, a placa mostra isto.
var legenda := "no fim da rodada, risca os múltiplos"
var desce := 0.0
var passa := 0.0 ## 1 = vermelha, na hora em que o crivo passa

func _process(d: float) -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	desce = move_toward(desce, 1.0 if ks.size() or titulo != "" else 0.0, d * 5); passa = maxf(0, passa - d * 1.4); queue_redraw()
func _draw() -> void:
	if desce <= 0 or (ks.is_empty() and titulo == ""): return
	var o := Vector2(0, -132 + 132 * ease(desce, 0.4) + sin(Time.get_ticks_msec() / 500.0) * 2); var ink := Estilo.TINTA
	for x in [34, 236]: draw_line(o + Vector2(x, -20), o + Vector2(x, 22), ink, 7); draw_line(o + Vector2(x, -20), o + Vector2(x, 22), Color("#f2b632"), 2.6)
	draw_rect(Rect2(o + Vector2(0, 20), Vector2(270, 92)), ink); draw_rect(Rect2(o + Vector2(6, 26), Vector2(258, 80)), Color("#fff3c4").lerp(Color("#e8213a"), passa))
	var t: String = titulo if ks.is_empty() else "TODOS" if ks.size() > 3 else "CRIVO DO " + " e ".join(ks.map(func(k): return str(k)))
	var f: Font = Estilo.titulo(); var tam := 34
	while f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > 250: tam -= 2
	draw_string(f, o + Vector2(6, 70), t, HORIZONTAL_ALIGNMENT_CENTER, 258, tam, ink)
	draw_string(Estilo.texto(700), o + Vector2(6, 96), legenda, HORIZONTAL_ALIGNMENT_CENTER, 258, 15, ink)

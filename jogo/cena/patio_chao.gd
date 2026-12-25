class_name PatioChao
extends Node2D
## Desenha as cem casas do Pátio: pedra numerada, acesa, buraco. As que somem voltam devagar.

const T := 64.0
var m: Mundo
var p: Dictionary
var _pos := {} ## número → quanto da pedra está no lugar (1 = no chão, 0 = buraco)

func _process(d: float) -> void:
	if m == null or m.patio == null: return
	for n in range(1, 101):
		var caiu: bool = m.patio.caiu(m.patio.casa(n)) or m.v("patioCaiu") and n > 1 and not N.primo(n) and (n != 91 or m.v("caiu91"))
		_pos[n] = move_toward(_pos.get(n, 1.0), 0.0 if caiu else 1.0, d * (7.0 if caiu else 3.2))
	queue_redraw()

func _draw() -> void:
	if m == null or m.patio == null: return
	var q: Patio = m.patio; var ink := Color(p.tinta); var pedra := Color(p.caminho); var f: Font = Estilo.titulo()
	var tudo := Rect2(Vector2(q.canto) * T, Vector2(T, T) * Patio.LADO)
	draw_rect(tudo.grow(10), ink); draw_rect(tudo, ink)
	for n in range(1, 101):
		var c := q.casa(n); var o := Vector2(c) * T; var k: float = _pos.get(n, 1.0)
		if k <= 0.02: # o fundo do buraco
			draw_rect(Rect2(o + Vector2(3, 3), Vector2(T - 6, 14)), Color(ink).lightened(0.09)); continue
		var r := Rect2(o + Vector2(T, T) * (1 - k) * 0.5, Vector2(T, T) * k).grow(-1.5)
		var cor := pedra.darkened(0.13 if (c.x + c.y) % 2 else 0.0)
		var acende: bool = q.vai_cair(c) and (not q.mudo or q.t > Patio.AVISO - 0.3)
		if acende: cor = cor.lerp(Color(p.cor1), 0.55 + 0.35 * sin(q.t * 24))
		draw_rect(r, cor); draw_rect(Rect2(r.position, Vector2(r.size.x, 5 * k)), cor.lightened(0.22)); draw_rect(Rect2(r.position + Vector2(0, r.size.y - 7 * k), Vector2(r.size.x, 7 * k)), cor.darkened(0.25))
		var s := str(n); var tam := int(26 * k)
		if n == 1 and k > 0.9: draw_line(o + Vector2(14, 46), o + Vector2(50, 18), Color(p.cor1, 0.8), 5, true) # o risco mais velho de todos
		if tam > 8: draw_string(f, o + Vector2(0, T / 2 + 10), s, HORIZONTAL_ALIGNMENT_CENTER, T, tam, Color(1, 1, 1, 0.9) if acende else Color(ink, 0.72))

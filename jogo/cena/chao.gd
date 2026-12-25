class_name Chao
extends Node2D
## Pinta tudo que fica rente ao chão do mapa atual: papel, trilhas, ponte, paredes, balcões.

const T := 64.0
var m: Mundo
var p: Dictionary

func preparar(mundo: Mundo, paleta: Dictionary) -> void:
	m = mundo; p = paleta
	for f in get_children(): f.queue_free()
	var g: Array = m.mapa().grade
	var agua := []
	for y in g.size():
		for x in g[y].length():
			if m.chao(Vector2i(x, y)) == "~": agua.append(Rect2(x * T, y * T, T, T))
	if agua.size():
		var a := Agua.new(); a.casas = agua; add_child(a)
		var mat := ShaderMaterial.new(); mat.shader = preload("res://cena/agua.gdshader")
		mat.set_shader_parameter("agua", Color(p.agua)); mat.set_shader_parameter("onda", Color(p.agua).lightened(0.45)); mat.set_shader_parameter("tinta", Color(p.tinta))
		a.material = mat
	queue_redraw()

class Agua extends Node2D:
	var casas := []
	func _init() -> void: show_behind_parent = true
	func _draw() -> void: for r in casas: draw_rect(r, Color.WHITE)

func ch(x: int, y: int) -> String: return m.chao(Vector2i(x, y))
func acaso(x: int, y: int, n: int) -> int: return absi(hash(Vector2i(x * 7 + 3, y * 13 + 5))) % n

func _draw() -> void:
	if m == null: return
	var g: Array = m.mapa().grade
	var w: int = g[0].length(); var h: int = g.size()
	var ink := Color(p.tinta)
	var dentro: bool = m.mapa().dentro
	var chao := Color(p.chao); var grade := Color(p.grade)
	for y in h: for x in w:
		if ENFEITES.has(ch(x, y)) and (ch(x - 1, y) == ";" or ch(x + 1, y) == ";"): _calcada(x, y, Vector2(x, y) * T, ink)
		elif not ch(x, y) in ["~", " ", "!"]: draw_rect(Rect2(x * T, y * T, T, T), chao)
	# quadriculado de caderno
	for y in h: for x in w:
		if ch(x, y) in ["~", " ", "!", ";"] or ENFEITES.has(ch(x, y)) and (ch(x - 1, y) == ";" or ch(x + 1, y) == ";"): continue
		var o := Vector2(x, y) * T
		if dentro:
			draw_line(o + Vector2(0, 0), o + Vector2(T, 0), grade, 3); draw_line(o + Vector2(0, 32), o + Vector2(T, 32), grade, 3)
			draw_line(o + Vector2(0 if y % 2 else 32, 0), o + Vector2(0 if y % 2 else 32, 32), grade, 3)
			draw_line(o + Vector2(32 if y % 2 else 0, 32), o + Vector2(32 if y % 2 else 0, 64), grade, 3)
		else:
			for k in [0.0, 32.0]:
				draw_line(o + Vector2(k, 0), o + Vector2(k, T), grade, 1.6); draw_line(o + Vector2(0, k), o + Vector2(T, k), grade, 1.6)
	if m.mapa().tapete != "": _tapete(Array(m.mapa().tapete.split(" ")), ink)
	# trilhas: uma passada de contorno, outra de cor
	for camada in [[34.0, Color(ink, 0.9)], [30.0, Color(p.caminho)]]:
		for y in h: for x in w: if ch(x, y) == ":": _mancha(x, y, camada[0], camada[1], ":")
	for y in h: for x in w: if ch(x, y) == ":" and acaso(x, y, 3) == 0:
		var q := Vector2(x * T + 14 + acaso(y, x, 30), y * T + 16 + acaso(x + 9, y, 30))
		draw_circle(q, 2.6, Color(ink, 0.3)); draw_circle(q + Vector2(9, 5), 2, Color(ink, 0.3))
	for y in h: for x in w:
		var o := Vector2(x, y) * T
		match ch(x, y):
			"~": _margem(x, y, o, ink)
			",":
				for i in 3:
					var a := o + Vector2(16 + i * 11 + acaso(x + i, y, 6), 44 + acaso(x, y + i, 9) - 6)
					draw_line(a, a + Vector2(-3 + i * 3, -13), Color(p.mato).darkened(0.12), 4, true)
			"*": _flor(o + Vector2(20 + acaso(x, y, 12), 24), [p.cor1, p.cor2, p.cor3][acaso(x, y, 3)], ink); _flor(o + Vector2(44, 46), [p.cor2, p.cor3, p.cor1][acaso(x, y, 3)], ink)
			"\"":
				draw_rect(Rect2(o + Vector2(0, 8), Vector2(T, 48)), Color(p.caminho))
				for i in 2:
					var a := o + Vector2(18 + i * 30, 46)
					draw_line(a, a + Vector2(0, -20), ink, 4, true); draw_circle(a + Vector2(0, -24), 9, ink, true, -1, true); draw_circle(a + Vector2(0, -24), 5.6, Color(p.cor2 if (x + y) % 2 else p.cor1), true, -1, true)
					draw_line(a + Vector2(0, -6), a + Vector2(9, -13), ink, 3.4, true)
			";": _calcada(x, y, o, ink)
			"=": _tabuas(x, y, o, ink)
			"!": _parede(x, y, o, ink)
			"&": _balcao(x, y, o, ink)
			"$": _vidro(x, y, o, ink)
			"#": _pedra(x, y, o, ink)
			"-": _gelo(x, y, o, ink)

## Enfeites sólidos ("/", ")", "(", ">") pisam no chão de quem está do lado.
const ENFEITES := { "/": "poste", ")": "banco", "(": "vaso", ">": "caixote" }
func _calcada(x: int, y: int, o: Vector2, ink: Color) -> void:
	var c := Color(p.caminho).lightened(0.35)
	draw_rect(Rect2(o, Vector2(T, T)), c)
	for i in 2: for j in 2:
		var q := o + Vector2(16 + i * 32, 16 + j * 32)
		if (x * 2 + i + y * 2 + j) % 2: draw_circle(q, 9, Color(p.caminho).darkened(0.03), true, -1, true)
		else: draw_line(q - Vector2(6, 0), q + Vector2(6, 0), Color(p.caminho).darkened(0.08), 3.4, true)
	for d in [[Vector2i(0, -1), Vector2.ZERO, Vector2(T, 0)], [Vector2i(0, 1), Vector2(0, T), Vector2(T, T)], [Vector2i(-1, 0), Vector2.ZERO, Vector2(0, T)], [Vector2i(1, 0), Vector2(T, 0), Vector2(T, T)]]:
		if not ch(x + d[0].x, y + d[0].y) in [";", ":", "/", ")", "(", ">"]: draw_line(o + d[1], o + d[2], ink, 4.5)

func _tapete(q: Array, ink: Color) -> void:
	var r := Rect2(float(q[0]) * T, float(q[1]) * T, float(q[2]) * T, float(q[3]) * T)
	var c := Color(Paletas.cor(q[4] if q.size() > 4 else "cor1", p))
	for x in range(int(r.position.x) + 6, int(r.end.x), 13): for y in [r.position.y - 7, r.end.y + 7]: draw_line(Vector2(x, clampf(y, r.position.y, r.end.y)), Vector2(x, y), ink, 3.4)
	draw_rect(r, c); draw_rect(r, ink, false, 4.5); draw_rect(r.grow(-11), Color("#fff6da"), false, 4)
	var n := int(r.size.x / 48); var meio := r.get_center()
	for i in n:
		var o := Vector2(meio.x + (i - (n - 1) / 2.0) * 44, meio.y)
		if i % 2: draw_line(o - Vector2(9, 0), o + Vector2(9, 0), Color("#fff6da"), 5.5)
		else: draw_line(o - Vector2(9, 0), o + Vector2(9, 0), Color("#fff6da"), 5.5); draw_line(o - Vector2(0, 9), o + Vector2(0, 9), Color("#fff6da"), 5.5)

func _igual(x: int, y: int, s: String) -> bool:
	return ch(x, y) == s or (s == ":" and ch(x, y) == "=")
func _mancha(x: int, y: int, r: float, c: Color, s: String) -> void:
	var o := Vector2(x, y) * T + Vector2(32, 32)
	draw_circle(o, r, c, true, -1, true)
	for d in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]:
		if not _igual(x + d.x, y + d.y, s): continue
		draw_rect(Rect2(o + Vector2(0 if d.x > 0 else (-32 if d.x < 0 else -r), 0 if d.y > 0 else (-32 if d.y < 0 else -r)), Vector2(32 if d.x else r * 2, 32 if d.y else r * 2)), c)
	for d in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
		if _igual(x + d.x, y, s) and _igual(x, y + d.y, s) and _igual(x + d.x, y + d.y, s):
			draw_rect(Rect2(o + Vector2(0 if d.x > 0 else -32, 0 if d.y > 0 else -32), Vector2(32, 32)), c)

func _margem(x: int, y: int, o: Vector2, ink: Color) -> void:
	var seco := func(a, b): return not ch(a, b) in ["~", " ", "="]
	if seco.call(x, y - 1):
		draw_rect(Rect2(o, Vector2(T, 13)), Color(p.caminho).darkened(0.18)); draw_line(o, o + Vector2(T, 0), ink, 5); draw_line(o + Vector2(0, 13), o + Vector2(T, 13), ink, 4)
	if seco.call(x, y + 1): draw_line(o + Vector2(0, T), o + Vector2(T, T), ink, 5)
	if seco.call(x - 1, y): draw_line(o, o + Vector2(0, T), ink, 5)
	if seco.call(x + 1, y): draw_line(o + Vector2(T, 0), o + Vector2(T, T), ink, 5)

func _flor(o: Vector2, c: String, ink: Color) -> void:
	for k in [[ink, 7.5], [Color(c), 3.8]]:
		for i in 3:
			var d := Vector2.from_angle(i * PI / 3 + PI / 6) * 7.5
			draw_line(o - d, o + d, k[0], k[1], true)

func _tabuas(x: int, y: int, o: Vector2, ink: Color) -> void:
	draw_rect(Rect2(o, Vector2(T, T)), Color("#e9b872"))
	for i in 3:
		draw_line(o + Vector2(0, i * 21.3), o + Vector2(T, i * 21.3), ink, 3.4)
		if acaso(x, y + i, 2): draw_line(o + Vector2(14 + acaso(x + i, y, 26), i * 21.3 + 11), o + Vector2(26 + acaso(x + i, y, 26), i * 21.3 + 11), Color(ink, 0.35), 2.6)
	if ch(x - 1, y) == "~": draw_line(o, o + Vector2(0, T), ink, 6)
	if ch(x + 1, y) == "~": draw_line(o + Vector2(T, 0), o + Vector2(T, T), ink, 6)

func _parede(x: int, y: int, o: Vector2, ink: Color) -> void:
	var baixo := ch(x, y + 1)
	if baixo in ["!", " "] or y + 1 >= m.mapa().grade.size():
		draw_rect(Rect2(o, Vector2(T, T)), Color(p.fora)); return
	var c := Color(p.parede)
	draw_rect(Rect2(o + Vector2(0, -30), Vector2(T, T + 30)), c)
	for i in 2:
		var a := o + Vector2(16 + i * 32, -4)
		draw_line(a + Vector2(-5, 0), a + Vector2(5, 0), c.darkened(0.16), 3.4); draw_line(a + Vector2(0, -5), a + Vector2(0, 5), c.darkened(0.16), 3.4)
		draw_line(a + Vector2(11, 26), a + Vector2(21, 26), c.darkened(0.16), 3.4)
	if baixo == "_" and x % 4 == 2 and m.mapa().regiao != "porao" and not _perto_de_portao(x, y): _na_parede(o + Vector2(32, 10), acaso(x, y, 3), c, ink)
	draw_rect(Rect2(o + Vector2(0, 48), Vector2(T, 16)), c.darkened(0.3)); draw_line(o + Vector2(0, 48), o + Vector2(T, 48), ink, 3.4)
	draw_line(o + Vector2(0, T), o + Vector2(T, T), ink, 5); draw_line(o + Vector2(0, -30), o + Vector2(T, -30), ink, 6)

func _perto_de_portao(x: int, y: int) -> bool:
	for k in range(-2, 3):
		var s := (m.mapa().grade[y] as String).substr(maxi(x + k, 0), 1)
		if m.mapa().coisas.get(s, {}).get("tipo", "") == "portao": return true
	return false

func _na_parede(o: Vector2, qual: int, c: Color, ink: Color) -> void:
	if qual == 0: # quadro com uma conta que ninguém comenta
		var r := Rect2(o - Vector2(22, 26), Vector2(44, 46)); draw_rect(r, Color("#fffdf2")); draw_rect(r, Color(p.cor2), false, 8); draw_rect(r.grow(4), ink, false, 3.4); draw_rect(r.grow(-4), ink, false, 2.6)
		draw_line(o + Vector2(-9, -8), o + Vector2(9, -8), Color(p.cor1), 4); draw_line(o + Vector2(-9, 4), o + Vector2(9, 4), Color(p.cor1), 4)
	else: # janela
		var r := Rect2(o - Vector2(25, 28), Vector2(50, 50)); draw_rect(r, Color(p.cor3).lightened(0.55)); draw_line(r.position + Vector2(8, 26), r.position + Vector2(26, 6), Color.WHITE, 5)
		draw_rect(r, ink, false, 5); draw_line(o - Vector2(0, 28), o + Vector2(0, 22), ink, 4); draw_line(o - Vector2(25, 4), o + Vector2(25, -4), ink, 4)
		draw_rect(Rect2(o + Vector2(-31, 22), Vector2(62, 8)), c.lightened(0.5)); draw_rect(Rect2(o + Vector2(-31, 22), Vector2(62, 8)), ink, false, 3.4)

## O espelho do Palácio, visto de cima: uma lâmina que divide a sala.
func _vidro(x: int, y: int, o: Vector2, ink: Color) -> void:
	draw_rect(Rect2(o + Vector2(17, 0), Vector2(30, T)), ink); draw_rect(Rect2(o + Vector2(22, 0), Vector2(20, T)), Color("#c08a3a")); draw_rect(Rect2(o + Vector2(26, 0), Vector2(12, T)), Color("#e6f8ff"))
	draw_line(o + Vector2(28, 50), o + Vector2(36, 24), Color("#9ed9ef"), 4)
	if ch(x, y + 1) != "$": draw_rect(Rect2(o + Vector2(17, T - 5), Vector2(30, 5)), ink)

func _balcao(x: int, y: int, o: Vector2, ink: Color) -> void:
	draw_rect(Rect2(o + Vector2(0, 26), Vector2(T, 36)), Color(p.cor1)); draw_rect(Rect2(o + Vector2(0, 2), Vector2(T, 26)), Color.WHITE)
	for k in [2, 28, 62]: draw_line(o + Vector2(0, k), o + Vector2(T, k), ink, 4.5)
	draw_line(o + Vector2(32, 30), o + Vector2(32, 60), Color(ink, 0.5), 3)
	if ch(x - 1, y) != "&": draw_line(o + Vector2(0, 0), o + Vector2(0, 64), ink, 5)
	if ch(x + 1, y) != "&": draw_line(o + Vector2(T, 0), o + Vector2(T, 64), ink, 5)

func _pedra(x: int, y: int, o: Vector2, ink: Color) -> void:
	var c := Color("#aab8d8")
	draw_rect(Rect2(o + Vector2(0, -18), Vector2(T, T + 18)), c); draw_rect(Rect2(o + Vector2(0, 20), Vector2(T, 44)), c.darkened(0.14))
	draw_line(o + Vector2(0, 20), o + Vector2(T, 20), ink, 4); draw_line(o + Vector2(0, 42), o + Vector2(T, 42), Color(ink, 0.6), 3); draw_line(o + Vector2(32, 20), o + Vector2(32, 42), Color(ink, 0.6), 3); draw_line(o + Vector2(14, 42), o + Vector2(14, 64), Color(ink, 0.6), 3)
	if ch(x, y - 1) != "#": draw_line(o + Vector2(0, -18), o + Vector2(T, -18), ink, 5)
	if ch(x, y + 1) != "#": draw_line(o + Vector2(0, T), o + Vector2(T, T), ink, 5)
	if ch(x - 1, y) != "#": draw_line(o + Vector2(0, -18), o + Vector2(0, T), ink, 5)
	if ch(x + 1, y) != "#": draw_line(o + Vector2(T, -18), o + Vector2(T, T), ink, 5)

## Gelo: uma placa clara, com riscos de patim e a beirada marcada onde acaba.
func _gelo(x: int, y: int, o: Vector2, ink: Color) -> void:
	var cor := Color("#e9f8ff").lerp(Color(p.agua), 0.16)
	draw_rect(Rect2(o, Vector2(T, T)), cor)
	var v := acaso(x, y, 5)
	for k in 2:
		var a := o + Vector2(10 + ((v * 17 + k * 29) % 34), 14 + ((v * 11 + k * 23) % 30))
		draw_line(a, a + Vector2(13, -9), Color(1, 1, 1, 0.95), 4, true)
	if v == 0: draw_line(o + Vector2(8, 50), o + Vector2(30, 44), Color(ink, 0.16), 2.4, true)
	for q in [[0, -1, Vector2(0, 0), Vector2(T, 0)], [0, 1, Vector2(0, T), Vector2(T, T)], [-1, 0, Vector2(0, 0), Vector2(0, T)], [1, 0, Vector2(T, 0), Vector2(T, T)]]:
		if ch(x + q[0], y + q[1]) != "-": draw_line(o + q[2], o + q[3], Color(ink, 0.55), 3.4, true)

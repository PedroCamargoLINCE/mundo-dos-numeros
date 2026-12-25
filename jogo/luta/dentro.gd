class_name Dentro
extends Node2D
## O que a história pôs dentro da caixa, por cima dos golpes: o pedaço igual a você, a voz da Una e você se separando dela.
## Antes de você ouvir a Una (fim do ato 1) os gritos já estão lá, abafados: rabiscos que ninguém consegue ler.

var c: Caixa
var mente := false ## a história pode pôr a Una contra você
var _olha := 0.0
var _cala := 1.0 ## quanto falta para ela poder gritar de novo
var _grito := ""
var _t := 9.0
var _guardou := 9.0
var _eu: Pessoa
var _una: Pessoa
var _triz := 0.0
var _corre := 0.0
var _tique := 0.0

func _ready() -> void:
	z_index = 2
	if c.una < 2: return
	var v := N.operar(c.quem.valor, "−", 1, true)
	_eu = Pessoa.criar(c.quem.merged({ "valor": v.valor if v.ok and not N.zero(v.valor) else c.quem.valor }, true), c.p, 44); _una = Pessoa.criar(Gente.HEROIS.una, c.p, 44)
	for x in [_eu, _una]: x.sombra = false; x.visible = false; add_child(x)

func avesso() -> bool: return c.g.fontes.any(func(f): return f.avesso)
func guardou() -> void: _guardou = 0.0

## Ela olha cinco vezes por segundo e só grita quando a pancada já vem.
func ouvir(d: float, mexe: Vector2) -> void:
	_cala -= d; _olha -= d
	if c.una == 0 or _olha > 0: return
	_olha = 0.1
	if _cala > 0 or c.g.calma(): return
	var a := Pressente.aviso(c.g, mexe)
	if a == "": return
	_grito = Pressente.CONTRARIO[a] if mente else a; _t = 0.0; _cala = 1.5
	Som.toque("voz", 1.75 if c.una == 2 else 1.3, 0.45 if c.una == 2 else 0.12)

func _process(d: float) -> void:
	_corre += Clima.rajada(c.g.clima, c.g.tempo) * d * 7
	if c.g.clima == "tique" and floorf(c.g.tempo / Clima.TIQUE) != _tique: _tique = floorf(c.g.tempo / Clima.TIQUE); Som.toque("foco", 0.7 if int(_tique) % 2 else 0.85, 0.5)
	_t += d; _guardou += d; _onda = minf(1, _onda + d * 4)
	_triz = move_toward(_triz, 1.0 if c.g.por_um_triz() else 0.0, d * 6)
	if _eu != null:
		var dois: bool = c.g.abertura >= 6; var o := c.g.corpos()
		for k in 2:
			var x: Pessoa = [_eu, _una][k]
			x.visible = dois; x.position = o[mini(k, o.size() - 1)] + Vector2(0, 20); x.olhar = c.g.olhar; x.andando = c.g.olhar != Vector2.ZERO; x.modulate.a = c._pessoa.modulate.a
	queue_redraw()

var _onda := 1.0; var _ate := 0.0
func bateu(raio: float) -> void: _onda = 0.0; _ate = raio

func _draw() -> void:
	var g := c.g; var ink := Color(Estilo.TINTA)
	if g.corpo == "cinco": # o compasso anda em volta dele e fecha no cinco
		var q := Corpo.compasso(g.tempo)
		for i in 5: draw_circle(g.eu + Vector2.from_angle(-PI / 2 + i * TAU / 5) * 25, 4.0 if i < int(q) + 1 else 2.0, Color(c.p.cor2) if i < int(q) + 1 else Color(ink, 0.3), true, -1, true)
	if _onda < 1: draw_arc(g.eu, _ate * (0.3 + 0.7 * _onda), 0, TAU, 40, Color(c.p.cor2, 1 - _onda), 9 * (1 - _onda) + 1, true)
	_clima(ink)
	if g.porta != null and g.tempo > g.porta.em: _porta(g.porta, ink)
	if g.abertura >= 6:
		var o := g.corpos(); draw_dashed_line(o[0], o[1], Color(Estilo.SOL, 0.9), 4, 9)
	if g.parente != null and g.tempo > g.parente.em:
		var q: Dictionary = g.parente; var k := 0.5 + 0.5 * sin(g.tempo * 7)
		draw_circle(q.p, 27 + 3 * k, Color(Estilo.SOL, 0.3), true, -1, true); draw_arc(q.p, 27 + 3 * k, 0, TAU, 32, Estilo.SOL, 3, true)
		c_escrito(q.texto, q.p, 36, Estilo.SOL)
	if g.duo != null and g.duo.fase != "": # o sinal da conta que vem aí
		var k := clampf(1 - g.duo.t / 0.18, 0, 1) if g.duo.fase == "voa" else 0.0
		c_escrito(g.duo.sinal, g.duo.p, int(84 + 14 * sin(g.tempo * 9) * (1 - k) + 26 * k), Color(c.p.cor2))
	if _guardou < 0.7:
		var k := _guardou / 0.7
		draw_arc(g.eu, 20 + 150 * k, 0, TAU, 48, Color(Estilo.SOL, 1 - k), 10 * (1 - k) + 1, true)
		c_escrito("=", g.eu + Vector2(0, -44 - 26 * k), 40, Color(Estilo.SOL, 1 - k * k))
	if _triz > 0:
		draw_rect(Rect2(Vector2.ZERO, Golpes.TAM), Color(ink, 0.45 * _triz))
		c_escrito("Não cabe a gente. Cabe eu e cabe você.", Vector2(Golpes.TAM.x / 2, 36), 23, Color(Color.WHITE, _triz))
		c_escrito("ME SOLTA", Vector2(Golpes.TAM.x / 2 - 26, Golpes.TAM.y - 40) + Vector2(randf_range(-2, 2), randf_range(-2, 2)), 40, Color(Estilo.SOL, _triz))
		_tecla(Vector2(Golpes.TAM.x / 2 + 118, Golpes.TAM.y - 41), Controle.curto("voltar"))
	if _t < 0.75: _gritar(ink)

## O lugar: riscos de vento, a luz que falha, o ponteiro que anda aos trancos.
func _clima(ink: Color) -> void:
	var tam := Golpes.TAM
	match c.g.clima:
		"vento":
			var v := Clima.rajada("vento", c.g.tempo); var k := absf(v) / 125.0
			if k > 0.02:
				for i in 11:
					var x := fposmod(i * 197.0 + _corre, tam.x + 120) - 60; var y := fposmod(i * 71.0, tam.y - 16) + 8; var w := 34.0 + i % 4 * 16
					draw_line(Vector2(clampf(x, 0, tam.x), y), Vector2(clampf(x + w, 0, tam.x), y), Color("#7f93c9", 0.55 * k), 3, true)
		"lampada":
			var e := Clima.escuro("lampada", c.g.tempo)
			if e <= 0: return
			for i in 32:
				var a := Vector2.from_angle(TAU * i / 32); var b := Vector2.from_angle(TAU * (i + 1) / 32)
				var q := PackedVector2Array([c.g.eu + a * 54, c.g.eu + b * 54, c.g.eu + b * 900, c.g.eu + a * 900])
				for r in Geometry2D.intersect_polygons(q, PackedVector2Array([Vector2.ZERO, Vector2(tam.x, 0), tam, Vector2(0, tam.y)])): draw_colored_polygon(r, Color(ink.darkened(0.45), 0.96 * e))
		"holofote":
			var x := Clima.facho(c.g.tempo); var w := Clima.FACHO; var luz := Clima.na_luz("holofote", c.g.eu, c.g.tempo)
			draw_rect(Rect2(0, 0, maxf(0, x - w), tam.y), Color(ink, 0.3)); draw_rect(Rect2(x + w, 0, maxf(0, tam.x - x - w), tam.y), Color(ink, 0.3))
			for k in [-1, 1]: var b := clampf(x + k * w, 0, tam.x); draw_line(Vector2(b, 0), Vector2(b, tam.y), Color(Estilo.CORAL if luz else Estilo.SOL, 0.9), 4)
		"fio":
			for f in Clima.FIOS:
				var l := PackedVector2Array(); var n: Vector2 = (f[1] - f[0]).normalized().orthogonal(); var q := int(f[0].distance_to(f[1]) / 6)
				for i in q + 1: var o: Vector2 = f[0].lerp(f[1], i / float(q)) + n * 6 * sin(i * 1.1); if Rect2(Vector2.ZERO, tam).has_point(o): l.append(o)
				if l.size() > 1: draw_polyline(l, Color("#e9a9bd", 0.75 if Geometry2D.get_closest_point_to_segment(c.g.eu, f[0], f[1]).distance_to(c.g.eu) < 13 else 0.45), 5, true)
		"tique":
			var n := floorf(c.g.tempo / Clima.TIQUE); var a := -PI / 2 + n * TAU / 13; var o := tam / 2
			draw_arc(o, 104, 0, TAU, 64, Color(ink, 0.13), 5, true); draw_line(o, o + Vector2.from_angle(a) * 92, Color(ink, 0.17), 9, true)
			for i in 13: var u := Vector2.from_angle(-PI / 2 + i * TAU / 13); draw_line(o + u * 92, o + u * 102, Color(ink, 0.15), 4, true)

func c_escrito(t: String, o: Vector2, tam: int, cor: Color) -> void:
	var f: Font = Estilo.titulo(); var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x; var q := o + Vector2(-w / 2, tam * 0.36)
	draw_string_outline(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 10, Color(Estilo.TINTA, cor.a)); draw_string(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)

## O grito fica do lado para onde ela quer que você vá: dá para obedecer sem ler.
func _gritar(ink: Color) -> void:
	var lado: Vector2 = { "ESQUERDA": Vector2(-88, 0), "DIREITA": Vector2(88, 0), "SOBE": Vector2(0, -58), "DESCE": Vector2(0, 46) }.get(_grito, Vector2(0, -58))
	var o := (c.g.eu + lado).clamp(Vector2(70, 18), Golpes.TAM - Vector2(70, 18)); var some := 1 - smoothstep(0.45, 0.75, _t)
	if c.una == 2:
		var tam := int(22 * (1 + 0.35 * (1 - smoothstep(0, 0.12, _t)))); c_escrito(_grito + "!", o, tam, Color(Color("#ff9ec4"), some)); return
	rabisco(self, o, _grito.length(), 1.0, hash(_grito) + int(_t * 14), Color(ink, 0.42 * some))
## Uma palavra que ainda não dá para ler.
static func rabisco(em: CanvasItem, o: Vector2, letras: int, k: float, semente: int, cor: Color) -> void:
	var r := RandomNumberGenerator.new(); r.seed = semente
	for i in letras:
		var x := o + Vector2((i - letras / 2.0) * 7, 0) * k; var l := PackedVector2Array()
		for q in 3: l.append(x + Vector2(q * 3, r.randf_range(-5, 5)) * k)
		if k > 2: em.draw_polyline(l, Color(Estilo.TINTA, cor.a), 1.8 * k + 7, true)
		em.draw_polyline(l, cor, 1.8 * k, true)

func _porta(q: Dictionary, ink: Color) -> void:
	var e: float = q.x - Golpes.ABRE; var d: float = q.x + Golpes.ABRE; var f := Golpes.FURO
	for t in [[0.0, e - f], [e + f, d - f], [d + f, Golpes.TAM.x]]:
		var r := Rect2(t[0], q.y - 10, maxf(0, t[1] - t[0]), 20); draw_rect(r.grow(3.5), ink); draw_rect(r, Color(c.p.cor2))
		for x in range(int(t[0]) + 9, int(t[1]) - 4, 18): draw_line(Vector2(x, q.y - 8), Vector2(x, q.y + 8), Color(ink, 0.55), 3)

func _tecla(o: Vector2, t: String) -> void:
	var y := 3.0 * sin(Time.get_ticks_msec() / 90.0)
	draw_style_box(Estilo.caixa(Color.WHITE, 9, 4, 4, 0), Rect2(o + Vector2(-19, -19 + y), Vector2(38, 38))); var f: Font = Estilo.titulo(); var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	draw_string(f, o + Vector2(-w / 2, 9 + y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Estilo.TINTA)

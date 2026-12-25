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
	_t += d; _guardou += d
	_triz = move_toward(_triz, 1.0 if c.g.por_um_triz() else 0.0, d * 6)
	if _eu != null:
		var dois: bool = c.g.abertura >= 6; var o := c.g.corpos()
		for k in 2:
			var x: Pessoa = [_eu, _una][k]
			x.visible = dois; x.position = o[mini(k, o.size() - 1)] + Vector2(0, 20); x.olhar = c.g.olhar; x.andando = c.g.olhar != Vector2.ZERO; x.modulate.a = c._pessoa.modulate.a
	queue_redraw()

func _draw() -> void:
	var g := c.g; var ink := Color(Estilo.TINTA)
	if g.porta != null and g.tempo > g.porta.em: _porta(g.porta, ink)
	if g.abertura >= 6:
		var o := g.corpos(); draw_dashed_line(o[0], o[1], Color(Estilo.SOL, 0.9), 4, 9)
	if g.parente != null and g.tempo > g.parente.em:
		var q: Dictionary = g.parente; var k := 0.5 + 0.5 * sin(g.tempo * 7)
		draw_circle(q.p, 27 + 3 * k, Color(Estilo.SOL, 0.3), true, -1, true); draw_arc(q.p, 27 + 3 * k, 0, TAU, 32, Estilo.SOL, 3, true)
		c_escrito(q.texto, q.p, 36, Estilo.SOL)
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

func c_escrito(t: String, o: Vector2, tam: int, cor: Color) -> void:
	var f: Font = Estilo.titulo(); var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x; var q := o + Vector2(-w / 2, tam * 0.36)
	draw_string_outline(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 10, Color(Estilo.TINTA, cor.a)); draw_string(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)

## O grito fica do lado para onde ela quer que você vá: dá para obedecer sem ler.
func _gritar(ink: Color) -> void:
	var lado: Vector2 = { "ESQUERDA": Vector2(-88, 0), "DIREITA": Vector2(88, 0), "SOBE": Vector2(0, -58), "DESCE": Vector2(0, 46) }.get(_grito, Vector2(0, -58))
	var o := (c.g.eu + lado).clamp(Vector2(70, 18), Golpes.TAM - Vector2(70, 18)); var some := 1 - smoothstep(0.45, 0.75, _t)
	if c.una == 2:
		var tam := int(22 * (1 + 0.35 * (1 - smoothstep(0, 0.12, _t)))); c_escrito(_grito + "!", o, tam, Color(Color("#ff9ec4"), some)); return
	var r := RandomNumberGenerator.new(); r.seed = hash(_grito) + int(_t * 14)
	for i in _grito.length():
		var x := o + Vector2((i - _grito.length() / 2.0) * 7, 0)
		draw_polyline(PackedVector2Array([x + Vector2(0, r.randf_range(-5, 5)), x + Vector2(3, r.randf_range(-5, 5)), x + Vector2(6, r.randf_range(-5, 5))]), Color(ink, 0.42 * some), 1.8, true)

func _porta(q: Dictionary, ink: Color) -> void:
	var e: float = q.x - Golpes.ABRE; var d: float = q.x + Golpes.ABRE; var f := Golpes.FURO
	for t in [[0.0, e - f], [e + f, d - f], [d + f, Golpes.TAM.x]]:
		var r := Rect2(t[0], q.y - 10, maxf(0, t[1] - t[0]), 20); draw_rect(r.grow(3.5), ink); draw_rect(r, Color(c.p.cor2))
		for x in range(int(t[0]) + 9, int(t[1]) - 4, 18): draw_line(Vector2(x, q.y - 8), Vector2(x, q.y + 8), Color(ink, 0.55), 3)

func _tecla(o: Vector2, t: String) -> void:
	var y := 3.0 * sin(Time.get_ticks_msec() / 90.0)
	draw_style_box(Estilo.caixa(Color.WHITE, 9, 4, 4, 0), Rect2(o + Vector2(-19, -19 + y), Vector2(38, 38))); var f: Font = Estilo.titulo(); var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	draw_string(f, o + Vector2(-w / 2, 9 + y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Estilo.TINTA)

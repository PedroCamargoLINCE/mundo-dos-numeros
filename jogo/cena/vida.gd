class_name Vida
extends Node2D
## Vida de cenário: o que se mexe sozinho no mapa. Árvore no vento, fumaça de chaminé, passarinho que foge de você e o ar de cada região.
## Nada aqui é jogo: não bloqueia, não informa e não pede atenção (docs/INTERFACE.md). Liga em Palco.montar, com vida.preparar(palco).

## O ar de cada região: [o que flutua, cor (nome da paleta ou "arvores"), quantos na tela]
const AR := {
	"vila": ["polen", "claro", 14], "pomar": ["folha", "arvores", 16], "estrada": ["po", "caminho", 12], "desparelha": ["confete", "arvores", 9], "parelha": ["petala", "cor1", 12],
	"noite": ["vagalume", "cor2", 16], "baixa": ["po", "caminho", 14], "crivo": ["folha", "arvores", 8], "patio": ["po", "cor3", 10],
	"abaixo": ["cinza", "claro", 46], "nevasca": ["neve", "claro", 70], "vermelho": ["papel", "#fffdf2", 9], "avesso": ["sobe", "cor3", 16],
}
const COM_PASSARO := ["vila", "pomar", "estrada", "desparelha", "parelha", "baixa", "crivo", "avesso"]
const AREA := Vector2(1500, 900) ## o pedaço de mundo em volta da câmera onde o ar existe

var palco: Palco
var p: Dictionary
var t := 0.0
var _arvores: Array = []
var _ar: Array = [] ## [posição no mundo, fase, tamanho, cor]
var _tipo := ""
var _chamines: Array = [] ## [de onde sai, fase]
var _fumaca: Array = [] ## [posição, idade, vida, deriva]
var _passaros: Array = []
var _livres: Array = []

func preparar(pa: Palco) -> void:
	palco = pa; p = pa.p; t = 0.0
	_arvores = pa.pilha.get_children().filter(func(n): return n.has_meta("arvore"))
	var mapa: Dictionary = pa.m.mapa(); var noite: bool = pa.de_noite()
	_ar = []; _tipo = ""; _chamines = []; _fumaca = []; _passaros = []; _livres = []
	var ar: Array = AR.get("noite" if noite and mapa.regiao != "noite" else mapa.regiao, [])
	if mapa.dentro: ar = ["po", "claro", 9]
	if ar.size():
		_tipo = ar[0]
		for i in ar[2]:
			var c := Color(p.arvores[i % p.arvores.size()]) if ar[1] == "arvores" else Color(Paletas.cor(ar[1], p))
			if _tipo == "confete": c = Color([p.cor1, p.cor2, p.cor3][i % 3])
			_ar.append([Vector2(randf() * AREA.x, randf() * AREA.y), randf() * TAU, randf_range(0.7, 1.3), c])
	if mapa.dentro: queue_redraw(); return
	for c in pa.m.coisas:
		if c.tipo == "casa" and not c.has("velha") and not c.has("torta"): _chamines.append([Vector2(c.x, c.y + c.h) * Palco.T + Vector2(c.w * 64.0 * 0.72 + 13, -c.h * 64.0 - 44), randf() * 3.0])
	if mapa.regiao in COM_PASSARO and not noite and pa.m.patio == null:
		var g: Array = mapa.grade
		for y in g.size(): for x in g[y].length():
			if pa.m.chao(Vector2i(x, y)) in [".", ",", ":", ";"] and pa.m.coisa_em(Vector2i(x, y)) == null: _livres.append(Vector2i(x, y))
		for i in clampi(_livres.size() / 90, 0, 6):
			var b := { "o": Vector2.ZERO, "v": Vector2.ZERO, "modo": "chao", "relogio": randf_range(0.5, 3.0), "pulo": 0.0, "lado": 1.0, "fase": randf() * TAU }
			_pousar(b, true); _passaros.append(b)
	queue_redraw()

func _pousar(b: Dictionary, ja: bool) -> void:
	var eu := palco.eu.position if palco.eu != null else Vector2(-9999, -9999)
	for k in 12:
		var c: Vector2i = _livres.pick_random(); var o := Palco.pe(c.x, c.y) + Vector2(randf_range(-18, 18), randf_range(-14, 6))
		if o.distance_to(eu) < 260: continue
		if ja: b.o = o; b.modo = "chao"
		else: b.alvo = o; b.o = o + Vector2(randf_range(-320, 320), -560); b.modo = "desce"
		return
	b.relogio = 4.0

func _process(d: float) -> void:
	if palco == null or palco.m == null or not palco.visible: return
	t += d
	# vento: uma onda lenta que atravessa o mapa, e as árvores cedem uma depois da outra
	for a in _arvores:
		if is_instance_valid(a): a.skew = 0.028 * sin(t * 1.3 + a.position.x * 0.006) + 0.05 * pow(maxf(0.0, sin(t * 0.41 - a.position.x * 0.0022)), 6.0)
	var vento := 1.0 + 2.2 * pow(maxf(0.0, sin(t * 0.41)), 6.0)
	for q in _ar:
		var v: Vector2 = { "polen": Vector2(9, -4), "folha": Vector2(34, 30), "po": Vector2(12, -3), "confete": Vector2(8, 26), "petala": Vector2(-22, 24), "vagalume": Vector2(0, 0), "cinza": Vector2(-10, 30), "neve": Vector2(-260, 70), "papel": Vector2(60, 8), "sobe": Vector2(4, -26) }.get(_tipo, Vector2.ZERO)
		q[0] += (v * q[2] * (vento if _tipo in ["folha", "po", "papel", "petala"] else 1.0) + Vector2(sin(t * 0.9 + q[1]) * 14, cos(t * 0.7 + q[1] * 1.7) * (10 if _tipo == "vagalume" else 4))) * d
	for c in _chamines:
		c[1] -= d
		if c[1] <= 0: c[1] = randf_range(1.1, 1.8); _fumaca.append([c[0], 0.0, randf_range(3.0, 4.2), randf_range(-6, 6)])
	for f in _fumaca: f[1] += d; f[0] += Vector2((10 + f[3]) * vento, -17) * d
	_fumaca = _fumaca.filter(func(f): return f[1] < f[2])
	var eu := palco.eu.position if palco.eu != null else Vector2(-9999, -9999)
	for b in _passaros:
		b.relogio -= d
		match b.modo:
			"chao":
				b.pulo = maxf(0.0, b.pulo - d * 4.0)
				if b.o.distance_to(eu) < 118: b.modo = "foge"; b.lado = signf(b.o.x - eu.x) if b.o.x != eu.x else 1.0; b.v = Vector2(b.lado * randf_range(150, 240), -randf_range(250, 330)); b.relogio = randf_range(7, 13)
				elif b.relogio <= 0: b.relogio = randf_range(0.6, 2.6); b.pulo = 1.0; b.lado = [-1.0, 1.0].pick_random(); b.o.x += b.lado * randf_range(3, 9)
			"foge":
				b.o += b.v * d; b.v.y -= 60 * d
				if b.relogio <= 0: _pousar(b, false)
			"desce":
				b.o = b.o.move_toward(b.alvo, 330 * d); b.lado = signf(b.alvo.x - b.o.x) if absf(b.alvo.x - b.o.x) > 2 else b.lado
				if b.alvo.distance_to(eu) < 150: b.modo = "foge"; b.v = Vector2(b.lado * 200, -280); b.relogio = randf_range(6, 10)
				elif b.o.distance_to(b.alvo) < 2: b.modo = "chao"; b.pulo = 1.0; b.relogio = randf_range(1.0, 3.0)
	queue_redraw()

func _draw() -> void:
	if palco == null or palco.m == null: return
	var ink := Color(p.tinta); var cam := palco.camera.get_screen_center_position()
	for f in _fumaca:
		var k: float = f[1] / f[2]; var a := (1.0 - k) * minf(1.0, f[1] * 4.0); var r := 5.0 + 9.0 * k
		draw_circle(f[0], r + 2.6, Color(ink, a * 0.8), true, -1, true); draw_circle(f[0], r, Color(1, 1, 1, a), true, -1, true)
	for b in _passaros: _passaro(b, ink)
	for i in _ar.size():
		var q: Array = _ar[i]; var o: Vector2 = cam + Vector2(fposmod(q[0].x - cam.x + AREA.x / 2, AREA.x), fposmod(q[0].y - cam.y + AREA.y / 2, AREA.y)) - AREA / 2
		var c: Color = q[3]; var e: float = q[2]
		match _tipo:
			"folha", "petala": draw_set_transform(o, q[1] + t * 1.6 * e, Vector2(1, 0.5 + 0.4 * sin(t * 2.2 + q[1]))); draw_circle(Vector2.ZERO, 5.5 * e, Color(ink, 0.8), true, -1, true); draw_circle(Vector2.ZERO, 3.6 * e, c, true, -1, true); draw_set_transform(Vector2.ZERO)
			"confete": draw_set_transform(o, q[1] + t * 2.0 * e, Vector2(1, 0.3 + 0.7 * absf(sin(t * 2.6 + q[1])))); draw_rect(Rect2(-4, -2.5, 8, 5), c); draw_set_transform(Vector2.ZERO)
			"papel": draw_set_transform(o, q[1] + sin(t * 1.4 + q[1]) * 0.9, Vector2(1, 0.4 + 0.6 * absf(sin(t * 1.9 + q[1])))); draw_rect(Rect2(-9, -6, 18, 12), Color(ink, 0.85)); draw_rect(Rect2(-7, -4, 14, 8), c); draw_line(Vector2(-4, -1), Vector2(4, -1), Color(p.cor1), 1.6); draw_set_transform(Vector2.ZERO)
			"vagalume": var a := 0.5 + 0.5 * sin(t * 1.7 + q[1] * 3.0); draw_circle(o, 9 * e, Color(c, 0.16 * a), true, -1, true); draw_circle(o, 2.6 * e, Color(c.lightened(0.4), a), true, -1, true)
			"cinza":
				if i % 4 == 0: draw_set_transform(o, q[1] + t * 0.8 * e); draw_rect(Rect2(-4, -2.5, 8, 5), Color(c, 0.8)); draw_line(Vector2(-2, 0), Vector2(2, 0), Color("#3a2a1c", 0.7), 1.0); draw_set_transform(Vector2.ZERO)
				else: draw_circle(o, 1.7 * e, Color(c, 0.75) if i % 3 else Color(ink, 0.45), true, -1, true)
			"neve": draw_line(o, o + Vector2(-26, 7) * e, Color(ink, 0.1) if i % 3 else Color(c, 0.9), 2.0 + e, true)
			_: draw_circle(o, 2.1 * e, Color(c, 0.3 + 0.25 * sin(t * 1.1 + q[1] * 5.0)), true, -1, true)

## Passarinho de papel: branco, de contorno, do tamanho de um botão. No chão ele cisca; perto de você ele some.
func _passaro(b: Dictionary, ink: Color) -> void:
	var o: Vector2 = b.o - Vector2(0, sin(b.pulo * PI) * 6.0); var l: float = b.lado
	if b.modo == "chao":
		draw_set_transform(b.o, 0, Vector2(1, 0.3)); draw_circle(Vector2.ZERO, 7, Color(ink, 0.16)); draw_set_transform(Vector2.ZERO)
		var bica := sin(t * 5.0 + b.fase) > 0.86
		draw_line(o + Vector2(-2, -2), o + Vector2(-2, 2), ink, 1.8); draw_line(o + Vector2(2, -2), o + Vector2(2, 2), ink, 1.8)
		draw_circle(o + Vector2(0, -7), 8.2, ink, true, -1, true); draw_circle(o + Vector2(0, -7), 5.6, Color.WHITE, true, -1, true)
		draw_colored_polygon(PackedVector2Array([o + Vector2(l * 6, -9 + (5 if bica else 0)), o + Vector2(l * 13, -6 + (8 if bica else 0)), o + Vector2(l * 6, -4 + (5 if bica else 0))]), Color(p.cor2))
		draw_line(o + Vector2(-l * 6, -6), o + Vector2(-l * 12, -10), ink, 3, true); draw_circle(o + Vector2(l * 2.4, -8.6), 1.3, ink)
	else:
		var bate := sin(t * 22.0 + b.fase) * 9.0
		for s in [-1.0, 1.0]: draw_polyline(PackedVector2Array([o + Vector2(0, -6), o + Vector2(s * 9, -8 - bate), o + Vector2(s * 16, -5 - bate * 0.4)]), ink, 3.4, true)
		draw_circle(o + Vector2(0, -6), 6.6, ink, true, -1, true); draw_circle(o + Vector2(0, -6), 4.2, Color.WHITE, true, -1, true)

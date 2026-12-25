class_name Quadro
extends Control
## Ilustração viva de tela cheia: camadas pintadas (arte/quadros/*.png, feitas por ferramentas/quadros.py),
## gente de verdade por cima (pisca e respira), clima e uma câmera que anda devagar.
## Fica atrás da caixa de fala. Comando de cena: `quadro nome` abre, `quadro fim` fecha. Dados em arte/quadros.gd.

const BASE := Vector2(1280, 720) ## cada camada foi pintada para este tamanho, com 10% de sobra em volta
const SOBRA := 1.1
var d: Dictionary
var m: Mundo
var _cam := Vector3(0, 0, 1) ## desvio x, desvio y, aproximação
var _de := Vector3(0, 0, 1); var _ate := Vector3(0, 0, 1); var _dura := 1.0; var _t := 0.0
var _camadas: Array = [] ## [nó, quanto acompanha a câmera]
var _mundo := Node2D.new()

static func abrir(nome: String, mundo: Mundo) -> Quadro:
	var q := Quadro.new(); q.d = Quadros.TODOS.get(nome, {}); q.m = mundo; q.name = "Quadro_" + nome
	return q

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; clip_contents = true
	var p: Dictionary = Paletas.TODAS.get(d.get("paleta", "vila"), Paletas.TODAS.vila)
	var fundo := ColorRect.new(); fundo.color = Color(Paletas.cor(d.get("fundo", "tinta"), p)); fundo.set_anchors_and_offsets_preset(PRESET_FULL_RECT); fundo.mouse_filter = MOUSE_FILTER_IGNORE; add_child(fundo)
	add_child(_mundo)
	var gente: Array = d.get("gente", [])
	var camadas: Array = d.get("camadas", [])
	for i in maxi(camadas.size(), 1):
		var no := Node2D.new(); _mundo.add_child(no); var acompanha := 1.0
		if i < camadas.size():
			acompanha = camadas[i][1]
			var arq := Quadros.arquivo(camadas[i][0])
			if ResourceLoader.exists(arq):
				var s := Sprite2D.new(); s.texture = Quadros.pegar(arq); s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS # pintada em 3840: sem isto, serrilha quando a câmera anda
				s.scale = BASE * SOBRA / s.texture.get_size(); no.add_child(s)
		_camadas.append([no, acompanha])
		for g in gente: if int(g.get("camada", camadas.size() - 1)) == i: no.add_child(_pessoa(g, p))
	for l in d.get("luzes", []):
		var z := Luz.new(); z.position = Vector2(l[0], l[1]) - BASE / 2; z.raio = l[2]; z.cor = Color(Paletas.cor(l[3], p)); z.fogo = l.size() > 5 and l[5] == "fogo"
		_camadas[clampi(int(l[4]), 0, _camadas.size() - 1)][0].add_child(z)
	Quadros.soltar()
	if d.has("clima"):
		var c := Ar.new(); c.tipo = d.clima; c.cor = Color(Paletas.cor(d.get("climaCor", "claro"), p)); _camadas[-1][0].add_child(c)
	var cam: Array = d.get("camera", [0, 0, 1.0, 0, 0, 1.06, 16])
	_de = Vector3(cam[0], cam[1], cam[2]); _ate = Vector3(cam[3], cam[4], cam[5]); _dura = cam[6]; _cam = _de
	resized.connect(_ajustar); _ajustar()
	modulate.a = 0; create_tween().tween_property(self, "modulate:a", 1.0, 0.4)

func _pessoa(g: Dictionary, p: Dictionary) -> Pessoa:
	var q = g.q
	if q is String: q = m.quem(q) if m != null else ({ "valor": "2" }.merged(Gente.HEROIS.voce) if q == "eu" else Gente.PESSOAS.get(q, Gente.HEROIS.get(q.to_lower(), { "valor": "1" })))
	var n := Pessoa.criar(q, p, g.get("alt", 220.0)); n.position = Vector2(g.x, g.y) - BASE / 2
	n.olhar = Vector2(g.olhar[0], g.olhar[1]) if g.has("olhar") else Vector2.ZERO; n.humor = g.get("humor", ""); n.sombra = g.get("sombra", true)
	if g.get("vira", 1) < 0: n.scale.x = -1
	n.rotation = deg_to_rad(g.get("gira", 0.0)); n.modulate = Color(g.get("tom", "#ffffff")); n.danca = g.get("danca", false)
	return n

func _process(dt: float) -> void:
	_t += dt
	var k := smoothstep(0.0, 1.0, clampf(_t / _dura, 0, 1))
	_cam = _de.lerp(_ate, k) + Vector3(sin(_t * 0.31) * 2.0, cos(_t * 0.23) * 1.4, 0) # depois de chegar, a câmera continua respirando
	_ajustar()

func _ajustar() -> void:
	var e := maxf(size.x / BASE.x, size.y / BASE.y) * _cam.z
	_mundo.position = size / 2; _mundo.scale = Vector2(e, e)
	for c in _camadas: c[0].position = -Vector2(_cam.x, _cam.y) * c[1]

func fechar() -> void:
	var t := create_tween(); t.tween_property(self, "modulate:a", 0.0, 0.25); await t.finished
	queue_free()

## Uma luz que respira por cima da pintura: lampião, abajur, sol. Com "fogo", treme como chama.
class Luz extends Node2D:
	var raio := 60.0; var cor := Color.WHITE; var fogo := false; var _f := randf() * TAU
	func _process(_dt: float) -> void: queue_redraw()
	func _draw() -> void:
		var t := Time.get_ticks_msec() / 1000.0
		var k := 0.5 + 0.5 * (sin(t * 9.0 + _f) * 0.6 + sin(t * 23.0 + _f * 2.0) * 0.4 if fogo else sin(t * 1.7 + _f))
		draw_circle(Vector2.ZERO, raio * (1.0 + 0.07 * k), Color(cor, 0.08 + 0.08 * k), true, -1, true)
		draw_circle(Vector2.ZERO, raio * 0.58 * (1.0 + 0.1 * k), Color(cor, 0.1 + 0.1 * k), true, -1, true)

## Coisas pequenas que caem ou flutuam na frente de tudo.
class Ar extends Node2D:
	var tipo := "po"; var cor := Color.WHITE
	var g := []
	const AREA := Vector2(1500, 860)
	func _ready() -> void:
		var n: int = { "po": 46, "cinza": 90, "chuva": 120, "folhas": 26, "brasa": 40, "neve": 110 }.get(tipo, 40)
		for i in n: g.append([Vector2(randf() * AREA.x, randf() * AREA.y), randf(), randf_range(0.6, 1.4)])
	func _process(dt: float) -> void:
		for q in g:
			var v: Vector2 = { "po": Vector2(7, -5), "cinza": Vector2(-14, 34), "chuva": Vector2(-180, 900), "folhas": Vector2(70, 46), "brasa": Vector2(10, -60), "neve": Vector2(-30, 70) }.get(tipo, Vector2(0, 20))
			q[0] += (v * q[2] + Vector2(sin(q[1] * 40 + Time.get_ticks_msec() / 900.0) * 16, 0) * (0.0 if tipo == "chuva" else 1.0)) * dt
			q[0] = Vector2(fposmod(q[0].x, AREA.x), fposmod(q[0].y, AREA.y))
		queue_redraw()
	func _draw() -> void:
		var o := -AREA / 2
		for i in g.size():
			var q: Array = g[i]; var a: Vector2 = o + q[0]; var tam: float = q[2]
			match tipo:
				"chuva": draw_line(a, a + Vector2(-5, 24) * tam, Color(cor, 0.5), 2.2, true)
				"cinza":
					if i % 4 == 0: draw_set_transform(a, q[1] * TAU + Time.get_ticks_msec() / 1400.0 * tam); draw_rect(Rect2(-5, -3, 10, 6), Color(cor, 0.85)); draw_line(Vector2(-3, 0), Vector2(2, 0), Color("#3a2a1c", 0.7), 1.2); draw_set_transform(Vector2.ZERO)
					else: draw_circle(a, 1.8 * tam, Color(cor, 0.7) if i % 3 else Color("#10142a", 0.5), true, -1, true)
				"folhas": draw_set_transform(a, q[1] * TAU + Time.get_ticks_msec() / 700.0 * tam, Vector2(1, 0.55)); draw_circle(Vector2.ZERO, 6 * tam, cor, true, -1, true); draw_set_transform(Vector2.ZERO)
				"brasa": draw_circle(a, 2.4 * tam, Color(cor, 0.5 + 0.5 * sin(q[1] * 30 + Time.get_ticks_msec() / 200.0)), true, -1, true)
				"neve": draw_circle(a, 2.6 * tam, Color(cor, 0.9), true, -1, true)
				_: draw_circle(a, 2.2 * tam, Color(cor, 0.25 + 0.2 * sin(q[1] * 20 + Time.get_ticks_msec() / 1300.0)), true, -1, true)

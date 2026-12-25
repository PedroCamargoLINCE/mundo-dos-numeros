class_name Pessoa
extends Node2D
## Uma pessoa-número: o algarismo é o corpo. A origem do nó fica entre os pés.

var valor = N.de(1): set = _por_valor
var cor := "#ff5a47"
var tinta := "#17246b"
var veste: PackedStringArray = []
var resto := false
var altura := 74.0
var passo := 0.0 ## fase do andar; muda enquanto anda
var andando := false
var olhar := Vector2.ZERO
var humor := ""
var t := randf() * 10.0
var estica := Vector2.ONE ## para pulos e pancadas
var sombra := true
var vira := 1.0
var danca := false ## balança no um, dois, três
var brilho := 0.0 ## clarão branco (0 a 1)
var _f: Dictionary

static func criar(q: Dictionary, p: Dictionary, alt := 74.0) -> Pessoa:
	var n := Pessoa.new()
	n.tinta = p.tinta
	n.vestir(q, p, alt)
	return n

func vestir(q: Dictionary, p: Dictionary, alt := 74.0) -> void:
	resto = q.get("visual", "") == "resto"
	cor = "#ffffff" if resto else Paletas.cor(q.get("cor", "cor1"), p)
	veste = str(q.get("veste", "")).split(" ", false)
	altura = alt * (0.74 if q.has("crianca") else 1.0) * (0.86 if resto else 1.0)
	humor = q.get("humor", "")
	valor = q.get("valor", "?")

func _por_valor(v) -> void:
	valor = v if v is String and Arte.GLIFOS.has(v) else N.de(v)
	_f = Arte.figura(valor)
	queue_redraw()

func _process(d: float) -> void:
	t += d
	if andando: passo += d * 5.2
	elif passo != 0.0: passo = 0.0
	queue_redraw()

func escala() -> float:
	return minf(altura / 132.0, altura * 1.5 / _f.larg)

func _draw() -> void:
	var e := escala()
	var s := sin(passo * PI)
	if sombra:
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.28))
		draw_circle(Vector2.ZERO, _f.larg * e * 0.5 + 6, Color(tinta, 0.17))
	var resp := sin(t * 2.4 + _f.larg) * 0.012
	var esc := Vector2(e * (1 - resp) * estica.x, e * (1 + resp) * estica.y)
	var giro := 0.0; var pulo := 0.0
	if danca:
		var c := Time.get_ticks_msec() / 1000.0 * 132.0 / 60.0; var tempo := fmod(c, 3.0)
		giro = 0.16 * sin(TAU * c / 6.0); pulo = altura * (0.16 if tempo < 1.0 else 0.06) * absf(sin(PI * tempo))
	var base := Transform2D(giro, Vector2(giro * 40, -pulo)) * Transform2D(s * 0.05, Vector2(0, -absf(s) * altura * 0.05)) * Transform2D(0, esc, 0, Vector2.ZERO) * Transform2D(0, Vector2(-_f.larg / 2, -121 if not resto else -106))
	draw_set_transform_matrix(base)
	var papel := Color.WHITE; var ink := Color(tinta)
	var olhos: Array = _f.olhos
	var rosto: Vector2 = (olhos[0] + olhos[1]) / 2
	var meio: float = _f.larg / 2
	for v in veste:
		var a := Arte.veste_atras(v, tinta)
		if a != "": _peca("atras " + v, a, Vector2(meio, 0))
	if not resto:
		var dir: float = 7.0 * (signf(olhar.x) if absf(olhar.x) > 0.3 else 0.0)
		for c in [[papel, 17.0], [ink, 9.0]]:
			for i in 2:
				var k: float = s * (-9.0 if i == 0 else 9.0)
				var q: float = _f.pes[i]
				var pe := Vector2(q + k * 0.8, 117 - maxf(0, k) * 0.8)
				draw_polyline([Vector2(q, 90), pe, pe + Vector2(dir if dir else (-4.0 if i == 0 else 4.0), 0)], c[0], c[1], true)
				draw_circle(pe, c[1] / 2, c[0], true, -1, true); draw_circle(pe + Vector2(dir if dir else (-4.0 if i == 0 else 4.0), 0), c[1] / 2, c[0], true, -1, true)
		if "descalco" in veste: # pé no chão: a ponta do sapato vira pele, com dedão
			for i in 2:
				var k: float = s * (-9.0 if i == 0 else 9.0); var q: float = _f.pes[i]; var lado: float = dir if dir else (-4.0 if i == 0 else 4.0)
				var pe := Vector2(q + k * 0.8 + lado, 117 - maxf(0, k) * 0.8)
				draw_circle(pe, 2.9, Color("#ffd9c4"), true, -1, true); draw_circle(pe + Vector2(signf(lado) * 4.6, -3.2), 2.4, ink, true, -1, true); draw_circle(pe + Vector2(signf(lado) * 4.6, -3.2), 1.2, Color("#ffd9c4"), true, -1, true)
	var tex := Arte.corpo(valor, cor, tinta, resto)
	draw_texture_rect(tex, Rect2(-Arte.MARGEM, Vector2(_f.larg, 100) + Arte.MARGEM * 2), false)
	var costas := de_costas()
	if not costas: _olhos(olhos, ink)
	for v in veste:
		if v == "lenco": _lenco(rosto, ink)
		elif costas and v in DO_ROSTO: continue
		elif v in ["oculos", "coque", "nariz"]:
			if not costas:
				for o in olhos: draw_arc(o, 12, 0, TAU, 24, ink, 3.4, true)
				draw_line(olhos[0] + Vector2(12, 0), olhos[1] - Vector2(12, 0), ink, 3.4)
		elif v == "oculosEscuros": _escuros(olhos)
		elif v == "espelhados": _escuros(olhos, Color("#8fd6f2"), Color.WHITE)
		var a := Arte.veste(v, tinta)
		if a.size(): _peca(v, a[1], _f.cabeca if a[0] == "cabeca" else rosto)
	if brilho > 0:
		draw_texture_rect(Arte.corpo(valor, "#ffffff", "#ffffff"), Rect2(-Arte.MARGEM, Vector2(_f.larg, 100) + Arte.MARGEM * 2), false, Color(1, 1, 1, brilho))

## Quem olha para o fundo do mapa está de costas para você: não mostra os olhos nem o que leva no rosto.
const DO_ROSTO := ["oculos", "nariz", "oculosEscuros", "bigode", "barba", "monoculo", "tapaolho", "cachimbo", "piteira", "cicatriz", "microfone"]
func de_costas() -> bool: return olhar.y < -0.5 and absf(olhar.x) < absf(olhar.y)

func _peca(nome: String, desenho: String, onde: Vector2) -> void:
	var c := Rect2(-80, -90, 160, 220)
	draw_texture_rect(Arte.svg("veste %s %s" % [nome, tinta], desenho, c, 3.0, true), Rect2(c.position + onde, c.size), false)

func _olhos(olhos: Array, ink: Color) -> void:
	var fecha := fmod(t * 0.9 + _f.larg * 0.13, 4.0) < 0.12 or humor == "dorme"
	var r := 6.5 if _f.pequeno else 8.0
	if resto: r = 11.0
	for i in 2:
		if resto and i == 1: continue
		var o: Vector2 = olhos[i]
		if fecha:
			draw_line(o - Vector2(r, 0), o + Vector2(r, 0), ink, 4, true)
		else:
			draw_circle(o, r + 2.6, ink, true, -1, true)
			draw_circle(o, r, Color.WHITE, true, -1, true)
			draw_circle(o + olhar.limit_length(1.0) * r * 0.42, r * 0.5, Color("#10101c"), true, -1, true)
		var s := -1.0 if i == 0 else 1.0
		if humor == "bravo": draw_line(o + Vector2(s * r * 1.3, -r * 1.7), o + Vector2(-s * r * 0.8, -r * 0.8), ink, 5, true)
		if humor == "triste": draw_line(o + Vector2(s * r * 1.2, -r * 1.0), o + Vector2(-s * r * 0.7, -r * 1.8), ink, 4, true)

## Óculos escuros: tapam os olhos de verdade, onde quer que eles estejam.
func _escuros(olhos: Array, lente := Color("#10101c"), brilha := Color("#9fb0d4")) -> void:
	var preto := Color("#10101c") if lente == Color("#10101c") else Color(tinta)
	draw_line(olhos[0], olhos[1], preto, 5)
	for i in 2:
		var o: Vector2 = olhos[i]; var f := -1.0 if i == 0 else 1.0
		draw_line(o, o + Vector2(f * 21, -4), preto, 5)
		draw_colored_polygon(PackedVector2Array([o + Vector2(-14, -9), o + Vector2(14, -9), o + Vector2(12, 7), o + Vector2(5, 11), o + Vector2(-5, 11), o + Vector2(-12, 7)]), preto)
		if lente != preto: draw_colored_polygon(PackedVector2Array([o + Vector2(-11, -6), o + Vector2(11, -6), o + Vector2(9.5, 5.5), o + Vector2(4, 8), o + Vector2(-4, 8), o + Vector2(-9.5, 5.5)]), lente)
		draw_line(o + Vector2(-8, -3), o + Vector2(-1, -3), brilha, 3, true)

## O lenço vermelho identifica você em qualquer valor.
func _lenco(rosto: Vector2, ink: Color) -> void:
	var v := Color(Paletas.FIXAS.lenco)
	var o := rosto + Vector2(0, 25)
	var b := sin(t * 4.0) * 5.0 + (6.0 if andando else 0.0)
	var pano := PackedVector2Array([o + Vector2(12, -4), o + Vector2(28, -2 + b * 0.4), o + Vector2(44, 6 + b), o + Vector2(37, 16 + b), o + Vector2(24, 8 + b * 0.4), o + Vector2(10, 7)])
	draw_colored_polygon(pano, v)
	pano.append(pano[0]); draw_polyline(pano, ink, 4, true)
	for c in [[ink, 10.5], [v, 6.5]]:
		draw_line(o - Vector2(12, 0), o + Vector2(12, 0), c[0], c[1] * 2)
		draw_circle(o - Vector2(12, 0), c[1], c[0], true, -1, true); draw_circle(o + Vector2(12, 0), c[1], c[0], true, -1, true)

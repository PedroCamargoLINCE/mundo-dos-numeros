class_name Cenario
extends Control
## O que se vê ao fundo de uma luta: silhuetas da região, em dois tons da cor do céu. Desenhado uma vez só.

var p: Dictionary
var regiao := ""
var dentro := false
const RODAPE := 398.0 ## quanto falta do horizonte até a base da tela

var _longe: Color
var _perto: Color
var _luz: Color
var y0 := 0.0
var size_ := 0.0 ## largura fingida, para desenhar só metade do cenário

func _ready() -> void: mouse_filter = MOUSE_FILTER_IGNORE; clip_contents = true; offset_bottom = -RODAPE - 2; resized.connect(queue_redraw)

func _draw() -> void:
	var c := Color(p.cor3)
	_longe = c.darkened(0.1); _perto = c.darkened(0.24); _luz = Color(p.cor2).lerp(c, 0.25)
	y0 = size.y
	match regiao:
		"vila": _morros(); _casas(_perto, 0.0, 6)
		"pomar": _morros(); _copas(_longe, 64, 118, 5); _copas(_perto, 46, 74, 9)
		"estrada": _morros(); _copas(_longe, 40, 96, 13); _copas(_perto, 30, 52, 21); _postes()
		"desparelha": _casas(_longe, 0.05, 9, 60); _casas(_perto, 0.13, 7); _bandeirinhas()
		"porao": _arcos(); _canos()
		"torre": _engrenagem(Vector2(size.x * 0.1, y0 - 90), 150, 14, _longe); _engrenagem(Vector2(size.x * 0.9, y0 - 60), 190, 18, _longe); _mostrador()
		"parelha": _morros(); _dobrar(func(): _casas(_longe, 0.0, 9, 60)); _dobrar(func(): _casas(_perto, 0.0, 6)); _cercaViva()
		"motel": _cortinas()
		"avulsos": _estantes()
		"palacio": _espelhos()
		"noite": _luar(); _morros(); _copas(_perto, 46, 74, 11)
		_: _morros()
	if dentro and regiao in ["vila", "pomar", "desparelha", "estrada", "parelha"]: _sala()

## Desenha a metade esquerda e depois o reflexo dela na direita.
func _dobrar(f: Callable) -> void:
	var w := size.x; size_ = w / 2 + 6
	f.call(); draw_set_transform(Vector2(w, 0), 0, Vector2(-1, 1)); f.call(); draw_set_transform(Vector2.ZERO); size_ = 0.0

func _cercaViva() -> void:
	for lado in [-1, 1]: for i in 4:
		var x: float = size.x / 2 + lado * (90 + i * 160)
		draw_rect(Rect2(x - 5, y0 - 50, 10, 50), _luz.darkened(0.3))
		for k in 3: draw_circle(Vector2(x, y0 - 40 - k * 34), 28 - k * 7, _luz.darkened(0.12), true, -1, true)

func _cortinas() -> void:
	var a := Color(p.parede); draw_rect(Rect2(Vector2.ZERO, Vector2(size.x, y0)), a.darkened(0.42))
	var o := Vector2(size.x / 2, y0 - 176) # o letreiro: dois parênteses acesos e nada dentro
	for k in [[Color(p.cor2, 0.16), 46.0], [Color(p.cor2, 0.3), 30.0], [Color("#fff3c4"), 13.0]]:
		draw_arc(o + Vector2(66, 0), 150, PI * 0.8, PI * 1.2, 24, k[0], k[1], true); draw_arc(o - Vector2(66, 0), 150, -PI * 0.2, PI * 0.2, 24, k[0], k[1], true)
	for lado in [0, 1]: for i in 7:
		var w := size.x * 0.05; var x: float = i * w if lado == 0 else size.x - (i + 1) * w; var c := a.darkened(0.08 + (i % 2) * 0.13)
		draw_rect(Rect2(x, 0, w + 1, y0), c)
	for i in 16: draw_circle(Vector2(size.x * (i + 0.5) / 16, 20), size.x / 28, a.darkened(0.04 + (i % 2) * 0.1), true, -1, true)
	draw_rect(Rect2(0, 0, size.x, 22), a.darkened(0.04)); draw_rect(Rect2(0, y0 - 40, size.x, 40), a.darkened(0.55))

## O depósito: prateleiras até o teto, cada vão com um par de sapatos esperando dono.
func _estantes() -> void:
	draw_rect(Rect2(0, 0, size.x, y0), Color(p.parede).darkened(0.25)); var n := 12; var w := size.x / n
	for l in 4: for i in n:
		var q := Rect2(i * w + 7, y0 - 92 - l * 92, w - 14, 80); var h := i * 7 + l * 11
		draw_rect(q, Color(p.parede).darkened(0.45))
		if h % 4 == 0: draw_rect(Rect2(q.position + Vector2(12, 34), Vector2(w - 38, 46)), Color(p.cor2).darkened(0.35)); draw_rect(Rect2(q.position + Vector2(w / 2 - 18, 34), Vector2(12, 46)), Color(p.cor2).darkened(0.5))
		elif h % 4 == 1: for s in [0, 26]: draw_rect(Rect2(q.position + Vector2(18 + s, 64), Vector2(20, 16)), Color(p.cor1).darkened(0.4))
		elif h % 4 == 2: draw_rect(Rect2(q.position + Vector2(10, 58), Vector2(w - 34, 22)), Color(p.chao).darkened(0.25)); draw_circle(q.position + Vector2(24, 54), 9, Color(p.chao).lightened(0.2), true, -1, true)
	for x in [0.25, 0.75]: draw_line(Vector2(size.x * x, 0), Vector2(size.x * x, 96), _perto.darkened(0.4), 4); draw_circle(Vector2(size.x * x, 116), 90, Color(1, 0.95, 0.7, 0.1), true, -1, true); draw_circle(Vector2(size.x * x, 104), 15, Color("#fff3c4"), true, -1, true)

## Um corredor de espelhos: cada moldura tem outra dentro, e outra dentro.
func _espelhos() -> void:
	draw_rect(Rect2(0, 0, size.x, y0), Color(p.parede))
	for i in 5:
		var o := Vector2(size.x * (i + 0.5) / 5, y0 - 172)
		for k in 6:
			var r := Vector2(size.x * 0.078, 150) * pow(0.74, k); var c := Color(p.cor2).lerp(Color(p.parede), 0.35 + k * 0.07) if k % 2 == 0 else Color(p.chao).darkened(k * 0.05)
			draw_rect(Rect2(o - r, r * 2), c); draw_circle(o - Vector2(0, r.y), r.x, c, true, -1, true)
	for i in 6: var x := size.x * i / 5; draw_rect(Rect2(x - 17, 0, 34, y0), Color(p.chao).darkened(0.08)); draw_rect(Rect2(x + 5, 0, 12, y0), Color(p.chao).darkened(0.2))
	draw_rect(Rect2(0, y0 - 26, size.x, 26), Color(p.parede).darkened(0.2))

func _luar() -> void:
	draw_rect(Rect2(0, 0, size.x, y0), Color(p.chao).darkened(0.25))
	for i in 60: draw_circle(Vector2(fmod(i * 397.0, size.x), fmod(i * 173.0, y0 * 0.8)), 1.5 + i % 3 * 0.8, Color(1, 1, 0.9, 0.35 + i % 4 * 0.15))
	var o := Vector2(size.x * 0.78, 110); draw_circle(o, 62, Color("#fff6d8"), true, -1, true); draw_circle(o + Vector2(24, -14), 54, Color(p.chao).darkened(0.25), true, -1, true)

func _morros() -> void:
	for i in 4: _elipse(Vector2(size.x * (0.08 + i * 0.3), y0), Vector2(280 + i % 2 * 90, 120 + i % 3 * 34), _longe)

func _elipse(o: Vector2, r: Vector2, c: Color) -> void:
	var q := PackedVector2Array()
	for i in 41: q.append(o + Vector2(cos(PI + PI * i / 40.0) * r.x, sin(PI + PI * i / 40.0) * r.y))
	draw_colored_polygon(q, c)

func _copas(c: Color, r: float, alto: float, n: int) -> void:
	for i in n:
		var x := size.x * (i + 0.5) / n + (i * 37 % 23) - 11; var k := r * (0.8 + (i * 53 % 10) * 0.045)
		draw_rect(Rect2(x - 5, y0 - alto, 10, alto), c); draw_circle(Vector2(x, y0 - alto - k * 0.3), k, c, true, -1, true)

func _casas(c: Color, torta: float, n: int, sobe := 0.0) -> void:
	var largo := size_ if size_ > 0 else size.x
	for i in n:
		var w := largo / n * (0.72 + (i * 31 % 7) * 0.05); var x := largo * i / n + (i * 47 % 19)
		var h := 70.0 + (i * 59 % 5) * 17 + sobe; var t := h * torta * (1 if i % 2 else -1) * 1.6
		draw_colored_polygon(PackedVector2Array([Vector2(x, y0), Vector2(x + t, y0 - h), Vector2(x + w + t, y0 - h), Vector2(x + w, y0)]), c)
		draw_colored_polygon(PackedVector2Array([Vector2(x + t - 14, y0 - h), Vector2(x + w * 0.24 + t * 1.6, y0 - h - 58), Vector2(x + w * 0.78 + t * 1.6, y0 - h - 58), Vector2(x + w + t + 14, y0 - h)]), c)
		if sobe: continue
		for k in 3:
			if (i * 7 + k * 5) % 4 == 0: continue
			var o := Vector2(x + w * (0.2 + k * 0.27) + t * 0.55, y0 - h * 0.6)
			draw_rect(Rect2(o, Vector2(20, 24)), _luz)

func _postes() -> void:
	for i in 3:
		var x := size.x * (0.16 + i * 0.36)
		draw_rect(Rect2(x - 4, y0 - 190, 8, 190), _perto); draw_rect(Rect2(x - 34, y0 - 176, 68, 7), _perto)
		if i < 2: for s in [-28, 28]: _fio(Vector2(x + s, y0 - 176), Vector2(size.x * (0.52 + i * 0.36) + s, y0 - 176), 34)

func _fio(a: Vector2, b: Vector2, cai: float, passo := 0) -> void:
	var q := PackedVector2Array()
	for i in 21: q.append(a.lerp(b, i / 20.0) + Vector2(0, sin(PI * i / 20.0) * cai))
	draw_polyline(q, _perto, 3, true)
	if passo: for i in range(1, 20, passo):
		var o := q[i]; var c: Color = [Color(p.cor1), Color(p.cor2), Color(p.chao)][i % 3]
		draw_colored_polygon(PackedVector2Array([o + Vector2(-11, 0), o + Vector2(11, 0), o + Vector2(8, 26), o + Vector2(0, 17), o + Vector2(-8, 26)]), c.lerp(Color(p.cor3), 0.3))

func _bandeirinhas() -> void:
	for i in 3: _fio(Vector2(size.x * (i * 0.36 - 0.05), 70 + i % 2 * 26), Vector2(size.x * (i * 0.36 + 0.31), 96 - i % 2 * 26), 48, 2)

func _arcos() -> void:
	draw_rect(Rect2(0, 0, size.x, y0), _perto)
	for i in 5:
		var x := size.x * (i + 0.5) / 5; var r := size.x / 10 - 26
		draw_rect(Rect2(x - r, y0 - 130, r * 2, 130), _longe); _elipse(Vector2(x, y0 - 129), Vector2(r, r * 0.95), _longe)
		for k in 9: # aduelas do arco
			var a := PI + PI * k / 8.0; var d := Vector2(cos(a), sin(a) * 0.95)
			draw_line(Vector2(x, y0 - 129) + d * r, Vector2(x, y0 - 129) + d * (r + 20), _longe, 3)

func _canos() -> void:
	for q in [[56, 24], [104, 14]]:
		draw_rect(Rect2(0, q[0], size.x, q[1]), _perto.darkened(0.22))
		for i in 7: draw_rect(Rect2(size.x * (i + 0.3) / 7, q[0] - 5, 18, q[1] + 10), _perto.darkened(0.35))
	for i in 3: var x := size.x * (0.24 + i * 0.28); draw_rect(Rect2(x, 70, 18, 90 + i % 2 * 50), _perto.darkened(0.22)); draw_circle(Vector2(x + 9, 190 + i % 2 * 50), 6, _luz)

func _engrenagem(o: Vector2, r: float, n: int, c: Color) -> void:
	for i in n: draw_set_transform(o, TAU * i / n); draw_rect(Rect2(-r * 0.09, -r * 1.14, r * 0.18, r * 0.3), c)
	draw_set_transform(Vector2.ZERO); draw_circle(o, r, c, true, -1, true); draw_circle(o, r * 0.62, Color(p.cor3), true, -1, true)
	for i in 5: draw_line(o, o + Vector2.from_angle(TAU * i / 5) * r * 0.7, c, r * 0.13)
	draw_circle(o, r * 0.2, c, true, -1, true)

## O relógio visto por dentro, ao contrário e com treze horas.
func _mostrador() -> void:
	var o := Vector2(size.x / 2, y0 - 120); var r := 190.0
	draw_circle(o, r, _perto, true, -1, true); draw_circle(o, r - 16, Color(p.cor3).lightened(0.3), true, -1, true)
	for i in 13: var d := Vector2.from_angle(TAU * i / 13 - PI / 2); draw_line(o + d * (r - 26), o + d * (r - 50), _perto, 9)
	draw_line(o, o + Vector2(-54, -72), _perto, 12, true); draw_line(o, o + Vector2(16, -134), _perto, 8, true); draw_circle(o, 13, _perto, true, -1, true)

func _sala() -> void:
	draw_rect(Rect2(0, 0, size.x, y0), Color(p.parede))
	var e := Color(p.parede).darkened(0.12)
	for i in 14: draw_rect(Rect2(size.x * i / 14, 0, size.x / 28, y0), Color(p.parede).darkened(0.05))
	draw_rect(Rect2(0, y0 - 54, size.x, 54), e); draw_rect(Rect2(0, y0 - 62, size.x, 10), e.darkened(0.15))
	for x in [0.17, 0.83]:
		var q := Rect2(size.x * x - 80, y0 - 260, 160, 150); draw_rect(q.grow(12), e.darkened(0.15)); draw_rect(q, Color(p.cor3).lightened(0.55))
		draw_rect(Rect2(q.position + Vector2(76, 0), Vector2(8, 150)), e.darkened(0.15)); draw_rect(Rect2(q.position + Vector2(0, 71), Vector2(160, 8)), e.darkened(0.15))

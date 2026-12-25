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
		"baixa": _muro(); _barracos(); _varal()
		"crivo": _cidade()
		"cassino": _palco()
		"arquivo": _gavetas()
		"patio": _plateia()
		"croche": _renda()
		"abaixo": _lago()
		"vermelho": _vermelho()
		"penhor", "penhor_dentro": _penhor()
		"nevasca": _nevasca()
		"avesso": _avesso()
		_: _morros()
	if dentro and regiao in ["vila", "pomar", "desparelha", "estrada", "parelha", "vermelho", "avesso", "abaixo"]: _sala()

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

## O muro visto de baixo: ocupa o céu inteiro e ainda assim alguém pôs mais uma fileira.
func _muro() -> void:
	var a := Color("#8c97b8").lerp(_perto, 0.35); draw_rect(Rect2(0, 46, size.x, y0), a)
	for l in 9: for i in 19:
		var x := size.x * (i - 0.5 * (l % 2)) / 18; draw_rect(Rect2(x + 2, 50 + l * 44, size.x / 18 - 4, 40), a.lightened(0.05 + ((i * 7 + l * 5) % 4) * 0.025))
	for i in 13: draw_rect(Rect2(size.x * (i + 0.25) / 13, 14, size.x / 26, 34), a)

func _barracos() -> void:
	for i in 7:
		var w := size.x / 7 * (0.86 + (i * 31 % 4) * 0.07); var x := size.x * i / 7 + (i * 47 % 13) - 8; var h := 74.0 + (i * 59 % 5) * 15
		var c := _perto.lerp(Color(p.cor1), 0.12 + (i % 3) * 0.1).darkened(0.12); draw_rect(Rect2(x, y0 - h, w, h), c)
		for k in 5: draw_rect(Rect2(x + w * k / 5, y0 - h, 3, h), c.darkened(0.12))
		var t := PackedVector2Array([Vector2(x - 12, y0 - h + 8), Vector2(x + 6, y0 - h - 24 - i % 3 * 8), Vector2(x + w + 12, y0 - h - 16), Vector2(x + w + 8, y0 - h + 8)]); draw_colored_polygon(t, c.darkened(0.28))
		draw_rect(Rect2(x + w * (0.2 + i % 2 * 0.35), y0 - h * 0.7, 34, 28), _luz.lightened(0.25))

func _varal() -> void:
	for i in 2:
		var a := Vector2(size.x * (0.06 + i * 0.52), y0 - 190 + i * 14); var b := a + Vector2(size.x * 0.38, -16); _fio(a, b, 30)
		for k in 6:
			var o := a.lerp(b, (k + 0.7) / 7) + Vector2(0, sin(PI * (k + 0.7) / 7) * 30); var c: Color = [Color(p.cor1), Color("#fffdf2"), Color(p.cor2)][(k + i) % 3].lerp(_longe, 0.22); draw_rect(Rect2(o, Vector2(34, 42 + k % 3 * 8)), c); draw_line(o + Vector2(4, 36), o + Vector2(30, 6), Color("#e8213a", 0.7), 4, true)

## A cidade dos primos: casas iguais, quase todas apagadas, e a torre com uma luz acesa.
func _cidade() -> void:
	var ceu := Color(p.chao).darkened(0.35 if Color(p.chao).v < 0.5 else 0.0); draw_rect(Rect2(0, 0, size.x, y0), ceu)
	if Color(p.chao).v < 0.5: for i in 26: draw_circle(Vector2(fmod(i * 397.0, size.x), fmod(i * 131.0, 120)), 1.5 + i % 2, Color(1, 1, 0.9, 0.5))
	var a := ceu.lerp(Color(p.cor1), 0.2); draw_rect(Rect2(0, y0 - 190, size.x, 190), a.darkened(0.1)); for i in 25: draw_rect(Rect2(size.x * i / 25, y0 - 206, size.x / 50, 18), a.darkened(0.1))
	var x := size.x * 0.5 - 10; draw_rect(Rect2(x, y0 - 246, 110, 246), a.darkened(0.42)); draw_colored_polygon(PackedVector2Array([Vector2(x - 16, y0 - 242), Vector2(x + 55, y0 - 306), Vector2(x + 126, y0 - 242)]), a.darkened(0.42))
	draw_circle(Vector2(x + 55, y0 - 200), 54, Color(1, 0.85, 0.45, 0.12), true, -1, true); draw_rect(Rect2(x + 38, y0 - 220, 34, 42), Color("#ffd98a")); draw_line(Vector2(x + 55, y0 - 220), Vector2(x + 55, y0 - 178), a.darkened(0.42), 4)
	for i in 10:
		var w := size.x / 10; var o := Vector2(w * i, y0); var c := a.darkened(0.3 + (i % 2) * 0.07)
		if i in [3, 7]: draw_rect(Rect2(o + Vector2(w / 2 - 3, -56), Vector2(6, 56)), c); draw_rect(Rect2(o + Vector2(w / 2 - 26, -78), Vector2(52, 30)), Color("#fffdf2").lerp(a, 0.45)); draw_line(o + Vector2(w / 2 - 20, -52), o + Vector2(w / 2 + 20, -74), Color("#e8213a"), 5, true); continue
		draw_rect(Rect2(o + Vector2(10, -88), Vector2(w - 20, 88)), c); draw_colored_polygon(PackedVector2Array([o + Vector2(2, -86), o + Vector2(22, -134), o + Vector2(w - 22, -134), o + Vector2(w - 2, -86)]), c.darkened(0.12))
		for k in 2: draw_rect(Rect2(o + Vector2(26 + k * (w - 78), -64), Vector2(26, 30)), Color("#ffd98a") if i in [1, 5] and k == 0 else c.darkened(0.3))

## O cassino: cortina, lâmpadas e dois canhões de luz procurando alguém.
func _palco() -> void:
	var a := Color(p.parede); draw_rect(Rect2(0, 0, size.x, y0), a.darkened(0.3))
	for i in 22: var w := size.x / 22; draw_rect(Rect2(i * w, 0, w * 0.55, y0), a.darkened(0.12 + (i % 3) * 0.05))
	for k in [[0.24, 0.42], [0.76, 0.58]]: draw_colored_polygon(PackedVector2Array([Vector2(size.x * k[0] - 14, 0), Vector2(size.x * k[0] + 14, 0), Vector2(size.x * k[1] + 170, y0), Vector2(size.x * k[1] - 170, y0)]), Color(1, 0.93, 0.7, 0.13))
	for i in 9: draw_circle(Vector2(size.x * (i + 0.5) / 9, 6), size.x / 15, a.darkened(0.02 + (i % 2) * 0.08), true, -1, true)
	for i in 28: var o := Vector2(size.x * (i + 0.5) / 28, y0 - 34); draw_circle(o, 15, Color(p.cor2, 0.2), true, -1, true); draw_circle(o, 7, Color("#fff3c4") if i % 3 else Color(p.cor2), true, -1, true)
	draw_rect(Rect2(0, y0 - 20, size.x, 20), Color(p.cor2).darkened(0.25))

## O Arquivo: gavetas até o teto. Quarenta e uma têm etiqueta.
func _gavetas() -> void:
	var a := Color(p.parede); draw_rect(Rect2(0, 0, size.x, y0), a.darkened(0.42)); var n := 14; var w := size.x / n
	for l in 6: for i in n:
		var q := Rect2(i * w + 4, y0 - 66 - l * 66, w - 8, 58); var h := i * 5 + l * 3; draw_rect(q, a.darkened(0.12 + (h % 3) * 0.06)); draw_rect(Rect2(q.position + Vector2(w / 2 - 18, 36), Vector2(28, 7)), a.darkened(0.5))
		if h % 2: draw_rect(Rect2(q.position + Vector2(w / 2 - 24, 10), Vector2(40, 17)), Color("#fffdf2").lerp(a, 0.2))
		if h % 11 == 4: draw_rect(Rect2(q.position + Vector2(0, 14), Vector2(w - 8, 52)), a.lightened(0.05)); for k in 4: draw_rect(Rect2(q.position + Vector2(8 + k * 5, 2 + k * 3), Vector2(w - 34, 14)), Color("#fffdf2").darkened(k * 0.06))
	var e := size.x * 0.66; for s in [0, 62]: draw_line(Vector2(e + s, 0), Vector2(e + s + 56, y0), a.darkened(0.6), 9, true)
	for k in 9: draw_line(Vector2(e + 7 * k + 4, 44 * k + 20), Vector2(e + 7 * k + 66, 44 * k + 20), a.darkened(0.6), 7, true)

## O Pátio: arquibancada escura. Ninguém aplaude.
func _plateia() -> void:
	var a := Color(p.parede).darkened(0.25); draw_rect(Rect2(0, 0, size.x, y0), a)
	for l in 4:
		var y := y0 - 250 + l * 72; var c := a.darkened(0.2 + l * 0.12); draw_rect(Rect2(0, y, size.x, 90), c)
		for i in 15:
			var o := Vector2(size.x * (i + 0.5 * (l % 2) + 0.2) / 15, y - 6 - (i * 13 + l * 7) % 9); draw_circle(o, 21, c, true, -1, true); draw_rect(Rect2(o + Vector2(-27, 14), Vector2(54, 40)), c)
			if (i * 3 + l) % 5 and l > 0: for s in [-7, 7]: draw_circle(o + Vector2(s, -2), 3.4, Color("#fff6da", 0.75), true, -1, true)
	for k in [0.18, 0.82]: draw_colored_polygon(PackedVector2Array([Vector2(size.x * k - 10, 0), Vector2(size.x * k + 10, 0), Vector2(size.x * 0.5 + 330, y0), Vector2(size.x * 0.5 - 330, y0)]), Color(0.8, 0.88, 1, 0.09))

## A casa da Madrinha: uma toalha de crochê do tamanho da parede.
func _renda() -> void:
	var a := Color(p.parede); draw_rect(Rect2(0, 0, size.x, y0), a.darkened(0.06)); for i in 18: draw_rect(Rect2(size.x * i / 18, 0, size.x / 36, y0), a.darkened(0.11))
	for q in [[Vector2(size.x * 0.5, y0 - 170), 230.0], [Vector2(size.x * 0.1, y0 - 60), 130.0], [Vector2(size.x * 0.9, y0 - 60), 130.0]]:
		var o: Vector2 = q[0]; var r: float = q[1]; var c := Color("#fff8ee", 0.72)
		for k in 5: draw_arc(o, r * (0.2 + k * 0.17), 0, TAU, 64, c, 4, true)
		for k in 24: var d := Vector2.from_angle(TAU * k / 24); draw_line(o + d * r * 0.2, o + d * r * 0.88, c, 2.4, true); draw_arc(o + d * r * 0.93, r * 0.115, 0, TAU, 14, c, 3.4, true)
		for k in 12: draw_circle(o + Vector2.from_angle(TAU * (k + 0.5) / 12) * r * 0.45, r * 0.06, c, true, -1, true)
	draw_rect(Rect2(0, y0 - 30, size.x, 30), a.darkened(0.3)); for i in 40: draw_circle(Vector2(size.x * (i + 0.5) / 40, y0 - 30), size.x / 80, a.darkened(0.3), true, -1, true)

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

# ---------- Abaixo de Zero ----------
## O Lago Zero: céu de breu, um astro que joga sombra, e gente de pé dentro do gelo até o horizonte.
func _lago() -> void:
	var ceu := Color(p.tinta).lerp(Color(p.cor3), 0.22); draw_rect(Rect2(0, 0, size.x, y0), ceu)
	var o := Vector2(size.x * 0.2, 118)
	for k in [[96.0, 0.1], [74.0, 0.16]]: draw_circle(o, k[0], Color(0, 0, 0, k[1]), true, -1, true)
	draw_circle(o, 54, Color("#05070f"), true, -1, true); draw_arc(o, 57, 0, TAU, 64, Color(p.chao, 0.75), 3, true)
	for i in 70: # cinza de carta: cai devagar, clara e escura
		var q := Vector2(fmod(i * 397.0, size.x), fmod(i * 173.0, y0 * 0.92)); var c := Color(p.chao, 0.55) if i % 3 else Color("#05070f", 0.5)
		if i % 5 == 0: draw_set_transform(q, i * 0.7); draw_rect(Rect2(-5, -3, 10, 6), c); draw_set_transform(Vector2.ZERO)
		else: draw_circle(q, 1.6 + i % 3, c, true, -1, true)
	var longe := ceu.lerp(Color(p.chao), 0.3); var perto := ceu.lerp(Color(p.chao), 0.55)
	draw_rect(Rect2(0, y0 - 46, size.x, 46), longe)
	for i in 23: _lasca(Vector2(size.x * (i + 0.5) / 23 + (i * 37 % 19) - 9, y0 - 40), 26 + (i * 53 % 4) * 7, longe, ceu, i)
	draw_rect(Rect2(0, y0 - 18, size.x, 18), perto)
	for i in 9: _lasca(Vector2(size.x * (i + 0.5) / 9 + (i * 61 % 43) - 21, y0 - 8), 96 + (i * 47 % 5) * 16, perto, ceu, i + 3)
## Um bloco de gelo com alguém dentro, o rosto limpo de neve.
func _lasca(o: Vector2, h: float, c: Color, dentro_: Color, k: int) -> void:
	var w := h * 0.36; var t := (k % 3 - 1) * w * 0.3
	draw_colored_polygon(PackedVector2Array([o + Vector2(-w, 0), o + Vector2(-w * 1.1 + t * 0.4, -h * 0.55), o + Vector2(-w * 0.4 + t, -h), o + Vector2(w * 0.5 + t, -h * 0.94), o + Vector2(w * 1.1 + t * 0.4, -h * 0.5), o + Vector2(w, 0)]), c)
	if h < 60: return
	var m := o + Vector2(t * 0.5, -h * 0.42); var s := c.lerp(dentro_, 0.42)
	draw_arc(m, h * 0.13, 0, TAU, 28, s, h * 0.075, true); draw_arc(m + Vector2(0, -h * 0.04), h * 0.13, 0, TAU, 28, s, h * 0.075, true)
	for x in [-1, 1]: draw_line(m + Vector2(x * h * 0.05, h * 0.16), m + Vector2(x * h * 0.05, h * 0.36), s, h * 0.05, true)
	draw_circle(m + Vector2(0, -h * 0.2), h * 0.085, c.lightened(0.35), true, -1, true)
	for x in [-1, 1]: draw_line(m + Vector2(x * h * 0.045 - h * 0.022, -h * 0.2), m + Vector2(x * h * 0.045 + h * 0.022, -h * 0.2), s, 2.4, true)
	draw_line(o + Vector2(-w * 0.7, -h * 0.2), o + Vector2(-w * 0.62 + t * 0.4, -h * 0.62), c.lightened(0.3), 4, true)

## Vermelho: a cidade de quem deve. Prédio em cima de prédio, letreiro de menos, e nenhuma janela no azul.
func _vermelho() -> void:
	var ceu := Color(p.cor3); var a := Color(p.cor1).lerp(ceu, 0.35)
	for i in 14: # fundo: torres finas
		var w := size.x / 14; var h := 150.0 + (i * 59 % 7) * 22; var c := a.lerp(ceu, 0.45)
		draw_rect(Rect2(i * w + 6, y0 - h, w - 12, h), c); draw_rect(Rect2(i * w + w * 0.38, y0 - h - 26, 5, 26), c)
		if i % 4 == 1: draw_rect(Rect2(i * w + w * 0.2, y0 - h - 16, w * 0.6, 16), c)
	for i in 8: # frente: prédios com toldo e janelas acesas
		var w := size.x / 8; var x := i * w + (i * 47 % 13); var h := 92.0 + (i * 31 % 5) * 26; var c := a.darkened(0.18 + (i % 2) * 0.08)
		draw_rect(Rect2(x, y0 - h, w - 16, h), c)
		for l in int(h / 40): for k in 3:
			if (i * 7 + k * 5 + l * 3) % 4 == 0: continue
			draw_rect(Rect2(x + 14 + k * (w - 44) / 3, y0 - h + 14 + l * 38, 20, 22), Color(p.cor2).lerp(c, 0.25) if (i + k + l) % 3 else c.darkened(0.3))
		for k in 5: draw_rect(Rect2(x + k * (w - 16) / 5, y0 - 32, (w - 16) / 5 + 1, 12), Color(p.cor1) if k % 2 else Color(p.caminho).lerp(c, 0.2))
		if i % 3 == 1: # letreiro: um menos aceso
			var o := Vector2(x + (w - 16) / 2, y0 - h - 24); draw_rect(Rect2(o + Vector2(-3, 0), Vector2(6, 24)), c)
			draw_rect(Rect2(o + Vector2(-40, -34), Vector2(80, 36)), c.darkened(0.4)); draw_rect(Rect2(o + Vector2(-26, -22), Vector2(52, 12)), Color(p.cor2, 0.25)); draw_rect(Rect2(o + Vector2(-22, -19), Vector2(44, 6)), Color("#fff3c4"))
	for i in 2: _fio(Vector2(size.x * (0.04 + i * 0.5), y0 - 150 - i * 20), Vector2(size.x * (0.44 + i * 0.5), y0 - 172 + i * 30), 36, 3)

## A Casa Menos Cem: veludo, moldura dourada, e a prateleira do prego com tudo que alguém não voltou para buscar.
func _penhor() -> void:
	var a := Color(p.parede); var ouro := Color(p.cor2).lerp(a, 0.25); draw_rect(Rect2(0, 0, size.x, y0), a.darkened(0.2))
	for i in 20: draw_rect(Rect2(size.x * i / 20, 0, size.x / 40, y0), a.darkened(0.3))
	for l in 2:
		var y := y0 - 96 - l * 122; draw_rect(Rect2(0, y, size.x, 10), ouro.darkened(0.25))
		for i in 16:
			var o := Vector2(size.x * (i + 0.5) / 16 + (i * 29 % 11) - 5, y); var h := (i * 7 + l * 5) % 6; var c := a.darkened(0.5)
			match h:
				0: draw_rect(Rect2(o + Vector2(-5, -74), Vector2(10, 40)), c); draw_circle(o + Vector2(0, -22), 22, c, true, -1, true); draw_circle(o + Vector2(0, -40), 14, c, true, -1, true) # viola
				1: draw_circle(o + Vector2(0, -26), 24, c, true, -1, true); draw_circle(o + Vector2(0, -26), 17, ouro.darkened(0.1), true, -1, true); draw_line(o + Vector2(0, -26), o + Vector2(0, -40), c, 3); draw_line(o + Vector2(0, -26), o + Vector2(9, -22), c, 3) # relógio
				2: draw_rect(Rect2(o + Vector2(-24, -34), Vector2(48, 34)), c); draw_rect(Rect2(o + Vector2(-28, -42), Vector2(56, 10)), c) # caixa
				3: draw_rect(Rect2(o + Vector2(-17, -8), Vector2(34, 8)), c); draw_colored_polygon(PackedVector2Array([o + Vector2(-13, -8), o + Vector2(-17, -52), o + Vector2(17, -52), o + Vector2(13, -8)]), c) # cartola
				4: draw_rect(Rect2(o + Vector2(-20, -60), Vector2(40, 60)), ouro.darkened(0.2)); draw_rect(Rect2(o + Vector2(-14, -54), Vector2(28, 48)), c) # retrato
				_: draw_rect(Rect2(o + Vector2(-9, -50), Vector2(18, 50)), c); draw_circle(o + Vector2(0, -54), 12, c, true, -1, true) # troféu
			draw_rect(Rect2(o + Vector2(8, -16), Vector2(15, 10)), Color("#fffdf2").lerp(a, 0.25)) # a etiqueta
	var m := Vector2(size.x / 2, 0) # lustre
	draw_line(m, m + Vector2(0, 54), ouro, 5); draw_arc(m + Vector2(0, 40), 86, 0.2, PI - 0.2, 24, ouro, 6, true)
	for i in 5: var q := m + Vector2(-80 + i * 40, 66 + sin(PI * i / 4.0) * 44); draw_circle(q, 26, Color(p.cor2, 0.14), true, -1, true); draw_circle(q, 9, Color("#fff3c4"), true, -1, true)
	draw_rect(Rect2(0, y0 - 26, size.x, 26), a.darkened(0.5)); for i in 32: draw_circle(Vector2(size.x * (i + 0.5) / 32, y0 - 26), size.x / 64, a.darkened(0.5), true, -1, true)

## A nevasca: branco demais. O que se vê são os postes escuros, de longe, e a cinza passando deitada.
func _nevasca() -> void:
	var a := Color(p.chao); var c := Color(p.tinta); draw_rect(Rect2(0, 0, size.x, y0), a.lerp(c, 0.05))
	for i in 5: _elipse(Vector2(size.x * (i * 0.26 - 0.02), y0), Vector2(250 + i % 2 * 80, 60 + i % 3 * 22), a.lerp(c, 0.09))
	for i in 4:
		var x := size.x * (0.1 + i * 0.27); var k := 0.1 + (i % 2) * 0.07; var h := 150.0 - (i % 2) * 44
		draw_circle(Vector2(x, y0 - h - 12), 60 - (i % 2) * 14, Color(c, k * 0.9), true, -1, true); draw_rect(Rect2(x - 3, y0 - h, 6, h), a.lerp(c, k * 2.2)); draw_rect(Rect2(x - 9, y0 - h - 24, 18, 24), a.lerp(c, k * 2.2))
	for i in 90:
		var q := Vector2(fmod(i * 397.0, size.x), fmod(i * 173.0, y0)); var l := 30.0 + (i * 13 % 5) * 16
		draw_line(q, q + Vector2(l, l * 0.22), Color(c, 0.07 + (i % 3) * 0.035) if i % 4 else Color(1, 1, 1, 0.9), 2.0 + i % 3, true)

## A Vila da Unidade do avesso: as mesmas casas, penduradas no céu, de ponta-cabeça.
func _avesso() -> void:
	_morros()
	var antes := y0; y0 = antes * 0.56; draw_set_transform(Vector2(size.x, y0), 0, Vector2(-1, -1))
	_casas(_longe, 0.0, 9, 46); _casas(_perto, 0.0, 6)
	y0 = antes; draw_set_transform(Vector2.ZERO)
	for i in 3: var x := size.x * (0.2 + i * 0.3); draw_rect(Rect2(x - 4, 0, 8, antes * 0.56 + 40 + i % 2 * 30), _perto); draw_circle(Vector2(x, antes * 0.56 + 48 + i % 2 * 30), 15, _luz, true, -1, true) # os postes também pendem

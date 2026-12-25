class_name Efeitos
## Os efeitos de golpe da luta: um recorte de papel por tipo de conta, e os de quem apanha, cresce ou zera.
## Regras (docs/INTERFACE.md, "O traço" e docs/ARTE.md): menos de um segundo, um efeito grande por vez,
## entra com mola e sai seco, cor chapada com contorno da tinta da paleta, e nunca sobe até a faixa de cima
## (por isso tudo se mede pela altura de quem está no lugar, `l.alto_()`).

## A conta acertou alguém. `sinal` é o da conta; `cor` é a de quem bateu.
static func golpe(arena: Node, l: Lugar, sinal: String, cor: Color, tinta: Color) -> void:
	_por(arena, l, { "+": "mais", "−": "menos", "×": "vezes", "÷": "dividido", "√": "raiz", "=": "igual" }.get(sinal, "estrela"), cor, tinta)
## Alguém do grupo apanhou.
static func dano(arena: Node, l: Lugar, tinta: Color) -> void: _por(arena, l, "estrela", Color("#ff5a5a"), tinta, 0.55, 0.42)
## Um inimigo cresceu.
static func cresceu(arena: Node, l: Lugar, cor: Color, tinta: Color) -> void: _por(arena, l, "sobe", cor, tinta, 0.5, 0.5)
## Um inimigo virou zero.
static func zerou(arena: Node, l: Lugar, tinta: Color) -> void: _por(arena, l, "zero", Color("#c3cbdf"), tinta, 0.5, 0.55)

## Luta de chefe: uma tira de papel rasgado atravessa o chão, atrás de quem luta, com o nome de quem chegou. Não espera nada e some em menos de um segundo.
static func chefe(fundo: Control, nome: String, cor: Color, tinta: Color) -> void:
	var f := Tira.new(); f.nome = nome; f.cor = cor; f.tinta = tinta; f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.add_child(f)

static func _por(arena: Node, l: Lugar, tipo: String, cor: Color, tinta: Color, onde := 0.5, dura := 0.6) -> void:
	var e := Recorte.new(); e.tipo = tipo; e.cor = cor; e.tinta = tinta; e.dura = dura
	e.u = clampf(l.alto_() / 168.0, 0.55, 1.5); e.position = l.position + Vector2(0, -l.alto_() * onde); e.z_index = 3
	arena.add_child(e)

class Recorte extends Node2D:
	var tipo := "estrela"; var cor := Color.WHITE; var tinta := Color.BLACK; var dura := 0.6; var u := 1.0; var t := 0.0
	var _s := randf() * TAU

	func _process(d: float) -> void:
		t += d
		if t >= dura: queue_free(); return
		modulate.a = 1.0 - smoothstep(0.82, 1.0, t / dura); queue_redraw()

	## Entra com mola: passa do tamanho e volta.
	func _mola(de: float, leva := 0.16) -> float:
		var k := clampf((t - de) / leva, 0.0, 1.0)
		return 1.0 + 2.70158 * pow(k - 1.0, 3) + 1.70158 * pow(k - 1.0, 2) if k > 0.0 else 0.0
	func _ate(de: float, leva: float) -> float: return clampf((t - de) / leva, 0.0, 1.0)

	func _traco(a: Vector2, b: Vector2, w: float, c := cor) -> void:
		for q in [[Color.WHITE, w + 13.0], [tinta, w + 7.0], [c, w]]:
			draw_line(a, b, q[0], q[1], true); draw_circle(a, q[1] * 0.5, q[0], true, -1, true); draw_circle(b, q[1] * 0.5, q[0], true, -1, true)
	func _forma(pts: PackedVector2Array, c := cor, w := 4.0) -> void:
		var f := PackedVector2Array(); for q in pts: f.append(q + Vector2(3, 3))
		draw_colored_polygon(pts, Color.WHITE); draw_colored_polygon(f, c)
		var b := pts.duplicate(); b.append(pts[0]); draw_polyline(b, tinta, w, true)
	func _cruz(c: Vector2, r: float, w: float, gira := 0.0) -> void:
		var a := Vector2.from_angle(gira) * r; var b := a.orthogonal()
		_traco(c - a, c + a, w); _traco(c - b, c + b, w)
	func _lascas(n: int, cai := 190.0) -> void:
		for i in n:
			var a := _s + i * 2.399; var k := _ate(0.05, dura)
			var o := Vector2.from_angle(a) * (30 + 120 * (1 - pow(1 - k, 3))) * u + Vector2(0, cai * k * k * u)
			var r := (9.0 - i % 3 * 2.5) * u
			_forma(PackedVector2Array([o + Vector2(-r, -r * 0.6).rotated(a), o + Vector2(r, -r * 0.3).rotated(a), o + Vector2(r * 0.4, r).rotated(a)]), cor if i % 2 else Color.WHITE, 3.0)

	func _draw() -> void:
		match tipo:
			"mais":      # juntou: cruzinhas que saltam para fora
				for i in 5:
					var m := _mola(i * 0.035)
					if m <= 0.0: continue
					var a := -PI * 0.5 + (i - 2) * 0.62
					_cruz(Vector2.from_angle(a) * (22 + 56 * m) * u + Vector2(0, 10 * u), (13 - absi(i - 2) * 2.5) * m * u, 6.0 * u, sin(_s + i) * 0.3)
			"menos":     # tirou: um corte que atravessa, e o pedaço que cai
				var k := _ate(0.0, 0.1); var a := Vector2(-104, 12).rotated(-0.14) * u; var b := Vector2(104, 12).rotated(-0.14) * u
				_lascas(4)
				_traco(a, a.lerp(b, k), 11.0 * u * (1.0 - 0.5 * _ate(0.3, dura - 0.3)))
			"vezes":     # multiplicou: um xis, e os ecos dele
				for i in 3:
					var m := _mola(i * 0.11)
					if m <= 0.0: continue
					var c: Vector2 = [Vector2.ZERO, Vector2(-74, -40), Vector2(70, -52)][i] * u; var r: float = [54.0, 26.0, 20.0][i] * m * u
					_cruz(c, r, [11.0, 7.0, 6.0][i] * u, PI * 0.25 + (0.3 * (1 - m)))
			"dividido":  # partiu: a barra corta e os dois pontos se afastam
				var k := _ate(0.0, 0.1); var m := _mola(0.08)
				_traco(Vector2(-92 * k, 0) * u, Vector2(92 * k, 0) * u, 10.0 * u)
				if m > 0.0:
					var d := (34 + 26 * _ate(0.1, dura)) * u
					for s in [-1, 1]:
						draw_circle(Vector2(0, s * d), 19 * m * u, Color.WHITE, true, -1, true); draw_circle(Vector2(0, s * d), 15 * m * u, tinta, true, -1, true); draw_circle(Vector2(0, s * d), 10 * m * u, cor, true, -1, true)
			"raiz":      # tirou a raiz: o risco do radical, de uma vez
				var pts: Array[Vector2] = [Vector2(-84, -6), Vector2(-56, 40), Vector2(-20, -62), Vector2(96, -62)]; var k := _ate(0.0, 0.2) * 3.0
				for i in 3:
					var q := clampf(k - i, 0.0, 1.0)
					if q > 0.0: _traco(pts[i] * u, pts[i].lerp(pts[i + 1], q) * u, 9.0 * u)
			"igual":     # reconheceu: duas barras que se fecham
				var m := _mola(0.0, 0.2); var d := (60 - 44 * m) * u
				_traco(Vector2(-70, -d) * u, Vector2(70, -d) * u, 11.0 * u); _traco(Vector2(-70, d) * u, Vector2(70, d) * u, 11.0 * u)
			"sobe":      # cresceu: três divisas subindo
				for i in 3:
					var m := _mola(i * 0.08)
					if m <= 0.0: continue
					var y := (40 - i * 44 - 30 * _ate(0.1, dura)) * u; var w := (40 - i * 6) * m * u
					_traco(Vector2(-w, y + w * 0.6), Vector2(0, y), 8.0 * u); _traco(Vector2(w, y + w * 0.6), Vector2(0, y), 8.0 * u)
			"zero":      # zerou: um anel que fecha até não sobrar nada dentro
				var k := _ate(0.0, dura * 0.7); var r := lerpf(110.0, 22.0, 1.0 - pow(1.0 - k, 3)) * u
				draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color.WHITE, 17 * u, true); draw_arc(Vector2.ZERO, r, 0, TAU, 48, tinta, 11 * u, true); draw_arc(Vector2.ZERO, r, 0, TAU, 48, cor, 5 * u, true)
			_:           # pancada: a estrela de papel
				var m := _mola(0.0, 0.14); var pts := PackedVector2Array()
				for i in 16: pts.append(Vector2.from_angle(_s + i * TAU / 16.0) * (62.0 if i % 2 == 0 else 30.0) * m * u * (1.0 + 0.12 * sin(i * 2.1)))
				_forma(pts)
				var n := PackedVector2Array(); for i in 16: n.append(Vector2.from_angle(_s + i * TAU / 16.0) * (30.0 if i % 2 == 0 else 15.0) * m * u)
				draw_colored_polygon(n, Color.WHITE)
				_lascas(3, 150.0)

class Tira extends Control:
	var nome := ""; var cor := Color.WHITE; var tinta := Color.BLACK; var t := -0.45 ## espera a tela da luta acabar de abrir
	const DURA := 0.95
	func _process(d: float) -> void:
		t += d
		if t >= DURA: queue_free(); return
		queue_redraw()
	func _draw() -> void:
		if t < 0.0: return
		# entra com mola pela esquerda, para, e sai seco pela direita
		var k := clampf(t / 0.22, 0.0, 1.0); var entra := 1.0 + 2.70158 * pow(k - 1.0, 3) + 1.70158 * pow(k - 1.0, 2)
		var sai := clampf((t - 0.8) / 0.15, 0.0, 1.0)
		var x := -size.x * (1.0 - entra) + size.x * 1.1 * sai * sai
		var y := size.y * 0.585; var h := size.y * 0.058
		var pts := PackedVector2Array(); var n := 26
		for i in n + 1: pts.append(Vector2(x - 40 + (size.x + 80) * i / n, y - h + (7.0 if i % 2 else -5.0) + sin(i * 2.3) * 4.0))
		for i in n + 1: pts.append(Vector2(x - 40 + (size.x + 80) * (n - i) / n, y + h + (-6.0 if i % 2 else 6.0) + sin(i * 1.7) * 4.0))
		var s := PackedVector2Array(); for q in pts: s.append(q + Vector2(0, 9))
		draw_colored_polygon(s, Color(tinta, 0.35)); draw_colored_polygon(pts, cor)
		var b := pts.duplicate(); b.append(pts[0]); draw_polyline(b, tinta, 5.0, true)
		var f := Estilo.titulo(); var tam := int(h * 1.25); var w := f.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
		var o := Vector2(x + (size.x - w) * 0.5, y + tam * 0.36)
		draw_string_outline(f, o, nome, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 14, tinta); draw_string(f, o, nome, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color.WHITE)


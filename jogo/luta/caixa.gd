class_name Caixa
extends Control
## Desenha os Golpes e entrega a eles as teclas. Setas mexem, Z dá um pulo que atravessa.

signal fim
var g: Golpes
var p: Dictionary
var quem: Dictionary ## aparência de quem está desviando
var no_vidro := {} ## quem aparece do outro lado do espelho
var robo := false
var piloto := Callable() ## quem desvia nos testes: recebe os Golpes, devolve [direção, pular]
var ensina := false
var ajuda := 0 ## quantas vezes a Una segura o tempo nesta rodada
var una_cara := {} ## a aparência dela, quando ela pode falar e segurar o tempo
var casa: Principal
var dela: TempoDela
var _tecla: Tecla
var _abraco: Pessoa
var _apertou := false
var _veu := 0.0 ## escurece em volta quando o tempo para
var _luz := Vector2.ZERO
var _pessoa: Pessoa
var _caido: Pessoa ## quem está no chão, esperando alguém parar ao lado
var caido := {} ## a aparência dele
var _vidro: Pessoa ## o seu reflexo, quando a caixa tem espelho
var _abre := 0.0
var _parando := false
var _reage := 0.0
var _ordem := [Vector2.ZERO, false]
var _faiscas: Array[Dictionary] = []
var una := 0 ## 0 = não há Una aí dentro, 1 = grita e você não entende, 2 = você ouve
var dentro := Dentro.new() ## o pedaço igual, a grade de dois furos, a voz da Una

func _ready() -> void:
	custom_minimum_size = Golpes.TAM; size = Golpes.TAM; pivot_offset = size / 2; mouse_filter = MOUSE_FILTER_IGNORE
	_pessoa = Pessoa.criar(quem, p, 58); _pessoa.sombra = false; add_child(_pessoa); _pessoa.z_index = 1
	if g.caido != null: _caido = Pessoa.criar(caido, p, 58); _caido.sombra = false; _caido.humor = "dorme"; _caido.modulate.a = 0; add_child(_caido)
	if g.espelhada: _vidro = Pessoa.criar(no_vidro if not no_vidro.is_empty() else quem, p, 58); _vidro.sombra = false; add_child(_vidro); _vidro.z_index = 1
	dela = TempoDela.new(g, ensina and not robo, 0 if robo else ajuda)
	dela.vidro = g.espelhada and not robo and casa != null and not casa.m.v("sabeVidro"); _luz = g.eu
	dela.fecha = not robo and casa != null and not casa.m.v("sabeFecha")
	if ajuda and not una_cara.is_empty(): _abraco = Pessoa.criar(una_cara, p, 58); _abraco.sombra = false; _abraco.modulate = Color(0.75, 0.9, 1.0, 0.0); add_child(_abraco)
	dentro.c = self; add_child(dentro); add_child(GolpesSom.new(g))
	if g.fontes.all(func(f): return f.avesso): # quem está abaixo de zero vira a caixa junto
		rotation = PI; create_tween().tween_property(self, "rotation", 0.0, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	create_tween().tween_property(self, "_abre", 1.0, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Som.toque("encontro")

func _process(d: float) -> void:
	scale = Vector2(_abre, 0.25 + 0.75 * _abre)
	if not _parando:
		var mexe := Vector2.ZERO; var pula := false; var solta := false
		if not robo:
			mexe = Input.get_vector("esquerda", "direita", "cima", "baixo", 0.25)
			pula = _apertou or Input.is_action_just_pressed("confirmar") or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
			solta = Input.is_action_just_pressed("voltar") or Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE)
			if mexe == Vector2.ZERO and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): mexe = ((get_local_mouse_position() - g.eu) / 14.0).limit_length(1)
		elif piloto.is_valid():
			_reage += d
			if _reage > 0.12: _reage = 0.0; _ordem = piloto.call(g)
			mexe = _ordem[0]; pula = _ordem[1]; solta = _ordem.size() > 2 and _ordem[2]
		_apertou = false
		var anda := dela.ritmo(d, mexe, pula)
		if mexe == Vector2.ZERO: mexe = dela.empurra
		if pula and not robo and g.recarga > 0 and g.recarga < 0.14: _apertou = true # apertou um tiquinho antes: vale assim que der
		_mostrar_tempo(d)
		if anda > 0: dentro.ouvir(minf(d, 0.04) * anda, mexe)
		for ev in g.passo(minf(d, 0.04) * anda, mexe, pula, solta) if anda > 0 else []:
			match ev[0]:
				"acerto": Som.toque("dano"); Controle.vibrar(0.4, 0.9, 0.22); _tranco(); _sacode(); _estoura(g.eu, Estilo.CORAL, 14)
				"gota": Som.toque("pega"); _estoura(g.eu, Color("#2456c9"), 10)
				"ergueu": Som.toque("respira"); _estoura(_caido.position - Vector2(0, 27), Estilo.VERDE, 18)
				"conta": Som.toque("carimbo", 0.8 if g.duo.sinal == "+" else 1.3); _sacode(); _estoura(ev[1], Color(p.cor2), 16)
				"pulo": Som.toque("lanca")
				"varreu": Som.toque("passa", 1.3); dentro.bateu(Corpo.VASSOURA)
				"palma": Som.toque("nota", 1.5, 0.8); dentro.bateu(Corpo.PALMA)
				"igual": Som.toque("igualou"); dentro.guardou(); _estoura(g.eu, Estilo.SOL, 18)
				"solta": Som.toque("rasga", 1.5, 0.6)
				"junta": Som.toque("soma1", 1.4, 0.6)
		if g.acabou(): _fechar()
	for q in _faiscas: q.p += q.v * d; q.t += d
	_faiscas = _faiscas.filter(func(q): return q.t < 0.45)
	_pessoa.position = g.eu + Vector2(0, 27); _pessoa.olhar = g.olhar; _pessoa.andando = g.olhar != Vector2.ZERO
	_pessoa.modulate.a = 0.35 if g.pulo > 0 or g.intocavel > 0 and fmod(g.tempo, 0.16) < 0.08 else 1.0
	_pessoa.visible = g.abertura < 6
	if _vidro != null:
		_vidro.position = g.reflexo() + Vector2(0, 27); _vidro.olhar = g.olhar * Vector2(-1, 1); _vidro.andando = _pessoa.andando; _vidro.modulate.a = _pessoa.modulate.a * 0.8
	if _caido != null:
		var f: float = g.caido.folego if g.caido != null else 1.0 # não há barra: ele vai ficando de pé
		var o: Vector2 = g.caido.p if g.caido != null else _caido.position - Vector2(0, 27)
		_caido.position = o + Vector2(0, 27); _caido.rotation = lerpf(-PI / 2, 0.0, ease(f, 0.7)); _caido.modulate.a = clampf((g.tempo - 0.4) * 3, 0, 1); _caido.humor = "dorme" if f < 0.5 else ""
	queue_redraw()

## Quando o tempo para, a tecla que o solta aparece em cima de você; quando é a Una quem segura, ela aparece atrás.
func _mostrar_tempo(d: float) -> void:
	_veu = move_toward(_veu, 1.0 if dela.pede != "" else 0.6 if dela.segurando > 0 else 0.0, d * 7)
	if dela.pede != "" and _tecla == null:
		_tecla = Tecla.criar(dela.pede); _tecla.botao = MOUSE_BUTTON_LEFT if dela.pede == "andar" else MOUSE_BUTTON_RIGHT
		_tecla.lado = dela.saida if dela.pede == "andar" else Vector2.ZERO; add_child(_tecla); Som.toque("avisa", 0.7, 0.6)
	if dela.pede == "" and _tecla != null: _tecla.some = true; _tecla = null
	if dela.pede != "": _luz = dela.onde
	elif _veu <= 0 or dela.segurando > 0: _luz = g.eu
	if _tecla != null: _tecla.position = Vector2(clampf(g.eu.x, 60, size.x - 60), g.eu.y - (74 if dela.pede == "andar" else 58) if g.eu.y > 110 else g.eu.y + 66)
	if _abraco != null:
		_abraco.modulate.a = move_toward(_abraco.modulate.a, 0.85 if dela.segurando > 0 else 0.0, d * 9)
		_abraco.position = g.eu + Vector2(-32 if g.olhar.x >= 0 else 32, 25); _abraco.olhar = g.olhar
## Tudo escurece menos uma roda em volta de quem vai apanhar.
func _escurecer() -> void:
	for i in 40:
		var a := Vector2.from_angle(TAU * i / 40); var b := Vector2.from_angle(TAU * (i + 1) / 40)
		var q := PackedVector2Array([_luz + a * 62, _luz + b * 62, _luz + b * 900, _luz + a * 900])
		for r in Geometry2D.intersect_polygons(q, PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)])): draw_colored_polygon(r, Color(Estilo.TINTA, 0.42 * _veu))

func _fechar() -> void:
	_parando = true
	if g.ileso(): Som.toque("nivel")
	await get_tree().create_timer(0.25).timeout
	var t := create_tween(); t.tween_property(self, "_abre", 0.0, 0.18); await t.finished
	fim.emit()

func _tranco() -> void: if casa != null and not robo: casa.golpe_seco(0.07)
func _sacode() -> void:
	var o := position; var t := create_tween()
	for i in 5: t.tween_property(self, "position", o + Vector2(randf_range(-12, 12), randf_range(-9, 9)), 0.03)
	t.tween_property(self, "position", o, 0.03)
func _estoura(o: Vector2, cor: Color, n: int) -> void:
	for i in n: _faiscas.append({ "p": o, "v": Vector2.from_angle(randf() * TAU) * randf_range(60, 260), "t": 0.0, "cor": cor })

func _draw() -> void:
	var ink := Color(Estilo.TINTA); var q := Rect2(Vector2.ZERO, size)
	draw_rect(q.grow(11).grow_individual(0, 0, 6, 6), Color(ink, 0.35)); draw_rect(q.grow(9), ink); draw_rect(q, Color("#fdfaf0") if not dentro.avesso() else Color("#dfe3f6"))
	for x in range(32, int(size.x), 32): draw_line(Vector2(x, 0), Vector2(x, size.y), Color("#dfe6f7"), 2)
	for y in range(30, int(size.y), 32): draw_line(Vector2(0, y), Vector2(size.x, y), Color("#dfe6f7"), 2)
	if g.espelhada: draw_rect(Rect2(size.x / 2, 0, size.x / 2, size.y), Color("#bfe9fb", 0.45)); draw_line(Vector2(size.x / 2, 0), Vector2(size.x / 2, size.y), ink, 5); draw_line(Vector2(size.x / 2, 0), Vector2(size.x / 2, size.y), Color.WHITE, 2)
	if not g.tabela.is_empty(): _tabela(ink)
	else:
		for c in g.casas: # as fatias do Dez Por Cento
			if c.avisa > 0: draw_rect(c.q, Color(Estilo.CORAL, 0.16 + 0.12 * sin(g.tempo * 20))); draw_line(c.q.position, c.q.position + Vector2(0, c.q.size.y), Color(ink, 0.3), 3)
			else: draw_rect(c.q, ink); draw_rect(c.q.grow(-5), Color(p.cor1)); _escrito("%", c.q.get_center(), 34, Color.WHITE, 0)
	if g.gelo():
		draw_rect(q, Color("#c9ecfb", 0.75))
		for i in 9: var o := Vector2(fposmod(i * 163.0, size.x - 60) + 10, fposmod(i * 89.0, size.y - 50) + 34); draw_line(o, o + Vector2(38, -24), Color(Color.WHITE, 0.9), 5, true)
	if g.moldura != "": _moldura(ink)
	for l in g.linhas: _linha(l, ink)
	for a in g.aneis:
		draw_arc(a.p, a.r, a.buraco + a.abre, a.buraco + TAU - a.abre, 48, ink, 15, true); draw_arc(a.p, a.r, a.buraco + a.abre, a.buraco + TAU - a.abre, 48, Color(p.cor2), 7, true)
	for b in g.balas: _bala(b, ink)
	if g.gota != null and g.tempo > g.gota.em and (g.gota.vida > 0.7 or fmod(g.tempo, 0.16) < 0.08):
		var o: Vector2 = g.gota.p + Vector2(0, sin(g.tempo * 5) * 3)
		draw_circle(o, 15, Color("#2456c9", 0.18), true, -1, true); draw_colored_polygon(PackedVector2Array([o + Vector2(0, -17), o + Vector2(8, 0), o + Vector2(-8, 0)]), Color("#2456c9")); draw_circle(o + Vector2(0, 3), 9, Color("#2456c9"), true, -1, true); draw_circle(o + Vector2(-3, 1), 2.4, Color.WHITE, true, -1, true)
	for f in _faiscas: draw_circle(f.p, 5.0 * (1 - f.t / 0.45), f.cor, true, -1, true)
	for o in g.corpos(): draw_circle(o, 4.5, Color.WHITE, true, -1, true); draw_circle(o, 3, Estilo.CORAL, true, -1, true)
	if _veu > 0: _escurecer()
	# quanto falta
	draw_rect(Rect2(0, size.y - 5, size.x * clampf(1 - g.tempo / (g.dura + g.espera), 0, 1), 5), Color(p.cor1))
	if dela.pede != "" and una != 1 and not una_cara.is_empty(): _escrito("Sai daí!" if dela.pede == "andar" else "Não tem buraco? Vai POR DENTRO!", Vector2(size.x / 2, -24), 26, Color.WHITE)

## O que sobrou da caixa: em volta, papel dobrado que não dá para pisar.
func _moldura(ink: Color) -> void:
	var c := g.campo; var escuro := ink.lightened(0.2)
	var fora := [Rect2(0, 0, c.position.x, size.y), Rect2(c.end.x, 0, size.x - c.end.x, size.y), Rect2(c.position.x, 0, c.size.x, c.position.y), Rect2(c.position.x, c.end.y, c.size.x, size.y - c.end.y)]
	for r in fora: draw_rect(r, escuro)
	if g.moldura == "cela": for r in fora.slice(0, 2): for x in range(22, int(size.x), 34): if r.has_point(Vector2(x, 1)) and r.has_point(Vector2(x + 8, 1)): draw_rect(Rect2(x, 0, 8, size.y), ink)
	draw_rect(c, ink, false, 8)
	if g.moldura == "laco": # o fio dela, dando a volta
		var fio := PackedVector2Array(); var cantos := [c.position, Vector2(c.end.x, c.position.y), c.end, Vector2(c.position.x, c.end.y)]
		for k in 4:
			var a: Vector2 = cantos[k]; var b: Vector2 = cantos[(k + 1) % 4]; var n := (b - a).normalized().orthogonal(); var q := int(a.distance_to(b) / 9)
			for x in q: fio.append(a.lerp(b, x / float(q)) + n * 3.5 * sin(x * 1.6 + g.tempo * 5))
		fio.append(fio[0]); draw_polyline(fio, ink, 9, true); draw_polyline(fio, Color("#ffd3e4"), 4.5, true)

func _escrito(t: String, o: Vector2, tam: int, cor: Color, borda := 10) -> void:
	var f: Font = Estilo.titulo(); var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	draw_string_outline(f, o + Vector2(-w / 2, tam * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, borda, Color(Estilo.TINTA)); draw_string(f, o + Vector2(-w / 2, tam * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)

## O chão numerado do crivo: acende o que vai cair, e cai.
func _tabela(ink: Color) -> void:
	var t := size / Vector2(Golpes.COLUNAS, Golpes.FILAS)
	for c in g.casas:
		if c.avisa > 0: draw_rect(c.q, Color(Estilo.CORAL, 0.2 + 0.16 * sin(g.tempo * 20)))
		else: draw_rect(c.q, ink); draw_rect(c.q.grow(-7), Color(ink).lightened(0.12))
	for i in range(1, Golpes.COLUNAS): draw_line(Vector2(i * t.x, 0), Vector2(i * t.x, size.y), Color(ink, 0.5), 3)
	for i in range(1, Golpes.FILAS): draw_line(Vector2(0, i * t.y), Vector2(size.x, i * t.y), Color(ink, 0.5), 3)
	for i in Golpes.COLUNAS * Golpes.FILAS:
		var o := Vector2(i % Golpes.COLUNAS + 0.5, i / Golpes.COLUNAS + 0.5) * t; var cai := false
		for c in g.casas: if c.avisa <= 0 and c.q.has_point(o): cai = true
		if not cai: _escrito(str(g.tabela.de + i), o, 24, Color(ink, 0.34), 0)
	if g.tabela.k: _escrito("CRIVO DO %d" % g.tabela.k, Vector2(size.x / 2, -22), 26, Estilo.SOL)

func _bala(b: Dictionary, ink: Color) -> void:
	match b.forma:
		"navalha":
			draw_set_transform(b.p, b.idade * 15.0 * signf(b.v.x))
			for k in [0.0, PI]:
				var d := Vector2.from_angle(k); var n := d.orthogonal()
				var q := PackedVector2Array([Vector2.ZERO - n * 5, d * 24 - n * 7, d * 21 + n * 4, n * 5])
				draw_colored_polygon(q, Color("#e6eefb")); q.append(q[0]); draw_polyline(q, ink, 4, true); draw_line(d * 4 + n * 1, d * 20 + n * 1, Color("#9fb0d4"), 2.4)
			draw_circle(Vector2.ZERO, 4.5, ink, true, -1, true); draw_set_transform(Vector2.ZERO)
		"tiro":
			var d: Vector2 = b.v.normalized(); draw_line(b.p - d * 26, b.p, Color(Estilo.CORAL, 0.45), 6, true); draw_line(b.p - d * 9, b.p + d * 5, ink, 14, true); draw_line(b.p - d * 7, b.p + d * 4, Color("#ffcf57"), 7, true)
		"carta":
			var gira: float = b.idade * 9.0 if b.has("mira") and not b.has("olha") else (b.olha if b.has("olha") else b.v).angle() + PI / 2
			draw_set_transform(b.p, gira); draw_rect(Rect2(-13, -19, 26, 38), ink); draw_rect(Rect2(-10, -16, 20, 32), Color.WHITE if not b.has("olha") or b.idade < b.get("mira", [0, 0, 0])[2] else Color("#fff0b8"))
			var c := Color("#e8213a") if b.naipe % 2 else ink
			for l in [["+", [[-5, 0, 5, 0], [0, -5, 0, 5]]], ["−", [[-6, 0, 6, 0]]], ["×", [[-4, -4, 4, 4], [-4, 4, 4, -4]]], ["=", [[-6, -3, 6, -3], [-6, 3, 6, 3]]]][b.naipe][1]: draw_line(Vector2(l[0], l[1]), Vector2(l[2], l[3]), c, 3.4, true)
			draw_set_transform(Vector2.ZERO)
		"boca": # um pedaço de número que abre e fecha
			var a: float = b.v.angle(); var ab := 0.32 + 0.3 * absf(sin(b.idade * 13)); var r: float = b.r + 3
			var q := PackedVector2Array([b.p])
			for i in 17: q.append(b.p + Vector2.from_angle(a + ab + (TAU - 2 * ab) * i / 16.0) * r)
			draw_colored_polygon(q, ink); q = PackedVector2Array([b.p - Vector2.from_angle(a) * 1.0])
			for i in 17: q.append(b.p + Vector2.from_angle(a + ab + 0.12 + (TAU - 2 * ab - 0.24) * i / 16.0) * (r - 4.5))
			draw_colored_polygon(q, Color.WHITE); draw_circle(b.p + Vector2.from_angle(a - 1.35) * r * 0.45, 2.6, ink, true, -1, true)
		"texto": _escrito(b.texto, b.p, 34, Color(p.cor1), 12)
		"conta": _escrito(b.texto, b.p, int(b.r * (2.3 if b.texto.length() < 3 else 1.75) * (1 + 0.35 * maxf(0, 1 - b.idade / 0.15))), Color(p.cor1) if b.r > 15 else Estilo.CORAL, 13)
		"gancho":
			draw_set_transform(b.p, b.v.angle() - PI / 2, Vector2(b.lado, 1))
			draw_line(Vector2(0, -30), Vector2(0, 2), ink, 9, true); draw_arc(Vector2(-9, 2), 9, 0, PI, 12, ink, 9, true); draw_line(Vector2(0, -30), Vector2(0, 2), Color("#c9d2e6"), 4, true); draw_arc(Vector2(-9, 2), 9, 0, PI, 12, Color("#c9d2e6"), 4, true)
			draw_colored_polygon(PackedVector2Array([Vector2(-18, -7), Vector2(-23, 4), Vector2(-13, 4)]), ink); draw_set_transform(Vector2.ZERO)
		"codigo":
			var c := Rect2(b.p - b.caixa / 2, b.caixa).intersection(Rect2(Vector2.ZERO, size))
			if c.has_area(): draw_rect(c.grow(2), Color.WHITE); draw_rect(c, ink)
		"virgula":
			var o: Vector2 = b.p; var s := signf(b.v.x) if absf(b.v.x) > 4 else 1.0
			for q in [[ink, 4.0], [Estilo.SOL, 0.0]]:
				draw_circle(o, b.r + q[1] - 2, q[0], true, -1, true); draw_colored_polygon(PackedVector2Array([o + Vector2(b.r - 1 + q[1], 0), o + Vector2(-s * 4 - q[1], b.r * 2.0 + q[1]), o + Vector2(-b.r * 0.4, b.r * 0.4)]), q[0])
		"neve":
			draw_circle(b.p, b.r + 3, ink, true, -1, true); draw_circle(b.p, b.r - 1, Color("#f3f8ff"), true, -1, true)
			for k in 3: var o: Vector2 = Vector2.from_angle(b.idade * 4.0 * signf(b.v.x) + TAU * k / 3.0) * b.r * 0.55; draw_circle(b.p + o, b.r * 0.16, Color("#bcd0ee"), true, -1, true)
		"floco":
			for k in 3: var o: Vector2 = Vector2.from_angle(b.idade * 2.0 + PI * k / 3.0) * 8; draw_line(b.p - o, b.p + o, ink, 5, true); draw_line(b.p - o, b.p + o, Color.WHITE, 2, true)
		"sombra":
			var k := clampf(float(b.idade) / 0.36, 0, 1); draw_circle(b.p, b.r + 2, Color(ink, 0.35 + 0.65 * k), true, -1, true); draw_circle(b.p, b.r - 3, Color(Color("#8f86b8"), k), true, -1, true)
			if b.has("mira"): draw_arc(b.p, b.r + 9 - 6 * k, 0, TAU, 20, Color(Estilo.CORAL, 0.8), 2.5, true)
		"lancamento":
			var c := Rect2(b.p - b.caixa / 2, b.caixa)
			if Rect2(Vector2.ZERO, size).encloses(c): draw_rect(c.grow(3), ink); draw_rect(c, Color("#fffdf2")); _escrito(b.texto, b.p, 17, Color("#e8213a"), 0)
		"perola":
			draw_circle(b.p, b.r + 2.5, ink, true, -1, true); draw_circle(b.p, b.r - 1.5, Color("#fff6ec"), true, -1, true); draw_circle(b.p + Vector2(-2.5, -2.5), b.r * 0.28, Color.WHITE, true, -1, true)
		"barra":
			var c := Rect2(b.p - b.caixa / 2, b.caixa).intersection(Rect2(Vector2.ZERO, size))
			if c.has_area(): draw_rect(c.grow(3.5), ink); draw_rect(c, Color(p.cor2) if not b.has("larga") else Color("#f3e3b3"))
			if c.has_area() and b.has("larga"): # a trena, com os risquinhos na beirada
				var x: float = c.end.x if b.p.x < size.x / 2 else c.position.x; var s := -1 if b.p.x < size.x / 2 else 1
				for i in range(6, int(size.y), 12): draw_line(Vector2(x, i), Vector2(x + s * minf(c.size.x, 30 if i % 60 == 6 else 15), i), ink, 3)
		"dado":
			draw_set_transform(b.p, b.idade * signf(b.v.x) * 4.0 * 18.0 / b.r, Vector2.ONE * b.r / 18.0)
			draw_rect(Rect2(-18, -18, 36, 36), ink); draw_rect(Rect2(-14, -14, 28, 28), Color.WHITE)
			for o in [[], [[0, 0]], [[-1, -1], [1, 1]], [[-1, -1], [0, 0], [1, 1]], [[-1, -1], [1, 1], [-1, 1], [1, -1]], [[-1, -1], [1, 1], [-1, 1], [1, -1], [0, 0]], [[-1, -1], [1, 1], [-1, 1], [1, -1], [-1, 0], [1, 0]]][b.face]:
				draw_circle(Vector2(o[0], o[1]) * 7.5, 3.2, Color("#e8213a"), true, -1, true)
			draw_set_transform(Vector2.ZERO)
		"bola":
			draw_circle(b.p, b.r + 2, ink, true, -1, true); draw_circle(b.p, b.r - 2.5, Color(p.cor3), true, -1, true)
			_escrito(N.texto(b.metade), b.p, int(clampf(b.r * 0.95, 13, 34)) if N.inteiro(b.metade) else 12, Color.WHITE, 7)
		"caco":
			draw_set_transform(b.p, b.idade * b.gira); var q := PackedVector2Array([Vector2(-8, -17), Vector2(9, -9), Vector2(4, 17), Vector2(-10, 6)])
			draw_colored_polygon(q, Color("#d5f1fb")); q.append(q[0]); draw_polyline(q, ink, 4, true); draw_line(Vector2(-3, -8), Vector2(2, 4), Color.WHITE, 3, true); draw_set_transform(Vector2.ZERO)
		"sino":
			var q: Array = b.pendulo; var de: Vector2 = q[0] if not b.has("avesso") else Vector2(q[0].x, size.y - q[0].y); de = de.lerp(b.p, clampf((-de.y if de.y < 0 else de.y - size.y) / maxf(1, absf(b.p.y - de.y)), 0, 1))
			draw_line(de, b.p, ink, 9, true); draw_line(de, b.p, Color(p.cor2), 4, true)
			draw_circle(b.p, b.r + 3, ink, true, -1, true); draw_circle(b.p, b.r - 2, Color(p.cor2), true, -1, true); draw_circle(b.p - Vector2(b.r, b.r) * 0.3, b.r * 0.22, Color.WHITE, true, -1, true)
		"coracao":
			var r: float = b.r
			for k in [[r + 3.5, ink], [r - 1.5, Color("#e8213a")]]:
				var t: float = k[0]
				for s in [-1, 1]: draw_circle(b.p + Vector2(s * r * 0.48, -r * 0.3), t * 0.6, k[1], true, -1, true)
				draw_colored_polygon(PackedVector2Array([b.p + Vector2(-t * 1.02, 0), b.p + Vector2(t * 1.02, 0), b.p + Vector2(0, t * 1.12)]), k[1])
			draw_circle(b.p + Vector2(-r * 0.55, -r * 0.45), 2.6, Color.WHITE, true, -1, true)
		"ficha":
			draw_circle(b.p, b.r + 2.5, ink, true, -1, true); draw_circle(b.p, b.r - 1, Color("#e8213a") if b.cor else Color.WHITE, true, -1, true); draw_arc(b.p, b.r * 0.5, 0, TAU, 16, Color.WHITE if b.cor else ink, 2, true)
		"papel":
			draw_set_transform(b.p, sin(b.idade * 2.6 + b.balanca) * 0.35, Vector2.ONE * b.r / 14.0); draw_rect(Rect2(-14, -18, 28, 36), ink); draw_rect(Rect2(-11, -15, 22, 30), Color.WHITE)
			for i in 3: draw_line(Vector2(-7, -9 + i * 6), Vector2(7 - i * 3, -9 + i * 6), Color("#9aa5c8"), 2)
			draw_circle(Vector2(5, 9), 4, Color("#e8213a"), true, -1, true); draw_set_transform(Vector2.ZERO)
		"chaves":
			draw_set_transform(b.p, b.idade * 5.0 * signf(b.v.x)); draw_arc(Vector2.ZERO, 11, 0, TAU, 24, ink, 9, true); draw_arc(Vector2.ZERO, 11, 0, TAU, 24, Color("#a9b6d6"), 4, true)
			for i in 3: var d := Vector2.from_angle(TAU * i / 3.0); draw_line(d * 11, d * 27, ink, 9); draw_line(d * 12, d * 25, Color(p.cor2), 4); draw_line(d * 23, d * 23 + d.orthogonal() * 7, ink, 5)
			draw_set_transform(Vector2.ZERO)
		_: draw_circle(b.p, b.r, ink, true, -1, true)

func _linha(l: Dictionary, ink: Color) -> void:
	var avisa: bool = l.avisa > 0
	match l.forma:
		"regua":
			var dir: Vector2 = (l.b - l.a).normalized(); var n: Vector2 = dir.orthogonal() * l.larg / 2; var tam: float = l.a.distance_to(l.b)
			if avisa:
				draw_colored_polygon(PackedVector2Array([l.a + n, l.b + n, l.b - n, l.a - n]), Color(Estilo.CORAL, 0.12 + 0.12 * sin(g.tempo * 22)))
				for i in range(0, int(tam), 26): draw_line(l.a + dir * i, l.a + dir * (i + 13), Estilo.CORAL, 4)
			else:
				var k := clampf((0.2 - l.ativa) / 0.06, 0, 1); var b: Vector2 = l.a.lerp(l.b, k)
				draw_colored_polygon(PackedVector2Array([l.a + n * 1.12, b + n * 1.12, b - n * 1.12, l.a - n * 1.12]), ink)
				if k > 0.05: draw_colored_polygon(PackedVector2Array([l.a + n * 0.9, b + n * 0.9, b - n * 0.9, l.a - n * 0.9]), Color("#ffd97a"))
				for i in range(10, int(tam * k), 16): draw_line(l.a + dir * i + n * 0.9, l.a + dir * i + n * (0.1 if i % 80 == 10 else 0.5), ink, 3)
		"flecha":
			var dir: Vector2 = (l.b - l.a).normalized(); var n := dir.orthogonal()
			if avisa: draw_dashed_line(l.a, l.b, Color(Estilo.CORAL, 0.6 + 0.3 * sin(g.tempo * 22)), 4, 12)
			else:
				var o: Vector2 = l.a.lerp(l.b, clampf((0.22 - l.ativa) / 0.2, 0, 1)); var de := o - dir * 220
				draw_line(de, o, ink, 11); draw_line(de, o, Color("#ff7aa8"), 5)
				draw_colored_polygon(PackedVector2Array([o + dir * 26, o + n * 17, o - n * 17]), ink); draw_circle(o + n * 7 - dir * 3, 10, ink, true, -1, true); draw_circle(o - n * 7 - dir * 3, 10, ink, true, -1, true)
				draw_colored_polygon(PackedVector2Array([o + dir * 19, o + n * 12, o - n * 12]), Color("#e8213a")); draw_circle(o + n * 6 - dir * 2, 7, Color("#e8213a"), true, -1, true); draw_circle(o - n * 6 - dir * 2, 7, Color("#e8213a"), true, -1, true)
		"pingente":
			var n := Vector2(l.larg / 2, 0)
			if avisa:
				draw_colored_polygon(PackedVector2Array([l.a - n, l.a + n, l.b + n, l.b - n]), Color(Color("#9ad4ff"), 0.10 + 0.08 * sin(g.tempo * 18)))
				var k := clampf(1.0 - float(l.avisa) / 0.6, 0.15, 1.0); var ponta: Vector2 = l.a.lerp(l.b, 0.16 * k)
				draw_colored_polygon(PackedVector2Array([l.a - n * 0.8, l.a + n * 0.8, ponta]), ink); draw_colored_polygon(PackedVector2Array([l.a - n * 0.6, l.a + n * 0.6, l.a.lerp(ponta, 0.82)]), Color("#d5f1fb"))
			else:
				var k := clampf((0.2 - float(l.ativa)) / 0.07, 0, 1); var ponta: Vector2 = l.a.lerp(l.b, k); var topo: Vector2 = l.a.lerp(l.b, maxf(0, k - 0.5))
				draw_colored_polygon(PackedVector2Array([topo - n, topo + n, ponta]), ink); draw_colored_polygon(PackedVector2Array([topo - n * 0.8, topo + n * 0.8, topo.lerp(ponta, 0.9)]), Color("#d5f1fb"))
		"martelo":
			var r: float = l.larg / 2
			if avisa:
				var k: float = 1.0 - l.avisa / 0.7; draw_circle(l.a, r * (0.35 + 0.65 * k), Color(ink, 0.18 + 0.2 * k), true, -1, true); draw_arc(l.a, r, 0, TAU, 32, Estilo.CORAL, 4, true)
			else:
				var o: Vector2 = l.a + Vector2(0, maxf(0.0, (l.ativa - 0.14) / 0.06) * -220)
				draw_line(o + Vector2(0, -260), o + Vector2(0, -r * 0.5), ink, 16); draw_line(o + Vector2(0, -260), o + Vector2(0, -r * 0.5), Color("#b9793c"), 8)
				var q := Rect2(o + Vector2(-r, -r * 0.62), Vector2(r * 2, r * 1.1)); draw_rect(q.grow(4), ink); draw_rect(q, Color("#8a5a2b")); draw_rect(Rect2(q.position + Vector2(0, q.size.y * 0.7), Vector2(q.size.x, q.size.y * 0.3)), Color("#f2b632"))
		"roleta":
			var r: float = l.larg / 2
			if avisa: draw_circle(l.a, r, Color(Estilo.CORAL, 0.16), true, -1, true); draw_arc(l.a, r * (1 + l.avisa * 0.6), 0, TAU, 32, Estilo.CORAL, 4, true)
			else:
				draw_circle(l.a, r + 3, ink, true, -1, true)
				for i in 8: var a := g.tempo * 5 + i * PI / 4; draw_colored_polygon(PackedVector2Array([l.a, l.a + Vector2.from_angle(a) * r, l.a + Vector2.from_angle(a + PI / 8) * r * 1.02, l.a + Vector2.from_angle(a + PI / 4) * r]), Color("#e8213a") if i % 2 else Color.WHITE)
				draw_circle(l.a, 9, ink, true, -1, true); draw_circle(l.a, 5, Color(p.cor2), true, -1, true)
		"ombro":
			var y: float = l.a.y; var h: float = l.larg + 16
			if avisa:
				draw_rect(Rect2(0, y - h / 2, size.x, h), Color(Estilo.CORAL, 0.12 + 0.08 * sin(g.tempo * 20)))
				for i in 4: var x: float = size.x / 2 + l.lado * (i * 34 - 50 + fmod(g.tempo * 90, 34)); draw_polyline(PackedVector2Array([Vector2(x - l.lado * 14, y - 22), Vector2(x, y), Vector2(x - l.lado * 14, y + 22)]), Color(Estilo.CORAL, 0.8), 7, true)
			else:
				var k := clampf((l.inteira - l.ativa) / 0.13, 0, 1); var frente: float = lerpf(0, size.x, k) if l.lado > 0 else lerpf(size.x, 0, k)
				var r := Rect2(minf(frente, 0.0 if l.lado > 0 else size.x), y - h / 2, absf(frente - (0.0 if l.lado > 0 else size.x)), h)
				draw_rect(r.grow(3), ink); draw_rect(r.grow(-3), Color(p.cor1)); draw_circle(Vector2(clampf(frente - l.lado * 40, 30, size.x - 30), y), h * 0.26, ink, true, -1, true); draw_circle(Vector2(clampf(frente - l.lado * 40, 30, size.x - 30), y), h * 0.26 - 5, Color("#ffd9b8"), true, -1, true)
		"mira": draw_dashed_line(l.a, l.b, Color(Estilo.CORAL, 0.55 + 0.3 * sin(g.tempo * 24)), 3, 9)
		"risco":
			if avisa: draw_dashed_line(l.a, l.b, Color(Estilo.CORAL, 0.55 + 0.3 * sin(g.tempo * 22)), 4, 11)
			else:
				var k := clampf((0.16 - l.ativa) / 0.05, 0, 1); var m: Vector2 = (l.a + l.b) / 2; var e: Vector2 = l.a.lerp(l.b, k)
				draw_line(l.a, e, ink, 20); draw_line(l.a, e, Color("#e8213a"), 11); draw_line(l.a, e + (m - e) * 0.1, Color.WHITE, 2.6)
		"punho":
			var r: float = l.larg / 2
			if avisa:
				var k: float = 1.0 - l.avisa / 0.8; draw_circle(l.a, r * (0.35 + 0.65 * k), Color(ink, 0.18 + 0.2 * k), true, -1, true); draw_arc(l.a, r, 0, TAU, 32, Estilo.CORAL, 4, true)
			else:
				var y := maxf(0.0, (l.ativa - 0.16) / 0.08) * -240; var o: Vector2 = l.a + Vector2(0, y)
				draw_line(o + Vector2(0, -300), o, ink, 58); draw_line(o + Vector2(0, -300), o, Color(p.cor3), 46); draw_circle(o, r + 3, ink, true, -1, true); draw_circle(o, r - 4, Color("#ffd9b8"), true, -1, true)
				for i in 4: draw_line(o + Vector2(-30 + i * 20, 12), o + Vector2(-30 + i * 20, 36), ink, 5, true)
		"costura":
			var dir: Vector2 = (l.b - l.a).normalized(); var n := dir.orthogonal()
			if avisa: draw_dashed_line(l.a, l.b, Color(Estilo.CORAL, 0.55 + 0.3 * sin(g.tempo * 22)), 4, 11)
			else:
				var foi: float = l.inteira - l.ativa; var k := clampf(foi / 0.12, 0, 1); var o: Vector2 = l.a.lerp(l.b, k); var some := clampf(l.ativa / 0.35, 0, 1)
				draw_line(l.a, o, Color(ink, some), 10, true); draw_line(l.a, o, Color(Color(p.cor1), some), 5, true)
				if foi < 0.3: draw_colored_polygon(PackedVector2Array([o + dir * 40, o - dir * 60 + n * 7, o - dir * 60 - n * 7]), ink); draw_colored_polygon(PackedVector2Array([o + dir * 30, o - dir * 56 + n * 4, o - dir * 56 - n * 4]), Color("#e6eefb"))
		"ponteiro":
			if avisa: draw_dashed_line(l.a, l.b, Color(Estilo.CORAL, 0.6 + 0.3 * sin(g.tempo * 22)), 5, 14)
			else: draw_line(l.a, l.b, ink, l.larg + 6, true); draw_line(l.a, l.b, Color(p.cor1), l.larg - 2, true)
			draw_circle(l.a, 15, ink, true, -1, true); draw_circle(l.a, 7, Color(p.cor2), true, -1, true)
		"carimbo":
			var r: float = l.larg / 2
			if avisa: draw_circle(l.a, r, Color(Estilo.CORAL, 0.14), true, -1, true); draw_arc(l.a, r, 0, TAU, 32, Estilo.CORAL, 4, true); draw_arc(l.a, r * (1 + l.avisa * (0.12 if r > 60 else 1.0)), 0, TAU, 32, Color(Estilo.CORAL, 0.5), 3, true)
			else: draw_circle(l.a, r + 3, Color("#e8213a"), true, -1, true); draw_circle(l.a, r - 5, Color("#fdfaf0"), true, -1, true); _escrito("NÃO", l.a, 24, Color("#e8213a"), 0)

class_name Palco
extends Node2D
## O mapa andável: chão, coisas em ordem de profundidade, você, quem vem atrás e a câmera.

const T := 64.0
const PE := Vector2(32, 52) ## onde ficam os pés dentro de uma casa
const VEL := 235.0
const CORRE := 1.6
const ARRANCA := 0.06 ## segundos até a velocidade cheia
const FREIA := 0.08
const GUARDA := 0.2 ## apertou Z um pouco antes de chegar perto: ainda vale
const ALCANCE := 86.0 ## a que distância dá para falar com quem não está bem na sua frente

var m: Mundo
var p: Dictionary
var chao := Chao.new()
var pedras := PatioChao.new() ## as cem casas do Pátio
var pilha := Node2D.new()
var camera := Camera2D.new()
var desvio := Vector2.ZERO ## quanto a câmera olha para fora de você, nas cenas
var danca := false
var balao := Balao.new()
var clarao := ClaraoNo.new() ## a nevasca: tudo branco, menos as sombras
var vida := Vida.new() ## o que se mexe sozinho: vento, fumaça, passarinho, o ar da região (cena/vida.gd)
var mao := MaoNo.new() ## a mão esquerda: o selo ao lado do balão e a mão que vai e volta
var viola := ViolaNo.new() ## a viola do Cinco: ele parado tocando, os números que sobem, o selo do estalo
var jeito := JeitoNo.new() ## a Meia na fresta, a pilha que cai perto do Treze, a ronda que tropeça
var eu: Pessoa
var vidro: Pessoa ## o reflexo que anda do outro lado do espelho
var atras: Array[Pessoa] = []
var rastro: Array[Vector2] = []
var nos := {} ## índice da coisa → nó
var rota: Array[Vector2i] = []
var alvo = null ## coisa para mexer ao fim da rota
var travado := false
var corre_sempre := false
var poeira := Poeira.new()
var ensino := Ensino.new()
var deitado: Deitado
var _na_cama := Vector2.ZERO ## onde a câmera fica enquanto você dorme
func deitar(cama: String) -> void: _na_cama = eu.position + Vector2(0, -24); deitado = Deitado.criar(self, cama)
var pegadas := Pegadas.new()
var rastro_ := Rastro.new() ## o medo de quem está sendo perseguido
var zoom_base := 1.0
var na_mao = null ## com o que Z mexe agora
var _v := Vector2.ZERO ## a sua velocidade, com arranque e freio
var _frente := Vector2.ZERO ## a câmera olha um pouco para onde você vai
var _quer := 0.0
var _livre_ha := 0.0 ## há quanto tempo você está solto
var _arrasta := -1.0 ## botão do mouse seguro desde o chão: você segue a mão
var _forca := 0.0 ## há quanto tempo você empurra um caixote
var _tocou := 0
var escorrega = null ## no gelo: a casa onde o escorregão acaba. Até lá ninguém muda de ideia
var _tique := 0.0
var _passada := 0.0
var _confere := 0.0
var _passo := 0.0
signal pisou
signal mexer(c)

func _ready() -> void:
	add_child(chao); add_child(pedras); pedras.z_index = -1; add_child(pilha); add_child(camera); add_child(balao); add_child(mao); mao.z_index = 51; add_child(clarao); clarao.z_index = 40; add_child(ensino); add_child(rastro_); rastro_.palco = self; ensino.palco = self; ensino.z_index = 51; add_child(poeira); poeira.z_index = -1; add_child(pegadas); pegadas.z_index = -1; pegadas.palco = self
	add_child(vida); vida.z_index = 30
	pilha.y_sort_enabled = true
	camera.position_smoothing_enabled = true; camera.position_smoothing_speed = 7.0
	balao.z_index = 50; chao.z_index = -2 # tapetes de saída e chapas ficam em -1, entre o chão e os pés
	add_child(viola); viola.z_index = 49; viola.palco = self; add_child(jeito); jeito.palco = self # mecânicas: longe da linha de cima, para não brigar com ela

static func pe(x: int, y: int) -> Vector2: return Vector2(x, y) * T + PE

func montar(mundo: Mundo) -> void:
	m = mundo; p = Paletas.TODAS[m.mapa().regiao + "_noite"] if de_noite() else Paletas.de(m.mapa())
	RenderingServer.set_default_clear_color(Color(p.fora))
	for f in pilha.get_children(): f.queue_free()
	deitado = null; nos = {}; rota = []; alvo = null; escorrega = null; desvio = Vector2.ZERO; danca = false; _v = Vector2.ZERO; _frente = Vector2.ZERO; _quer = 0.0; na_mao = null; poeira.cor = Color(p.papel) if p.has("papel") else Color.WHITE
	chao.preparar(m, p); pedras.m = m; pedras.p = p; pedras._pos = {}; pedras.visible = m.patio != null
	var g: Array = m.mapa().grade
	for y in g.size(): for x in g[y].length():
		match m.chao(Vector2i(x, y)):
			"^":
				var v := chao.acaso(x, y, 97)
				_sprite(Arte.arvore(v, p.arvores[(v / 4) % p.arvores.size()], p.tinta), Vector2(-46, -104), pe(x, y) + Vector2(v % 13 - 6, v % 9 - 5)).set_meta("arvore", true)
			"%": _obj("pedra", pe(x, y))
			"$": if m.chao(Vector2i(x, y - 1)) != "$": _obj("vidroTopo", pe(x, y))
			"@": _obj("armario", pe(x, y) + Vector2(0, 4))
			"|": _cerca(x, y)
			"/", ")", "(", ">":
				if de_noite() and m.chao(Vector2i(x, y)) == "/": var l := Luz.new(); l.position = pe(x, y); l.z_index = -1; pilha.add_child(l)
				_obj(Chao.ENFEITES[m.chao(Vector2i(x, y))], pe(x, y))
	for i in m.coisas.size(): _coisa(i, m.coisas[i])
	eu = Pessoa.criar({ "valor": m.valor() }.merged(Vestir.heroi(m.e, "voce")), p)
	eu.position = pe(m.e.x, m.e.y); pilha.add_child(eu)
	atras = []; rastro = []; vidro = null
	if m.reflexo != null:
		vidro = Pessoa.criar(Gente.HEROIS.una, p); vidro.position = pe(m.reflexo.x, m.reflexo.y); vidro.modulate = Color(0.86, 0.96, 1.0, 0.92); pilha.add_child(vidro)
	grupo(); _espalhar(); pilha.add_child(Fontes.new(self))
	virar(m.e.dir)
	var tam := Vector2(g[0].length(), g.size()) * T
	# lugar pequeno aparece de perto, para não sobrar tela vazia em volta
	var z := clampf(minf(get_viewport_rect().size.x / (tam.x + 96), get_viewport_rect().size.y / (tam.y + 40)), 1.0, 1.5)
	camera.zoom = Vector2(z, z); zoom_base = z; rastro_.novo_mapa()
	var tela := get_viewport_rect().size / z
	camera.limit_left = 0 if tam.x > tela.x else int((tam.x - tela.x) / 2); camera.limit_right = int(tam.x) if tam.x > tela.x else int((tam.x + tela.x) / 2)
	camera.limit_top = -30 if tam.y > tela.y else int((tam.y - tela.y) / 2) - 20; camera.limit_bottom = int(tam.y) if tam.y > tela.y else int((tam.y + tela.y) / 2) - 20
	camera.position = eu.position; camera.reset_smoothing(); camera.make_current()
	clarao.preparar(self)
	conferir()
	vida.preparar(self)

func de_noite() -> bool: return m.mapa().noite != "" and Roteiro.vale(m.mapa().noite, m)

func _sprite(tex: Texture2D, canto: Vector2, onde: Vector2, esc := 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex; s.centered = false; s.scale = Vector2.ONE * esc / Arte.ESC; s.offset = canto * Arte.ESC; s.position = onde
	pilha.add_child(s)
	return s
func _obj(nome: String, onde: Vector2, op := {}) -> Sprite2D:
	var d := Arte.objeto(nome, p, op)
	return _sprite(d.tex, d.pe, onde)

func _cerca(x: int, y: int) -> void:
	var c := Cerca.new(); c.tinta = Color(p.tinta); c.cor = Color(p.cor2)
	for d in [[Vector2(T, 0), x + 1, y], [Vector2(0, T), x, y + 1]]: if m.chao(Vector2i(d[1], d[2])) == "|": c.lados.append(d[0])
	c.position = pe(x, y) - Vector2(0, 8); pilha.add_child(c)
class Cerca extends Node2D:
	var lados := []; var tinta: Color; var cor: Color
	func _draw() -> void:
		for l in lados: for h in [-12, -25]: draw_line(Vector2(0, h), l + Vector2(0, h), tinta, 7); draw_line(Vector2(0, h), l + Vector2(0, h), Color.WHITE, 2.4)
		draw_line(Vector2.ZERO, Vector2(0, -34), tinta, 13); draw_circle(Vector2(0, -34), 6.5, tinta, true, -1, true); draw_line(Vector2(0, -3), Vector2(0, -33), cor, 6)

func _coisa(i: int, c: Dictionary) -> void:
	var n: Node2D
	var onde := pe(c.x, c.y)
	match c.tipo:
		"casa":
			var porta := 2
			for o in m.coisas: if o.tipo == "porta" and o.y == c.y + c.h - 1 and o.x >= c.x and o.x < c.x + c.w: porta = o.x - c.x
			var d := Arte.casa(c.w, c.h, Paletas.cor(c.cor, p), p, porta, c.has("velha"))
			n = _sprite(d.tex, d.pe, Vector2(c.x, c.y + c.h) * T + Vector2(0, -4))
			if c.has("torta"): n.skew = deg_to_rad(float(c.torta))
			if c.has("placa"): n.add_child(_placa(c.placa, Vector2(porta * T + 32, -114)))
		"npc", "loja", "bicho":
			var q := c.duplicate()
			if c.tipo == "bicho" and not q.has("valor"): q.merge(Bichos.TODOS[c.luta[0].get_slice("@", 0)])
			n = Pessoa.criar(q, p); n.position = onde; pilha.add_child(n)
		"objeto", "placa", "item", "cama", "cartaz", "mesa", "portao", "goteira":
			var v: String = c.get("visual", c.tipo)
			if c.tipo == "mesa": v = "mesaConta"
			var op := {}
			if c.has("cor"): op.cor = c.cor
			if c.has("ligado"): op.acesa = Roteiro.vale(c.ligado, m)
			if v == "lousa": op.v = c.x
			if v == "goteira": n = Goteira.new(); n.valor = c.valor; n.cor = Color(p.cor3); n.tinta = Color(p.tinta); n.position = onde; pilha.add_child(n); nos[i] = n; return
			n = _obj(v, onde + (Vector2(0, 6) if c.tipo == "portao" else Vector2.ZERO), op)
			if c.tipo == "cama": var z := Sono.new(); z.m = m; z.cor = Color(p.cor3); z.tinta = Color(p.tinta); z.scale = Vector2.ONE * Arte.ESC; z.z_index = 5; n.add_child(z)
			if c.has("numero"):
				var l := _placa(str(c.numero), Vector2(0, -36), 20, false); n.add_child(l)
				var r := Line2D.new(); r.width = 4.5; r.default_color = Color("#e8213a", 0.9); r.points = [Vector2(-21, 7), Vector2(21, -15)]; l.add_child(r)
			if c.tipo == "portao":
				var t: String = Mundo.regra(c.regra)[0].trim_prefix("só ").to_upper()
				n.add_child(_placa(t, Vector2(0, -80), 15, t.length() > 7)) # regra comprida não cabe na tábua do portão: ganha placa própria
		"chapa": n = Chapa.new(); n.palco = self; n.casa = Vector2i(c.x, c.y); n.cor = Color(p.cor2); n.tinta = Color(p.tinta); n.position = Vector2(c.x, c.y) * T + Vector2(32, 32); pilha.add_child(n); n.z_index = -1
		"porta": if c.has("trancada") and m.mapa().dentro and c.visual != "saida": n = _obj("vidraca", onde + Vector2(0, 8))
		elif c.visual == "saida": n = Saida.new(); n.tinta = Color(p.tinta); n.cor = Color(p.cor1); n.position = Vector2(c.x, c.y) * T; pilha.add_child(n); n.z_index = -1
	if n != null: nos[i] = n
	if n != null and c.tipo == "objeto": _etiquetas(n, c)

## A poça de luz de um poste, de noite.
class Luz extends Node2D:
	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.6))
		for k in 5: draw_circle(Vector2.ZERO, 210 - k * 34, Color(1, 0.82, 0.4, 0.07), true, -1, true)

## Chapa no chão: acende quando você ou o reflexo está em cima.
class Chapa extends Node2D:
	var palco; var casa: Vector2i; var cor: Color; var tinta: Color; var acesa := 0.0
	func _process(d: float) -> void:
		if palco.m == null: return
		var pisada: bool = palco.m.v("chapas:" + palco.m.e.mapa) or palco.m.aqui() == casa or palco.m.reflexo == casa
		var antes := acesa; acesa = move_toward(acesa, 1.0 if pisada else 0.0, d * 6)
		if acesa != antes or acesa == 0 and antes == 0 and Engine.get_process_frames() % 30 == 0: queue_redraw()
	func _draw() -> void:
		var f := Rect2(-25, -25 + acesa * 5, 50, 50)
		draw_rect(Rect2(-25, -25, 50, 58), tinta); draw_rect(f.grow(3), tinta); draw_rect(f, cor.lerp(Color.WHITE, 0.55 - acesa * 0.55))
		for k in [[tinta, 13.0], [Color.WHITE if acesa > 0.5 else cor, 6.0]]:
			var o := f.get_center(); draw_line(o + Vector2(-10, -6), o + Vector2(10, -6), k[0], k[1]); draw_line(o + Vector2(-10, 6), o + Vector2(10, 6), k[0], k[1])

class Goteira extends Node2D:
	var valor; var cor: Color; var tinta: Color; var t := randf()
	func _process(d: float) -> void: t += d * 0.8; queue_redraw()
	func _draw() -> void:
		draw_set_transform(Vector2(0, -4), 0, Vector2(1, 0.42)); draw_circle(Vector2.ZERO, 29, tinta, true, -1, true); draw_circle(Vector2.ZERO, 24.5, cor, true, -1, true)
		var onda := fmod(t, 1.0); draw_arc(Vector2.ZERO, 4 + onda * 19, 0, TAU, 24, Color(1, 1, 1, 0.8 * (1 - onda)), 3, true)
		draw_set_transform(Vector2.ZERO)
		for k in [[tinta, 15.0], [Color("#a9b6d6"), 8.0]]: draw_line(Vector2(0, -92), Vector2(0, -74), k[0], k[1]); draw_line(Vector2(-9, -92), Vector2(9, -92), k[0], k[1] * 0.7)
		var y := -70 + pow(fmod(t + 0.12, 1.0), 2) * 64
		draw_circle(Vector2(0, y), 7.5, tinta, true, -1, true); draw_colored_polygon(PackedVector2Array([Vector2(-6, y - 3), Vector2(0, y - 16), Vector2(6, y - 3)]), tinta); draw_circle(Vector2(0, y), 4, cor, true, -1, true)
		var f: Font = Estilo.titulo(); var s := N.texto(valor); var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		draw_string_outline(f, Vector2(-w / 2 + 26, -30), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 10, Color.WHITE); draw_string(f, Vector2(-w / 2 + 26, -30), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, tinta)

class Saida extends Node2D:
	var tinta: Color; var cor: Color
	func _draw() -> void:
		draw_rect(Rect2(0, 0, 64, 64), Color("#fff6da")); draw_rect(Rect2(8, 8, 48, 30), cor); draw_rect(Rect2(8, 8, 48, 30), tinta, false, 4)
		for i in 3: draw_line(Vector2(20 + i * 12, 14), Vector2(20 + i * 12, 32), Color.WHITE, 3.4)

func _placa(texto: String, onde: Vector2, tam := 22, fundo := true) -> Node2D:
	var n := Placa.new(); n.texto = texto; n.tam = tam; n.fundo = fundo; n.tinta = Color(p.tinta); n.position = onde * Arte.ESC; n.scale = Vector2.ONE * Arte.ESC
	return n
class Placa extends Node2D:
	var texto := ""; var tam := 22; var tinta: Color; var fundo := true
	func _draw() -> void:
		var f: Font = Estilo.titulo(); var w := f.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
		if fundo: draw_rect(Rect2(-w / 2 - 10, -tam + 1, w + 20, tam + 9), Color("#fffdf2")); draw_rect(Rect2(-w / 2 - 10, -tam + 1, w + 20, tam + 9), tinta, false, 4)
		draw_string(f, Vector2(-w / 2, 4), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, tinta)

func grupo() -> void:
	## Refaz quem anda atrás de você.
	for a in atras: a.queue_free()
	atras = []
	for id in m.e.grupo.slice(1):
		var n := Pessoa.criar(Vestir.heroi(m.e, id).merged({ "visual": id }), p)
		n.position = eu.position + Vector2(-2, -1); pilha.add_child(n); atras.append(n)
	eu.valor = m.valor(); eu.veste = Vestir.heroi(m.e, "voce").veste.split(" ", false); eu.queue_redraw()

func virar(d: String) -> void: eu.olhar = Vector2(Mundo.DIRS[d]) + Vector2(0, 0.15)

## Acerta quem aparece e quem some conforme o estado.
func conferir() -> void:
	for i in nos:
		var c: Dictionary = m.coisas[i]; var n: Node2D = nos[i]
		n.visible = m.ativa(c) or (c.tipo in ["casa"])
		if c.tipo == "cartaz" and m.v("cartaz:%s:%s" % [m.e.mapa, c.id]): n.texture = Arte.objeto("cartazRasgado", p).tex
		if c.has("ligado"): n.texture = Arte.objeto(c.visual, p, { "acesa": Roteiro.vale(c.ligado, m) }).tex
		if c.tipo == "porta" and n is Sprite2D: n.visible = not m.v("aberta:%s:%s" % [m.e.mapa, c.id])
		if c.tipo == "portao": n.texture = Arte.objeto("portao", p, { "aberto": m.portao_aberto(c) }).tex
		if c.has("procurado"): _procurado(n)
	chao.queue_redraw()

func _process(d: float) -> void:
	if m == null or eu == null: return
	_confere += d
	if _confere > 0.4 and not m.ocupado: _confere = 0.0; _portoes()
	_bichos(d)
	if not m.ocupado and not travado:
		_tique += d
		if _tique > 0.42: _tique = 0.0; m.tique()
		_passada += d
		if _passada > 0.2: _passada = 0.0; m.corrida()
		if m.patio != null: _patio(m.passar_patio(d))
	_livre_ha = 0.0 if m.ocupado or travado else _livre_ha + d
	if m.ocupado and rota.size(): parar() # depois de uma luta ou conversa, ninguém sai andando sozinho
	if deitado != null: # ainda na cama: nada anda, até alguém levantar
		deitado.passo(d); camera.position = _na_cama; balao.visible = false; return
	_andar(d)
	_olhar_adiante(d)
	camera.position = eu.position + Vector2(0, -24) + desvio + _frente
	if vidro != null: _refletir(d)
	_dica()

## O que o Pátio fez agora: a voz chama, o chão cai, o chão volta.
signal chamou(ks)
func _patio(ev: String) -> void:
	match ev:
		"avisa": Som.toque("avisa"); chamou.emit(m.patio.ks())
		"cai":
			Som.toque("cai"); chamou.emit(null)
			for i in nos: if m.coisas[i].has("volta_em"): _afundar(nos[i])
		"volta": chamou.emit([])
	if ev != "": for i in nos: if m.coisas[i].tipo == "bicho" and m.ativa(m.coisas[i]) and not nos[i].visible: nos[i].scale = Vector2.ONE; nos[i].visible = true; nos[i].position = pe(m.coisas[i].x, m.coisas[i].y)
func _afundar(n: Node2D) -> void:
	var t := create_tween(); t.tween_property(n, "scale", Vector2(0.05, 0.05), 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.tween_callback(func(): n.visible = false)

func _portoes() -> void:
	for i in nos: if m.coisas[i].tipo in ["portao", "npc", "item"]: conferir(); return

func _bichos(d: float) -> void:
	for i in nos:
		var c: Dictionary = m.coisas[i]
		if not c.tipo in ["npc", "loja", "bicho"]: continue
		var n: Pessoa = nos[i]
		var para := pe(c.x, c.y)
		var dist := n.position.distance_to(para)
		n.andando = dist > 2
		n.position = n.position.move_toward(para, (330.0 if c.has("corre") else 170.0 if c.tipo == "bicho" else 130.0) * d)
		if c.has("corre") and c.get("viu", false) != n.has_meta("viu"): _exclama(n, c.viu)
		elif c.has("fiscal") and c.get("viu", false) != n.has_meta("viu"): _reconhece(n, c)
		if n.andando: n.olhar = (para - n.position).normalized()
		elif m.viola.tocando() and (m.viola.ouvindo(i) or c.has("ouve")): n.olhar = (pe(m.viola.onde.x, m.viola.onde.y) - n.position).normalized() # quem ouve a viola olha para ela, não para você
		elif c.tipo != "bicho" and n.position.distance_to(eu.position) < 150 and MaoNo.de_frente(c, eu.position - n.position): n.olhar = (eu.position - n.position).normalized()
		elif c.tipo == "bicho" and c.get("viu", false): n.olhar = (eu.position - n.position).normalized()
		else: n.olhar = Vector2(Mundo.DIRS[c.dir])
		if c.tipo == "bicho" and not m.ocupado and not travado and m.ativa(c) and c.pausa <= 0 and not c.has("ouve") and n.position.distance_to(eu.position) < 40 and not (c.get("viu", false) and Jeito.azar(m, c)): parar(); m.encontrar(c)

## Um “!” quando o fiscal acha você e um “?” quando perde.
func _exclama(n: Pessoa, viu: bool) -> void:
	if viu: n.set_meta("viu", true); Som.toque("apito")
	else: n.remove_meta("viu")
	var l := Estilo.rotulo("!" if viu else "?", 54, Estilo.CORAL if viu else Color.WHITE, Estilo.titulo())
	l.add_theme_constant_override("outline_size", 20); l.add_theme_color_override("font_outline_color", Estilo.TINTA); l.position = Vector2(-10, -170); l.z_index = 20; n.add_child(l)
	var t := create_tween(); t.tween_property(l, "position:y", -205.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_interval(0.5); t.tween_property(l, "modulate:a", 0.0, 0.2); t.tween_callback(l.queue_free)

func parar() -> void:
	if escorrega != null and m != null and not m.ocupado: return # no meio do escorregão não dá
	rota = []; alvo = null

func _andar(d: float) -> void:
	var v := Vector2.ZERO
	var na_mao_dele := false ## anda por tecla, alavanca ou mouse seguro, e não por uma rota
	if _arrasta >= 0: _arrasta = _arrasta + d if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not m.ocupado and not travado else -1.0
	if not m.ocupado and not travado:
		v = Input.get_vector("esquerda", "direita", "cima", "baixo", 0.3)
		if escorrega != null:
			v = Vector2.ZERO; _arrasta = -1.0
			if rota.is_empty() or m.aqui() == escorrega and eu.position.distance_to(pe(escorrega.x, escorrega.y)) < 8: escorrega = null; _v = Vector2.ZERO
		if v == Vector2.ZERO and _arrasta > 0.3:
			var ate := get_global_mouse_position() - eu.position; v = ate.normalized() if ate.length() > 26 else Vector2.ZERO
			parar()
		if v != Vector2.ZERO: parar(); na_mao_dele = true
		elif rota.size():
			var para := pe(rota[0].x, rota[0].y)
			if eu.position.distance_to(para) < 7:
				rota.pop_front()
				if rota.is_empty() and alvo != null: _chegou()
			if rota.size(): v = (pe(rota[0].x, rota[0].y) - eu.position).normalized()
	eu.andando = v != Vector2.ZERO and escorrega == null
	var aperta := Input.is_action_pressed("correr")
	if aperta and na_mao_dele: ensino.aprendeu("Correr")
	var corre: bool = aperta != corre_sempre if na_mao_dele else aperta or rota.size() > 7
	var vel := VEL * (CORRE if corre else 1.0)
	if escorrega != null: _v = v * VEL * 1.9 # o gelo não freia nem arranca
	else: _sentir(v, vel, corre, na_mao_dele, d)
	if v == Vector2.ZERO and _v.length() < 12.0: _v = Vector2.ZERO; _seguir(d); return
	if v != Vector2.ZERO:
		m.e.dir = ("d" if v.x > 0 else "e") if absf(v.x) > absf(v.y) else ("b" if v.y > 0 else "c")
		eu.olhar = v
	var q := _v * d
	var antes := eu.position
	if _cabe(eu.position + Vector2(q.x, 0)): eu.position.x += q.x
	elif absf(q.y) < 0.5: _deslizar(Vector2(q.x, 0), vel * d)
	if _cabe(eu.position + Vector2(0, q.y)): eu.position.y += q.y
	elif absf(q.x) < 0.5: _deslizar(Vector2(0, q.y), vel * d)
	if eu.position == antes: _v = Vector2.ZERO
	if eu.position == antes and rota.is_empty() and v != Vector2.ZERO: _empurrar()
	_passo += eu.position.distance_to(antes)
	if _passo > 46: _passo = 0; Som.passo(m.chao(m.aqui()), m.mapa().regiao); Som.vidro(m.e); if _v.length() > VEL * 1.3: poeira.solta(eu.position, _v.normalized(), 2)
	if eu.position != antes:
		if rastro.is_empty() or rastro[0].distance_to(eu.position) > 6: rastro.push_front(eu.position)
		if rastro.size() > 60: rastro.resize(60)
	_seguir(d)
	var casa := Vector2i(floori(eu.position.x / T), floori(eu.position.y / T))
	if casa != m.aqui():
		if rota.size() > 1 and m.coisa_em(casa) != null and m.coisa_em(casa).tipo in ["porta", "gatilho", "bicho"]: parar()
		var foi := casa - m.aqui()
		m.pisar(casa)
		if Gelo.tem(m, casa) and not m.ocupado: _escorregar(casa, foi)

## Pisou no gelo: vai reto até onde o gelo deixar (nucleo/gelo.gd). Se já vinha por um caminho clicado que passa por ali, segue nele.
func _escorregar(casa: Vector2i, foi: Vector2i) -> void:
	foi = Vector2i(signi(foi.x), 0) if absi(foi.x) >= absi(foi.y) else Vector2i(0, signi(foi.y))
	var t := Gelo.deslize(m, casa, foi)
	if t.is_empty(): rota = [casa] as Array[Vector2i]; alvo = null; escorrega = casa; return # bateu logo: para no meio da casa, para dar para ler onde está
	if escorrega == null: Som.toque("desliza", randf_range(0.9, 1.1), 0.8)
	var segue := rota.duplicate()
	if segue.size() and segue[0] == casa: segue.pop_front()
	if segue.slice(0, t.size()) != t: rota = t; alvo = null
	escorrega = t[-1]

## O reflexo acompanha até os meios passos, menos quando uma parede do lado de lá segura.
func _refletir(d: float) -> void:
	var meio := eu.position - pe(m.e.x, m.e.y); meio.x = -meio.x
	for k in [Vector2i(int(signf(meio.x)), 0), Vector2i(0, int(signf(meio.y)))]:
		if k == Vector2i.ZERO or m.livre(m.reflexo + k, true): continue
		if k.x: meio.x = 0
		else: meio.y = 0
	var para := pe(m.reflexo.x, m.reflexo.y) + meio; var antes := vidro.position
	vidro.position = vidro.position.move_toward(para, VEL * 1.9 * d)
	vidro.andando = vidro.position.distance_to(antes) > 0.4
	vidro.olhar = eu.olhar * Vector2(-1, 1)

func _seguir(d: float) -> void:
	for i in atras.size():
		var k := (i + 1) * 9
		var n := atras[i]
		if viola.segura(n) or n == jeito.solto: continue # está tocando, ou foi fazer o que só ele faz
		var para: Vector2 = rastro[k] if rastro.size() > k else n.position
		n.andando = n.position.distance_to(para) > 3
		if n.andando: n.olhar = (para - n.position).normalized()
		elif not eu.andando: n.olhar = (eu.position - n.position).normalized()
		n.position = n.position.lerp(para, 1.0 - exp(-14.0 * d))

## Ao chegar num lugar, quem vem com você para do lado em vez de ficar em cima.
func _espalhar() -> void:
	var lados := [Vector2(-54, -4), Vector2(54, -4), Vector2(0, -50), Vector2(0, 44)].filter(func(v): var o: Vector2 = eu.position + v; return m.livre(Vector2i(floori(o.x / T), floori(o.y / T)), true))
	if lados.is_empty(): return
	rastro = [eu.position]
	for i in atras.size():
		var de := rastro[-1]; var o: Vector2 = eu.position + lados[i % lados.size()]
		for k in 9: rastro.append(de.lerp(o, (k + 1) / 9.0))
		atras[i].position = o

const CORPO := [Vector2(-17, -12), Vector2(17, -12), Vector2(-17, 7), Vector2(17, 7)]
func _cabe(o: Vector2) -> bool:
	var meu := m.aqui()
	for k in CORPO:
		var c := Vector2i(floori((o.x + k.x) / T), floori((o.y + k.y) / T))
		if c != meu and not m.livre(c): return false
	return true
## Se só a quina bateu, escorrega para o vão.
func _deslizar(v: Vector2, passo: float) -> void:
	var frente := Vector2i(floori((eu.position.x) / T), floori((eu.position.y) / T)) + Vector2i(int(signf(v.x)), int(signf(v.y)))
	if not m.livre(frente): return
	var alvo_ := pe(frente.x, frente.y)
	if v.x != 0: eu.position.y = move_toward(eu.position.y, alvo_.y, passo)
	else: eu.position.x = move_toward(eu.position.x, alvo_.x, passo)
## Encostou numa porta que fica na parede: entra.
func _empurrar() -> void:
	var cx = Caixote.em(m, m.aqui() + Mundo.DIRS[m.e.dir])
	if cx != null: # caixote: precisa fazer um pouco de força, e um empurrão de cada vez
		var agora := Engine.get_process_frames()
		_forca = _forca + get_process_delta_time() if agora - _tocou <= 2 else 0.0
		_tocou = agora
		if _forca > 0.14: _forca = -0.12; m.empurrar(cx)
		return
	var c = m.na_frente()
	if c != null and c.tipo == "porta" and not m.livre(Vector2i(c.x, c.y)): parar(); m.entrar_porta(c)

## Um caixote andou (e talvez tenha virado um só com outro): o desenho vai atrás.
func caixote(r: Dictionary) -> void:
	var i: int = m.coisas.find(r.coisa); var n: Node2D = nos.get(i)
	if n == null: return
	Som.toque("passo", 0.7, 0.8)
	var t := create_tween(); t.tween_property(n, "position", pe(r.coisa.x, r.coisa.y), 0.07 + 0.05 * r.casas)
	await t.finished
	if r.juntou == null: return
	n.visible = false
	var o: Node2D = nos.get(m.coisas.find(r.juntou))
	if o == null: return
	_numero(o, r.juntou.caixote); Som.toque("sinal", 1.3, 0.6); poeira.solta(o.position, Vector2.UP, 6)
	var p := create_tween(); p.tween_property(o, "scale", o.scale * Vector2(1.25, 0.8), 0.07); p.tween_property(o, "scale", o.scale, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await p.finished
## Tudo de volta no lugar, com o número de antes.
func caixotes() -> void:
	for i in nos:
		var c: Dictionary = m.coisas[i]
		if c.has("caixote"): nos[i].position = pe(c.x, c.y); _numero(nos[i], c.caixote)
	conferir()
func _numero(n: Node2D, texto: String) -> void:
	for f in n.get_children(): if f is Placa and f.texto != texto: f.texto = texto; f.queue_redraw()

## O que as mecânicas escrevem em cima de um objeto: o número do caixote, o que a balança quer, quem a Régua procura.
func _etiquetas(n: Node2D, c: Dictionary) -> void:
	if c.has("procurado"): n.add_child(_placa("", Vector2(0, -36), 22, false)); _procurado(n)
	if c.has("caixote"): n.add_child(_placa(c.caixote, Vector2(0, -19), 23)) # numa etiqueta colada na tábua
	if c.has("balanca"):
		var quer: String = Mundo.regra(c.balanca)[0].trim_prefix("só o ").trim_prefix("só ")
		n.z_index = -1; n.add_child(_placa(quer, Vector2(0, -5 if quer.length() < 3 else -7), 17 if quer.length() < 3 else 9, false))
## Par ou ímpar (nucleo/par_impar.gd): os dois punhos sobem fechados, e abrem ao mesmo tempo com o número de dedos em cima de cada um.
func maos(nome: String, meus: int, dele: int) -> void:
	var ele: Node2D = null
	for i in nos: if m.coisas[i].get("nome", "") == nome and m.ativa(m.coisas[i]): ele = nos[i]
	var rotulos := []
	for q in [[eu, meus], [ele, dele]]:
		if q[0] == null: continue
		var l := Estilo.rotulo("?", 50, Color.WHITE, Estilo.titulo())
		l.add_theme_constant_override("outline_size", 18); l.add_theme_color_override("font_outline_color", Estilo.TINTA); l.position = Vector2(-14, -150); l.z_index = 20; q[0].add_child(l); rotulos.append([l, q[1]])
		var t := create_tween(); t.set_loops(3); t.tween_property(l, "position:y", -172.0, 0.13); t.tween_property(l, "position:y", -150.0, 0.13)
	for k in 3: Som.toque("passo", 0.8 + k * 0.1, 0.7); await get_tree().create_timer(0.26).timeout
	Som.toque("fichas")
	for r in rotulos:
		r[0].text = str(r[1]); r[0].add_theme_color_override("font_color", Estilo.SOL)
		var t := create_tween(); t.tween_property(r[0], "scale", Vector2.ONE * 1.3, 0.08); t.tween_property(r[0], "scale", Vector2.ONE, 0.15); t.tween_interval(1.1); t.tween_property(r[0], "modulate:a", 0.0, 0.3); t.tween_callback(r[0].queue_free)
	await get_tree().create_timer(0.7).timeout

func _procurado(n: Node2D) -> void:
	var texto := Procurado.no_cartaz(m)
	for f in n.get_children(): if f is Placa and f.texto != texto: f.texto = texto; f.tam = 22 if texto.length() < 3 else 16 if texto.length() < 6 else 12; f.queue_redraw()
## Procurado (nucleo/procurado.gd): o fiscal mostra o número que procura. “5!” quando é você, “5?” quando você virou outro.
func procura(c: Dictionary, numero: String, achou: bool) -> void:
	var n = nos.get(m.coisas.find(c))
	if n == null: return
	if achou: Som.toque("apito", 1.0, 0.6)
	else: n.olhar = (eu.position - n.position).normalized()
	var l := Estilo.rotulo(N.texto(numero) + ("!" if achou else "?"), 44, Estilo.CORAL if achou else Color.WHITE, Estilo.titulo())
	l.add_theme_constant_override("outline_size", 18); l.add_theme_color_override("font_outline_color", Estilo.TINTA); l.position = Vector2(-22, -140); l.z_index = 20; n.add_child(l)
	var t := create_tween(); t.tween_property(l, "position:y", -172.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_interval(0.9); t.tween_property(l, "modulate:a", 0.0, 0.25); t.tween_callback(l.queue_free)
func _reconhece(n: Pessoa, c: Dictionary) -> void:
	if not c.get("viu", false): n.remove_meta("viu"); return
	n.set_meta("viu", true)
	if Procurado.sou(m): procura(c, N.chave(m.valor()), true)

func _chegou() -> void:
	var c = alvo; parar()
	var v: Vector2i = Vector2i(c.x, c.y) - m.aqui()
	m.e.dir = ("d" if v.x > 0 else "e") if absi(v.x) > absi(v.y) else ("b" if v.y > 0 else "c")
	virar(m.e.dir)
	if c.tipo == "porta": m.entrar_porta(c)
	else: mexer.emit(c)

## Clique do mouse: anda até lá e, se houver alguém, conversa.
func clicar(onde: Vector2) -> void:
	if deitado != null: deitado.levantar(); return
	if m.ocupado or travado or escorrega != null: return
	_arrasta = 0.0
	var c := Vector2i(floori(onde.x / T), floori(onde.y / T))
	var x = m.coisa_em(c)
	if x == null and m.coisa_em(c + Vector2i(0, 1)) != null and m.coisa_em(c + Vector2i(0, 1)).tipo in ["npc", "loja", "portao", "placa", "cartaz", "objeto"]: c.y += 1; x = m.coisa_em(c)
	if x == null and m.fixo.has(c):
		var casa: Dictionary = m.fixo[c]
		for o in m.coisas: if o.tipo == "porta" and m.fixo.get(Vector2i(o.x, o.y)) == casa: c = Vector2i(o.x, o.y); x = o
	var r = m.caminho(c)
	if r == null: return
	parar(); rota = r
	if x != null and not x.tipo in ["gatilho", "marca"]:
		if x.tipo == "porta" and m.livre(c): return
		if x.tipo == "porta" and rota.size(): rota.pop_back()
		alvo = x
		if rota.is_empty(): _chegou()

func _dica() -> void:
	var c = null if m.ocupado or travado else ao_alcance()
	na_mao = c
	mao.mostrar(self, c)
	if _quer > 0:
		_quer -= get_process_delta_time()
		if c != null: _quer = 0.0; mexe_com(c); return
	if c == null or c.tipo in ["bicho", "porta"] or (c.tipo == "portao" and m.portao_aberto(c)) or c.has("caixote"): balao.visible = false; return
	balao.visible = true
	balao.position = pe(c.x, c.y) + Vector2(0, -92 if c.tipo in ["npc", "loja", "portao"] else -76)
	if m.e.y < c.y: balao.position = pe(c.x, c.y) + Vector2(-48, -38) # você está na casa de cima: o balão iria tapar a sua cara, então fica do lado (a mão esquerda fica do outro)
	balao.tipo = "fala" if c.tipo in ["npc", "loja"] else "olho"
	balao.tinta = Color(p.tinta)

## Quem está na sua frente; se não há ninguém, quem está pertinho e mais ou menos para onde você olha.
func ao_alcance():
	var c = m.na_frente()
	if c != null: return c
	var olha := Vector2(Mundo.DIRS[m.e.dir]); var melhor = null; var nota := ALCANCE
	for o in m.coisas:
		if o.tipo in ["marca", "gatilho", "reflexo", "chapa", "casa", "porta", "bicho", "portao"] or not m.ativa(o): continue
		var ate := pe(o.x, o.y) - eu.position
		if ate.length() > ALCANCE or ate.normalized().dot(olha) < -0.2: continue
		var n := ate.length() - 30.0 * ate.normalized().dot(olha)
		if n < nota: nota = n; melhor = o
	return melhor

## Z no mapa. Logo depois de uma conversa espera um instante, para quem está passando as falas não puxar a mesma de novo.
func agir() -> void:
	if deitado != null: deitado.levantar(); return
	if _livre_ha < 0.25: return
	var c = ao_alcance()
	if c == null: _quer = GUARDA
	else: mexe_com(c)
func mexe_com(c: Dictionary) -> void:
	var q := Vector2i(c.x, c.y) - m.aqui()
	if q != Vector2i.ZERO: m.e.dir = ("d" if q.x > 0 else "e") if absi(q.x) > absi(q.y) else ("b" if q.y > 0 else "c"); virar(m.e.dir)
	ensino.aprendeu("Falar"); m.interagir(c)

## Arranque, freio, inclinação e pó.
func _sentir(v: Vector2, vel: float, corre: bool, na_mao_dele: bool, d: float) -> void:
	var quer := v * vel; var antes := _v
	if m.ocupado or travado or v != Vector2.ZERO and not na_mao_dele: _v = quer # em cena ou numa rota não há inércia
	else: _v = _v.move_toward(quer, vel / (ARRANCA if v != Vector2.ZERO else FREIA) * d)
	eu.rotation = lerpf(eu.rotation, clampf(_v.x / (VEL * CORRE), -1, 1) * (0.1 if corre else 0.035), 1.0 - exp(-12.0 * d)) if not m.ocupado else eu.rotation
	if not corre or not na_mao_dele:
		if v == Vector2.ZERO and antes.length() > VEL * 1.2 and _v.length() < VEL * 1.2 and not m.ocupado: poeira.solta(eu.position, -antes.normalized(), 5); _achata()
		return
	if antes.length() < 30 or antes.normalized().dot(v) < -0.3: poeira.solta(eu.position, v, 5)
func _achata() -> void:
	var t := create_tween(); t.tween_property(eu, "estica", Vector2(1.1, 0.91), 0.06); t.tween_property(eu, "estica", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _olhar_adiante(d: float) -> void:
	var quer := _v / VEL * 46.0 if m.patio == null and not m.ocupado and desvio == Vector2.ZERO else Vector2.ZERO
	_frente = _frente.lerp(quer, 1.0 - exp(-2.4 * d))

class Balao extends Node2D:
	var tipo := "fala"; var tinta := Color.BLACK
	func _process(_d: float) -> void: if visible: queue_redraw()
	func _draw() -> void:
		var y := sin(Time.get_ticks_msec() / 220.0) * 3.0
		var o := Vector2(0, y - 14)
		for k in [[21.0, tinta], [17.0, Color.WHITE]]:
			draw_circle(o, k[0], k[1], true, -1, true)
			draw_colored_polygon(PackedVector2Array([o + Vector2(-8, k[0] - 5), o + Vector2(8, k[0] - 5), o + Vector2(0, k[0] + 9 - (4 if k[1] == Color.WHITE else 0))]), k[1])
		if tipo == "fala": for i in 3: draw_circle(o + Vector2(-8 + i * 8, 0), 2.8, tinta, true, -1, true)
		else: draw_arc(o + Vector2(-2, -2), 6, 0, TAU, 20, tinta, 3, true); draw_line(o + Vector2(3, 3), o + Vector2(8, 8), tinta, 4, true)

## Olha para dx, dy casas de distância de você; 0 0 volta.
func olhar_para(dx: float, dy: float, tempo := 1.0) -> void:
	var t := create_tween(); t.tween_property(self, "desvio", Vector2(dx, dy) * T, tempo).set_trans(Tween.TRANS_SINE); await t.finished

func dancar(sim: bool) -> void:
	danca = sim
	for n in pilha.get_children(): if n is Pessoa: n.danca = sim

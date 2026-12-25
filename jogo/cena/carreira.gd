class_name Carreira
extends Control
## Desenha a Corrida: a cama do motel ladeira abaixo, com a Régua atrás. ↑ ↓ trocam de faixa, ← → adiantam e atrasam.
## No tema "lago" é o carrinho do sorveteiro no Lago Zero, com o gelo abrindo atrás. (A queda tem tela própria: cena/queda.gd.)

signal acabou
const Y0 := 404.0
const PASSO := 76.0
const FALAS := {
	"boa": ["Cinco: Toma essa!", "Meia: Bem na testa. Isso vale dinheiro.", "Una: MAIS UMA! JOGA MAIS UMA!", "Vezes: Era a minha penteadeira. Valeu.", "Cinco: E essa é pela viola!"],
	"ruim": ["Meia: Parabéns. Você deu carona para eles.", "Una: Essa era para DEIXAR no chão!", "Cinco: Por que eles estão ficando maiores?"],
	"bateu": ["Cinco: Cuidado com a viola!", "Meia: Isso eu vou cobrar.", "Vezes: Buraco é buraco, meu bem. Desvia.", "Una: Você dirige igual você dança!"],
	"trocou": ["Vezes: Calma, tem roda de reserva. É cama de motel.", "Vezes: Outra roda. Esta cama já passou por coisa pior.", "Vezes: Última roda. Mentira, tem mais. Mas finge que é a última."],
	"onda0": ["Fiscal Doze: Encostem a cama!", "Fiscal Dezoito: Encostem a cama!"], "onda1": ["Inspetora Cem: Boa noite. Vocês têm zero por cento de chance. Arredondei para cima."], "onda2": ["Fiscal Oito: Parem, por favor. É o regulamento."],
	"meio2": ["Fiscal Oito: Eu estou mirando. Estou mirando MUITO bem."],
	"largou0": ["Fiscal Dezoito: Perdemos a roda.", "Fiscal Doze: As duas."], "largou1": ["Inspetora Cem: Noventa e nove por cento das fugas acabam em acidente. Anotem o um."],
}
const FALAS_LAGO := {
	"boa": ["Menos Vinte: Na testa! Era o de passas!", "Meia: Bem no meio. Eu cobrava ingresso.", "Una: MAIS UMA!", "Menos Quatro: Anotado. A favor."],
	"ruim": ["Meia: Parabéns, você deu troco para eles.", "Una: Essa era para DEIXAR no gelo!", "Menos Quatro: Isso aí foi juro."],
	"bateu": ["Menos Vinte: O carrinho é alugado!", "Meia: Isso eu vou cobrar.", "Menos Quatro: Buraco não se discute. Desvia-se.", "Una: Você dirige igual você dança!"],
	"trocou": ["Menos Vinte: Calma, tem roda no isopor. Não pergunta.", "Menos Vinte: Outra roda. Esta era a do domingo.", "Menos Vinte: Última. Mentira. Mas finge."],
	"onda0": ["Fiscal Doze: Encostem o carrinho!", "Fiscal Dezoito: Encostem o… isso é um carrinho de sorvete?"], "onda1": ["Inspetora Cem: Cem por cento dos nomes devidos são recolhidos."],
	"meio2": [],
	"largou0": ["Fiscal Dezoito: O gelo abriu.", "Fiscal Doze: Embaixo da gente."], "largou1": ["Inspetora Cem: Anotem o atraso. Só o atraso."],
}
var casa: Principal
var c: Corrida
var p: Dictionary
var robo := false
var cama: Node2D
var algoz: Node2D
var algoz_gente: Array[Pessoa] = []
var faixas: Array[Node2D] = []
var falando: Label
var tecla: Tecla ## só até a mão achar as faixas
var _mexeu := 0.0
var _vento := 0.0
var _anda := 0.0
var _vez := {}
var _cai := 0.0
var _salto := 0.0
var _pancada := 0.0
var _fala_t := 0.0
var _efeitos: Array[Dictionary] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	for f in Corrida.FAIXAS:
		var n := Faixa.new(); n.tela = self; n.f = f; n.z_index = f * 3; add_child(n); faixas.append(n)
	algoz = Node2D.new(); add_child(algoz); algoz.visible = false
	cama = Node2D.new(); add_child(cama)
	var o := Arte.objeto("carrinhoSorvete" if c.tema == "lago" else "camaFuga", p); var s := Sprite2D.new(); s.texture = o.tex; s.centered = false; s.offset = o.pe * Arte.ESC; s.scale = Vector2.ONE / Arte.ESC; cama.add_child(s)
	if c.tema == "lago": s.scale *= 1.7
	var gente := [[Gente.PESSOAS["Menos Vinte" if c.tema == "lago" else "Vezes"], 84, -44], [Vestir.heroi(casa.m.e, "voce").merged({ "valor": casa.m.valor() }, true), 34, -46]]
	for id in casa.m.e.grupo.slice(1): gente.append([Vestir.heroi(casa.m.e, id).merged({ "visual": id }), -6 - 38 * (gente.size() - 2), -48])
	for q in gente: var n := Pessoa.criar(q[0], p, 60); n.sombra = false; n.position = Vector2(q[1], q[2]); n.olhar = Vector2(1, 0); cama.add_child(n)
	falando = Estilo.rotulo("", 23, Estilo.TINTA, Estilo.texto(720)); falando.add_theme_stylebox_override("normal", Estilo.caixa(Estilo.PAPEL, 12, 4, 4, 10)); falando.visible = false; falando.z_index = 40; add_child(falando)
	if not robo and not casa.m.v("sabeFugir"): tecla = Tecla.criar("andar"); tecla.z_index = 42; add_child(tecla)

func ys(f: float) -> float: return Y0 + f * PASSO

func _process(d: float) -> void:
	d = minf(d, 0.05)
	if c.fim == "":
		_anda += c.vel * d
		var mexe := c.piloto() if robo else Input.get_vector("esquerda", "direita", "cima", "baixo", 0.25)
		if not robo and mexe == Vector2.ZERO and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var alvo := (get_local_mouse_position().y - Y0 + 20) / PASSO; mexe.y = clampf((alvo - c.y) * 6, -1, 1)
		if tecla != null:
			tecla.position = Vector2(c.x + 10, ys(c.y) - 118); _mexeu += d * absf(mexe.y)
			if _mexeu > 0.25: tecla.some = true; tecla = null; casa.m.e.bandeiras["sabeFugir"] = 1
		for ev in c.passo(d, mexe): _evento(ev)
	_vento = move_toward(_vento, 0, d * 3)
	_salto = move_toward(_salto, 0, d * 2.4); _pancada = move_toward(_pancada, 0, d * 2.0)
	cama.position = Vector2(c.x, ys(c.y) + 20 - absf(sin(_anda * 0.021)) * 4 - sin(_salto * PI) * 26); cama.rotation = sin(_anda * 0.013) * 0.018 + _pancada * 0.16 * sin(_pancada * 24)
	cama.z_index = roundi(c.y) * 3 + 1; cama.modulate.a = 0.45 if c.intocavel > 0 and fmod(c.tempo, 0.18) < 0.09 else 1.0
	if not c.atras.is_empty():
		algoz.position = Vector2(c.atras.x, ys(c.atras.f) + 18 - absf(sin(_anda * 0.017)) * 4); algoz.z_index = roundi(c.atras.f) * 3 + 1; algoz.rotation = 0
		if c.atras.has("erra") and c.atras.resta < 7 and not _vez.has("meio2"): _diz("meio2", algoz)
	elif algoz.visible:
		_cai += d; algoz.position.x -= (120 + 420 * _cai) * d; algoz.rotation = -minf(_cai, 1) * 0.5 if _cai_como != "desistiu" else 0.0
		if algoz.position.x < -260: algoz.visible = false
	for e in _efeitos: e.t += d; e.p += e.v * d; e.v.y += 500 * d
	_efeitos = _efeitos.filter(func(e): return e.t < 0.9)
	_fala_t -= d
	if _fala_t <= 0: falando.visible = false
	for f in faixas: f.queue_redraw()
	queue_redraw()

var _cai_como := ""
func _evento(ev: Array) -> void:
	match ev[0]:
		"onda":
			_vestir(c.ondas[ev[1]]); Som.toque("sirene"); _diz("onda%d" % ev[1], algoz)
		"mira": Som.toque("apito", 1.2, 0.5)
		"tiro": Som.toque("lanca", 0.8)
		"caixa":
			if ev[3] == null: Som.toque("nao"); return
			var boa: bool = N.real(ev[4]) < N.real(ev[3]); Som.toque("acerta" if boa else "cresce")
			for g in algoz_gente: g.brilho = 1.0; create_tween().tween_property(g, "brilho", 0.0, 0.35)
			_efeitos.append({ "t": 0.0, "p": Vector2(algoz.position.x + 40, algoz.position.y - 130), "v": Vector2(0, -190), "texto": "%s%s" % [ev[1], ev[2]], "cor": Estilo.SOL if boa else Estilo.CORAL })
			if c.dado.randf() < 0.45 or not _vez.has("boa" if boa else "ruim"): _diz("boa" if boa else "ruim", cama)
		"bateu": Som.toque("dano"); Controle.vibrar(0.5, 1.0, 0.25); casa.golpe_seco(0.07 if not robo else 0.0); _pancada = 1.0; _salto = 1.0; casa.tremer(7); if c.dado.randf() < 0.5: _diz("bateu", cama)
		"trocou": Som.toque("rasga"); _diz("trocou", cama)
		"roda": Som.toque("pega")
		"raspou": if _vento <= 0: _vento = 1.0; Som.toque("passa", 0.7, 0.7); Controle.vibrar(0.3, 0.0, 0.08)
		"largou":
			_cai = 0.0; _cai_como = ev[2]; Som.toque("soma2" if ev[2] != "desistiu" else "porta"); if FALAS.has("largou%d" % ev[1]): _diz("largou%d" % ev[1], algoz)
		"venceu": await casa.espera(0.7); acabou.emit()

func _vestir(o: Dictionary) -> void:
	for f in algoz.get_children(): f.queue_free()
	algoz_gente = []; algoz.visible = true; algoz.rotation = 0
	var a := Arte.objeto(o.get("carro", "viatura"), p); var s := Sprite2D.new(); s.texture = a.tex; s.centered = false; s.offset = a.pe * Arte.ESC; s.scale = Vector2.ONE / Arte.ESC; algoz.add_child(s)
	for i in o.quem.size():
		var n := Pessoa.criar(Gente.PESSOAS[o.quem[i]], p, 60); n.sombra = false; n.position = Vector2(20 - i * 52, -54); n.olhar = Vector2(1, 0); algoz.add_child(n); algoz_gente.append(n)

func _diz(qual: String, _de: Node2D) -> void:
	var l: Array = (FALAS_LAGO if c.tema == "lago" else FALAS)[qual]; var i: int = _vez.get(qual, 0); _vez[qual] = i + 1
	if l.is_empty() or qual.begins_with("onda") and i > 0: return
	var t: String = l[i % l.size()]
	if qual.begins_with("onda") or qual.begins_with("largou"): t = "\n".join(l)
	falando.text = t; falando.visible = true; _fala_t = 1.8 + t.length() * 0.03
	falando.reset_size(); falando.position = Vector2(clampf(40.0 if _de == algoz else c.x - 60, 20, 700), 176)

func _draw() -> void:
	var ink := Color(p.tinta); var w := size.x
	if c.tema == "lago": _lago(ink, w); return
	draw_rect(Rect2(0, 0, w, 372), Color(p.cor3).darkened(0.25))
	draw_circle(Vector2(w * 0.58, 96), 46, Color("#fff6da"), true, -1, true); draw_circle(Vector2(w * 0.58 + 17, 86), 40, Color(p.cor3).darkened(0.25), true, -1, true)
	for k in 26: draw_circle(Vector2(fmod(k * 197.0 - _anda * 0.02, w + 20), 20 + (k * 71) % 190), 1.6 + k % 3 * 0.6, Color(1, 1, 1, 0.75), true, -1, true)
	# casas gêmeas, em dois planos
	for pl in [[0.16, Color(p.cor3).darkened(0.42), 250.0, 120.0], [0.42, Color(p.cor1).darkened(0.45), 330.0, 84.0]]:
		var n := int(w / pl[2]) + 3; var anda := fmod(_anda * pl[0], pl[2])
		for i in n:
			var x: float = i * pl[2] - anda - 60; var q := int(floorf(_anda * pl[0] / pl[2])) + i
			for s in [-1, 1]:
				var cx: float = x + pl[2] / 2 + s * 52; var h: float = pl[3] + (q * 37 % 40)
				draw_rect(Rect2(cx - 44, 372 - h, 88, h), pl[1]); draw_colored_polygon(PackedVector2Array([Vector2(cx - 52, 372 - h), Vector2(cx, 372 - h - 46), Vector2(cx + 52, 372 - h)]), pl[1])
				if (q + (1 if s > 0 else 0)) % 3: draw_rect(Rect2(cx - 12, 372 - h + 20, 24, 28), Color(p.cor2, 0.85))
	# rua
	draw_rect(Rect2(0, 366, w, size.y - 366), Color(p.caminho).lerp(Color(p.cor3), 0.22)); draw_rect(Rect2(0, 360, w, 14), ink)
	for f in range(1, Corrida.FAIXAS):
		var y := ys(f - 0.5) + 8
		for i in 16: var x := fposmod(i * 96.0 - _anda, 1536.0) - 100; draw_rect(Rect2(x, y - 3, 48, 6), Color(1, 1, 1, 0.8))
	for i in 9: var x := fposmod(i * 190.0 - _anda * 1.0, 1710.0) - 160; draw_line(Vector2(x, 372 + 18), Vector2(x - 40, 372 + 18), Color(ink, 0.2), 4)
	draw_rect(Rect2(0, size.y - 42, w, 42), ink)

## Cada faixa desenha o que está nela, para a cama passar por trás e pela frente do jeito certo.
class Faixa extends Node2D:
	var tela: Carreira; var f := 0
	func _draw() -> void:
		var p := tela.p; var ink := Color(p.tinta); var y := tela.ys(f) + 22
		for t in tela.c.tiros:
			if t.f != f: continue
			if t.avisa > 0:
				draw_rect(Rect2(0, y - 46, 1280, 52), Color(Estilo.CORAL, 0.16 + 0.12 * sin(t.avisa * 30)))
				for i in 14: draw_line(Vector2(i * 96 + 10, y - 20), Vector2(i * 96 + 60, y - 20), Color(Estilo.CORAL, 0.8), 5)
			else:
				var x := lerpf(120, 1400, 1.0 - t.ativa / 0.28); draw_set_transform(Vector2(x, y - 26), x * 0.03)
				draw_rect(Rect2(-90, -13, 180, 26), ink); draw_rect(Rect2(-85, -8, 170, 16), Estilo.SOL); for i in 9: draw_line(Vector2(-76 + i * 19, -8), Vector2(-76 + i * 19, 0), ink, 3)
				draw_set_transform(Vector2.ZERO)
		for o in tela.c.coisas:
			if o.f != f: continue
			var nome: String = { "caixa": "caixaConta", "roda": "rodaSolta" }.get(o.tipo, o.tipo); var boa: bool = o.get("sinal", "−") in ["−", "÷"]
			var a := Arte.objeto(nome, p, { "boa": boa } if nome == "caixaConta" else {}); var r := Rect2(Vector2(o.x, y) + a.pe * 1.12, a.tex.get_size() / Arte.ESC * 1.12)
			if o.has("foi"): draw_texture_rect(a.tex, r, false, Color(1, 1, 1, 0.45))
			else: draw_texture_rect(a.tex, r, false)
			if o.tipo == "caixa":
				var s := "%s%s" % [o.sinal, o.num]; var ft: Font = Estilo.titulo(); var w := ft.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
				draw_string(ft, Vector2(o.x - w / 2, y - 26), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color("#1f7a4d") if boa else Color("#c22a17"))
		if tela._vento > 0 and f == roundi(tela.c.y): # passou raspando
			for i in 4: draw_line(Vector2(tela.c.x - 70 - i * 26 - 50 * (1 - tela._vento), y - 64 + i * 17), Vector2(tela.c.x - 130 - i * 26 - 90 * (1 - tela._vento), y - 64 + i * 17), Color(1, 1, 1, 0.85 * tela._vento), 5, true)
		if f == Corrida.FAIXAS - 1: _placar(ink)
	func _placar(ink: Color) -> void:
		for i in Corrida.RODAS:
			var o := Vector2(52 + i * 50, 48); var tem := i < tela.c.rodas
			draw_circle(o, 22, ink, true, -1, true); draw_circle(o, 16, Color("#c6d2ea") if tem else Color(ink).lightened(0.15), true, -1, true)
			if tem: draw_circle(o, 6, ink, true, -1, true)
		var c := tela.c; var ft: Font = Estilo.titulo()
		if not c.atras.is_empty():
			var nome: String = c.atras.nome; var v := N.texto(c.atras.valor); var w1 := Estilo.texto(760).get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; var w2 := ft.get_string_size(v, HORIZONTAL_ALIGNMENT_LEFT, -1, 52).x; var x := 1240 - w1 - w2 - 60
			draw_rect(Rect2(x - 5, 17, w1 + w2 + 66, 74), ink); draw_rect(Rect2(x, 22, w1 + w2 + 56, 64), Estilo.PAPEL)
			draw_string(Estilo.texto(760), Vector2(x + 18, 62), nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, ink); draw_string(ft, Vector2(x + w1 + 36, 72), v, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Estilo.CORAL)
		for e in tela._efeitos:
			draw_string_outline(ft, e.p, e.texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, 16, ink); draw_string(ft, e.p, e.texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, e.cor)

## O Lago Zero de lado: céu escuro, os zerados de pé lá no fundo, o gelo liso com rachadura, e a beirada quebrando atrás de vocês.
func _lago(ink: Color, w: float) -> void:
	draw_rect(Rect2(0, 0, w, 372), Color(p.tinta).lerp(Color(p.cor3), 0.3))
	for k in 30: draw_circle(Vector2(fposmod(k * 197.0 - _anda * 0.05 - c.tempo * 30, w + 20), fposmod(k * 71.0 + c.tempo * (40 + k % 5 * 9), 372.0)), 2.0 + k % 3, Color(0.78, 0.8, 0.86, 0.7), true, -1, true)
	draw_rect(Rect2(0, 300, w, 72), Color("#c9d6ee").lerp(Color(p.cor3), 0.35))
	var z := Arte.objeto("zeradoGelo", p, { "v": 0 }); var tz: Vector2 = z.tex.get_size() / Arte.ESC
	for i in int(w / 210) + 3:
		var x := i * 210.0 - fmod(_anda * 0.3, 210.0) - 60; var q := int(floorf(_anda * 0.3 / 210.0)) + i
		if q % 4 == 3: continue
		draw_texture_rect(Arte.objeto("zeradoGelo", p, { "v": q % 3 }).tex, Rect2(Vector2(x, 372 - tz.y * 0.95 - (q * 13) % 22), tz * 0.95), false, Color(1, 1, 1, 0.55))
	draw_rect(Rect2(0, 366, w, size.y - 366), Color("#dfe8f7").lerp(Color(p.cor3), 0.12)); draw_rect(Rect2(0, 360, w, 12), ink)
	for f in range(1, Corrida.FAIXAS):
		var y := ys(f - 0.5) + 8
		for i in 16: var x := fposmod(i * 96.0 - _anda, 1536.0) - 100; draw_rect(Rect2(x, y - 2, 30, 4), Color(ink, 0.16))
	for i in 7: # rachaduras passando
		var x := fposmod(i * 260.0 - _anda, 1820.0) - 200; var y := 400.0 + (i * 83) % 250
		draw_polyline(PackedVector2Array([Vector2(x, y), Vector2(x + 40, y + 14), Vector2(x + 62, y - 6), Vector2(x + 110, y + 10)]), Color(ink, 0.3), 3.0, true)
	# a beirada vem comendo o lago
	var borda := PackedVector2Array([Vector2(0, 366)])
	for i in 9: borda.append(Vector2(36 + 22 * sin(c.tempo * 5 + i * 1.7) + (10 if i % 2 else 0), 366 + i * (size.y - 408) / 8.0))
	borda.append(Vector2(0, size.y - 42)); draw_colored_polygon(borda, Color(p.tinta).lerp(Color("#2a3f6b"), 0.5))
	for i in 8: draw_line(borda[i + 1], borda[i + 2], Color(1, 1, 1, 0.9), 4, true)
	draw_rect(Rect2(0, size.y - 42, w, 42), ink)

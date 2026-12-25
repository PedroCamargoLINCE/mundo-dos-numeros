class_name Queda
extends Control
## Desenha a Corrida de tema "queda": o grupo cai pelo buraco do Pátio, em quatro colunas, no meio do que o Crivo jogou fora.
## ← → trocam de coluna. Na metade do caminho passa-se do zero: o mundo vira, e o que vinha de baixo passa a vir de cima.

signal acabou
const X0 := 400.0
const PASSO := 160.0
const K := 0.6 ## quanto da distância da corrida cabe na tela, de pé
const FALAS := {
	"comeco": ["Meia: Não olha para baixo.\nCinco: Qual lado é baixo?"],
	"bateu": ["Cinco: A viola não!", "Meia: Isso eu cobro de alguém lá embaixo.", "Treze: Desculpa! Era a minha cabeça.", "Una: ESQUERDA! A outra esquerda!"],
	"trocou": ["Treze: Eu soltei a mão de alguém? Desculpa!", "Meia: Segura em mim. É meia tarifa."],
	"novelo": ["Treze: É dela! Ela deixou cair de propósito.", "Meia: Linha. Ótimo. Agora só falta o resto da corda."],
	"zero": ["Una: A gente está caindo para *cima*?"],
	"depois": ["Cinco: Eu vou passar mal para que lado?", "Meia: Ninguém me avisou que tinha outro lado."],
}
var casa: Principal
var c: Corrida
var p: Dictionary
var robo := false
var grupo: Node2D
var gente: Array[Pessoa] = []
var falando: Label
var tecla: Tecla ## só até a mão achar as colunas
var _mexeu := 0.0
var _anda := 0.0
var _pancada := 0.0
var _vira := 0.0 ## 0 antes do zero, 1 depois
var _clarao := 0.0
var _vento := 0.0
var _fala_t := 0.0
var _depois := 0.0
var _vez := {}

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	grupo = Node2D.new(); add_child(grupo)
	var ids: Array = casa.m.e.grupo
	for i in ids.size():
		var d: Dictionary = Vestir.heroi(casa.m.e, ids[i]).merged({ "valor": casa.m.valor() } if ids[i] == "voce" else { "visual": ids[i] }, true)
		var n := Pessoa.criar(d, p, 58); n.sombra = false; n.position = Vector2(-36 + 72 * (i % 2), -24 + 66 * (i / 2)); grupo.add_child(n); gente.append(n)
	falando = Estilo.rotulo("", 23, Estilo.TINTA, Estilo.texto(720)); falando.add_theme_stylebox_override("normal", Estilo.caixa(Estilo.PAPEL, 12, 4, 4, 10)); falando.visible = false; falando.z_index = 40; add_child(falando)
	if not robo and not casa.m.v("sabeCair"): tecla = Tecla.criar("andar"); tecla.z_index = 42; add_child(tecla)
	_diz("comeco")

func xs(f: float) -> float: return X0 + f * PASSO
func _py() -> float: return lerpf(200.0, 520.0, smoothstep(0.0, 1.0, _vira))
## Onde fica na tela uma coisa que está a `falta` de distância na frente de vocês.
func _oy(falta: float) -> float: return _py() + (1.0 if not c.virou else -1.0) * falta * K

func _process(d: float) -> void:
	d = minf(d, 0.05)
	if c.fim == "":
		_anda += c.vel * d
		var mexe := c.piloto() if robo else Vector2(0, Input.get_axis("esquerda", "direita"))
		if not robo and mexe == Vector2.ZERO and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var alvo := (get_local_mouse_position().x - X0) / PASSO; mexe.y = clampf((alvo - c.y) * 6, -1, 1)
		if tecla != null:
			tecla.position = Vector2(xs(c.y) + 70, _py() - 40); _mexeu += d * absf(mexe.y)
			if _mexeu > 0.25: tecla.some = true; tecla = null; casa.m.e.bandeiras["sabeCair"] = 1
		for ev in c.passo(d, mexe): _evento(ev)
	if c.virou:
		_vira = move_toward(_vira, 1.0, d * 0.9); _depois += d
		if _depois > 3.5 and not _vez.has("depois"): _diz("depois")
	_clarao = move_toward(_clarao, 0, d * 1.4); _pancada = move_toward(_pancada, 0, d * 2.0); _vento = move_toward(_vento, 0, d * 3)
	grupo.position = Vector2(xs(c.y), _py() + sin(_anda * 0.011) * 5)
	grupo.rotation = sin(_anda * 0.006) * 0.07 + _pancada * 0.3 * sin(_pancada * 22) + TAU * smoothstep(0.0, 1.0, _vira)
	grupo.modulate.a = 0.45 if c.intocavel > 0 and fmod(c.tempo, 0.18) < 0.09 else 1.0
	_fala_t -= d
	if _fala_t <= 0: falando.visible = false
	queue_redraw()

func _evento(ev: Array) -> void:
	match ev[0]:
		"bateu": Som.toque("dano"); Controle.vibrar(0.5, 1.0, 0.25); casa.golpe_seco(0.07 if not robo else 0.0); _pancada = 1.0; casa.tremer(7); if c.dado.randf() < 0.6: _diz("bateu")
		"trocou": Som.toque("rasga"); _diz("trocou")
		"roda": Som.toque("pega"); if not _vez.has("novelo") or c.dado.randf() < 0.4: _diz("novelo")
		"raspou": if _vento <= 0: _vento = 1.0; Som.toque("passa", 0.7, 0.7); Controle.vibrar(0.3, 0.0, 0.08)
		"zero": _clarao = 1.0; Som.toque("soma2"); casa.tremer(10); Controle.vibrar(0.8, 0.8, 0.4); _diz("zero")
		"venceu": await casa.espera(0.7); acabou.emit()

func _diz(qual: String) -> void:
	var l: Array = FALAS[qual]; var i: int = _vez.get(qual, 0); _vez[qual] = i + 1
	var t: String = l[i % l.size()]
	falando.text = t.replace("*", ""); falando.visible = true; _fala_t = 2.0 + t.length() * 0.03
	falando.reset_size(); falando.position = Vector2(clampf(xs(c.y) + 90, 20, 760), clampf(_py() - 120, 30, 560))

func _draw() -> void:
	var ink := Color(p.tinta); var w := size.x; var h := size.y
	var sent := 1.0 if not c.virou else -1.0
	var fundo := Color(p.tinta).lerp(Color(p.cor3), 0.18).lerp(Color("#e8edf7"), 0.5 * smoothstep(0.0, 1.0, _vira))
	draw_rect(Rect2(0, 0, w, h), fundo)
	# o que o Crivo jogou fora, caindo mais devagar, lá no fundo do buraco
	for k in 22:
		var x := 320.0 + (k * 173) % 640; var y := fposmod((k * 97) - sent * _anda * (0.12 + 0.02 * (k % 5)), h + 120) - 60; var t := 26.0 + (k % 4) * 9
		draw_set_transform(Vector2(x, y), k * 0.7 + _anda * 0.0006 * (k % 3 - 1)); draw_rect(Rect2(-t / 2, -t / 2, t, t), Color(fundo.lightened(0.12), 0.9)); draw_rect(Rect2(-t / 2, -t / 2, t, t), Color(ink, 0.25), false, 2.0)
	draw_set_transform(Vector2.ZERO)
	# as paredes do buraco, com as fiadas passando
	for lado in [0, 1]:
		var x0 := 0.0 if lado == 0 else w - 300.0
		draw_rect(Rect2(x0, 0, 300, h), Color(p.cor3).darkened(0.45).lerp(Color("#c9d2e6"), 0.55 * smoothstep(0.0, 1.0, _vira)))
		for i in 12:
			var y := fposmod(i * 70.0 - sent * _anda * K, 840.0) - 60
			draw_line(Vector2(x0, y), Vector2(x0 + 300, y), Color(ink, 0.35), 3)
			draw_line(Vector2(x0 + 70 + (i % 2) * 90, y), Vector2(x0 + 70 + (i % 2) * 90, y + 70), Color(ink, 0.22), 3)
		draw_line(Vector2(x0 + (300 if lado == 0 else 0), 0), Vector2(x0 + (300 if lado == 0 else 0), h), ink, 8)
	# quanto falta para o zero, pintado na parede
	var ft: Font = Estilo.titulo()
	var n := ceili(c.fundo) if not c.virou else -floori(c.fundo); var s := ("−%d" % -n) if n < 0 else str(n)
	var wn := ft.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 120).x
	draw_string(ft, Vector2(150 - wn / 2, 400), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 120, Color(Estilo.PAPEL, 0.75) if not c.virou else Color(ink, 0.7))
	# o que vem
	for o in c.coisas:
		var pos := Vector2(xs(o.f), _oy(o.x - c.x)); var a := 0.4 if o.has("foi") else 1.0
		match o.tipo:
			"casaPatio":
				draw_set_transform(pos, sin(o.x * 0.004 + o.num) * 0.25)
				draw_rect(Rect2(-56, -56, 112, 112), Color(ink, a)); draw_rect(Rect2(-49, -49, 98, 98), Color(Color(p.caminho).lerp(Color(p.cor2), 0.35), a))
				var t := str(o.num); var wt := ft.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x
				draw_string(ft, Vector2(-wt / 2, 18), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 50, Color(ink, a))
				draw_set_transform(Vector2.ZERO)
			_:
				var nome: String = { "cadeiraCai": "cadeira", "viga": "caixote", "roda": "novelo" }.get(o.tipo, o.tipo)
				var ar := Arte.objeto(nome, p); var tam: Vector2 = ar.tex.get_size() / Arte.ESC * 1.5
				draw_set_transform(pos, sin(o.x * 0.005 + o.f) * 0.6 if o.tipo != "roda" else 0.0)
				draw_texture_rect(ar.tex, Rect2(-tam / 2, tam), false, Color(1, 1, 1, a))
				draw_set_transform(Vector2.ZERO)
	if _vento > 0:
		for i in 4: var x := xs(c.y) - 60 + i * 40; draw_line(Vector2(x, _py() - sent * (70 + 50 * (1 - _vento))), Vector2(x, _py() - sent * (130 + 90 * (1 - _vento))), Color(1, 1, 1, 0.8 * _vento), 5, true)
	# fôlego: os novelos que ainda seguram vocês uns nos outros
	for i in Corrida.RODAS:
		var o := Vector2(w - 250 + i * 50, 52); var tem := i < c.rodas
		draw_circle(o, 22, ink, true, -1, true); draw_circle(o, 16, Color("#f7f3ea") if tem else Color(ink).lightened(0.15), true, -1, true)
		if tem: draw_arc(o, 9, 0.4, 5.2, 12, ink, 3, true)
	if _clarao > 0: draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, _clarao))

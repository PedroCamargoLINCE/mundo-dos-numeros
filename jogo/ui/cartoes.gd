class_name Cartoes
## Momentos de tela cheia: sinal aprendido, mudança de valor, memória, a soma, a queda.

static func _fundo(casa: Principal, cor: Color) -> Control:
	var c := Control.new(); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := Raios.new(); r.cor = cor; r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(r)
	casa.frente.add_child(c)
	c.modulate.a = 0; c.create_tween().tween_property(c, "modulate:a", 1.0, 0.18)
	return c

class Raios extends Control:
	var cor := Color.WHITE
	func _process(_d: float) -> void: queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), cor)
		var c := size / 2; var g := Time.get_ticks_msec() / 6000.0
		for i in 16:
			var a := i * TAU / 16 + g
			draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a) * 1500, c + Vector2.from_angle(a + TAU / 32) * 1500]), cor.lightened(0.14))

static func _toque(casa: Principal) -> void:
	await casa.espera(0.35)
	while not (Input.is_action_just_pressed("confirmar") or Input.is_action_just_pressed("voltar") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or casa.has_meta("robo")): await casa.get_tree().process_frame
	casa.get_viewport().set_input_as_handled()
	await casa.get_tree().process_frame
	await casa.get_tree().process_frame

static func _centro(c: Control, t: String, y: float, tam: int, fonte: Font, cor := Estilo.TINTA) -> Label:
	var l := Estilo.rotulo(t, tam, cor, fonte); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.add_child(l); l.set_anchors_and_offsets_preset(Control.PRESET_CENTER); l.offset_left = -430; l.offset_right = 430; l.offset_top = y; l.offset_bottom = y + tam * 2.6
	return l

const TEXTO_SINAL := {
	"−": ["Menos", "Tira o seu valor do valor do outro."], "+": ["Mais", "Põe o seu valor no valor do outro. Serve para subir e para ajeitar."],
	"×": ["Vezes", "Multiplica o valor do outro pelo seu."], "÷": ["Dividir", "Reparte o outro pelo seu valor. Se não fechar, sobra um Resto."],
	"^": ["Potência", "Multiplica o outro por ele mesmo, tantas vezes quanto o seu valor."], "√": ["Raiz", "Procura de onde o outro veio."],
	"=": ["Igual", "Quando alguém tiver o mesmo valor que você, mostre o =. A luta acaba e ninguém some."],
	"conluio": ["Conluio", "Dois do grupo fazem uma conta entre si e usam o resultado juntos."],
}
static func aprendeu(casa: Principal, s: String) -> void:
	Som.toque("sinal")
	var c := _fundo(casa, Estilo.CORAL if s == "=" else Estilo.SOL)
	var i := TextureRect.new(); i.texture = Arte.sinal(s, "#ff5a47" if s != "=" else "#ffc21f", "#17246b"); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	c.add_child(i); i.set_anchors_and_offsets_preset(Control.PRESET_CENTER); i.offset_left = -150; i.offset_right = 150; i.offset_top = -270; i.offset_bottom = 30; i.pivot_offset = Vector2(150, 150); i.scale = Vector2.ZERO
	i.create_tween().tween_property(i, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_centro(c, TEXTO_SINAL[s][0], 36, 64, Estilo.titulo()); _centro(c, TEXTO_SINAL[s][1], 150, 27, Estilo.texto(650))
	await _toque(casa); c.queue_free()

static func mudou(casa: Principal, d: Dictionary) -> void:
	Som.toque("mudou")
	var c := _fundo(casa, Estilo.CEU)
	var g := Pessoa.criar({ "valor": d.antes }.merged(Vestir.heroi(casa.m.e, "voce")), Paletas.TODAS.vila, 300)
	var meio := casa.get_viewport().get_visible_rect().size / 2
	g.position = meio + Vector2(0, 60); c.add_child(g)
	var t := g.create_tween()
	t.tween_property(g, "estica", Vector2(1.3, 0.7), 0.3).set_delay(0.35); t.parallel().tween_property(g, "brilho", 1.0, 0.3).set_delay(0.35)
	t.tween_callback(func(): g.valor = d.depois)
	t.tween_property(g, "estica", Vector2.ONE, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); t.parallel().tween_property(g, "brilho", 0.0, 0.3)
	await casa.espera(0.8)
	_centro(c, "Agora você é %s" % N.nome(d.depois), 82, 50, Estilo.titulo())
	# as facções aparecem aqui com a mesma etiqueta de cor do painel e da fala: é neste cartão que se aprende a ler a cor
	if d.saiu.is_empty() and d.entrou.is_empty(): _centro(c, "Mesmas facções. Outra pessoa.", 178, 26, Estilo.texto(680))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); c.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.offset_left = -430; v.offset_right = 430; v.offset_top = 176; v.offset_bottom = 270
	var espera := 0.0
	for q in [["Deixou de ser", d.saiu, true], ["Passou a ser", d.entrou, false]]:
		if q[1].is_empty(): continue
		var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 10); v.add_child(h)
		h.add_child(Estilo.rotulo(q[0], 26, Estilo.TINTA, Estilo.texto(680)))
		for f in q[1]:
			var e := Estilo.etiqueta_faccao(f, 3, 23); h.add_child(e)
			if q[2]: e.modulate.a = 0.5 # o que ficou para trás, apagado
			else: # o que chegou entra carimbado, um de cada vez
				e.modulate.a = 0.0; espera += 0.18
				var te := e.create_tween(); te.tween_interval(espera); te.tween_callback(func(): e.pivot_offset = e.size / 2; e.scale = Vector2(1.5, 1.5); e.modulate.a = 1.0)
				te.tween_property(e, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _toque(casa); c.queue_free()

static func memoria(casa: Principal, id: String) -> void:
	Som.toque("memoria")
	var c := _fundo(casa, Color("#f7a8b8"))
	var f := Panel.new(); f.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.PAPEL, 6, 9, 5)); c.add_child(f)
	f.set_anchors_and_offsets_preset(Control.PRESET_CENTER); f.offset_left = -370; f.offset_right = 370; f.offset_top = -190; f.offset_bottom = 190; f.pivot_offset = Vector2(370, 190); f.rotation = -0.025
	var m: Dictionary = Memorias.TODAS[id]
	var a := Estilo.rotulo("Memória da Una", 20, Color("#c02a4a"), Estilo.texto(700)); f.add_child(a); a.position = Vector2(40, 30)
	var b := Estilo.rotulo(m.titulo, 40, Estilo.TINTA, Estilo.titulo()); f.add_child(b); b.position = Vector2(40, 58)
	var t := Estilo.rico(m.texto, 26); f.add_child(t); t.position = Vector2(40, 134); t.size = Vector2(660, 210)
	await _toque(casa); c.queue_free()

static func caiu(casa: Principal, perde: int) -> void:
	var c := _fundo(casa, Color("#3a4a8c"))
	_centro(c, "Você perdeu a conta", -90, 56, Estilo.titulo(), Color.WHITE)
	_centro(c, ("Alguém levou você de volta. Faltam %d vírgulas no bolso." % perde) if perde else "Alguém levou você de volta para descansar.", 20, 27, Estilo.texto(620), Color.WHITE)
	await _abre_por_cima(casa)
	await _toque(casa)
	casa.iris.material.set_shader_parameter("raio", -4.0); c.queue_free()

## Você caiu, e pode refazer a conta na hora. Quem fala, a cada queda, é a Una.
const UNA_REFAZ := ["Errou uma conta. Apaga e faz de novo.", "Eu vi de onde veio. Quando apertar, eu seguro o tempo.", "Ei. Eu estou aqui dentro, esqueceu? Se você cair, eu também caio. Levanta.", "Quantas vezes já foi? Não conta. É crime."]
static func refazer(casa: Principal, vezes: int) -> bool:
	var c := _fundo(casa, Color("#3a4a8c"))
	_centro(c, "Você perdeu a conta", -150, 56, Estilo.titulo(), Color.WHITE)
	if casa.m.v("somou") or "una" in casa.m.e.grupo: _centro(c, "“%s”" % UNA_REFAZ[mini(vezes, UNA_REFAZ.size()) - 1], -36, 27, Estilo.texto(620), Color.WHITE)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); c.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.offset_left = -190; v.offset_right = 190; v.offset_top = 76
	var r := [-1]; var bs := []
	for t in ["Apagar e refazer", "Deixar que levem você"]:
		var i := bs.size(); var b := Estilo.botao(t, 25); v.add_child(b); bs.append(b); b.pressed.connect(func(): r[0] = i)
	await _abre_por_cima(casa)
	await casa.espera(0.4) # quem estava apertando tudo não escolhe sem querer
	bs[0].grab_focus()
	while r[0] < 0: await casa.get_tree().process_frame
	Som.toque("confirma"); casa.iris.material.set_shader_parameter("raio", -4.0); c.queue_free()
	return r[0] == 0
## A luta perdida fecha a íris, que fica por cima de tudo: o cartão cobre a tela e só então ela abre.
static func _abre_por_cima(casa: Principal) -> void:
	await casa.espera(0.22); casa.iris.material.set_shader_parameter("raio", 3000.0)

## 1 + 1 = 2.
static func soma(casa: Principal) -> void:
	var c := Control.new(); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); casa.frente.add_child(c)
	var f := ColorRect.new(); f.color = Color("#10102c"); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.add_child(f); f.modulate.a = 0
	var p: Dictionary = Paletas.TODAS.vila
	var meio := casa.get_viewport().get_visible_rect().size / 2 + Vector2(0, 150)
	var t := c.create_tween(); t.tween_property(f, "modulate:a", 1.0, 0.8); await t.finished
	var a := Pessoa.criar({ "valor": 1 }.merged(Gente.HEROIS.voce), p, 300); var b := Pessoa.criar({ "valor": 1 }.merged(Gente.HEROIS.una), p, 300)
	a.position = meio + Vector2(-330, 0); b.position = meio + Vector2(330, 0); a.olhar = Vector2(1, 0); b.olhar = Vector2(-1, 0)
	for n in [a, b]: n.sombra = false; n.modulate.a = 0; c.add_child(n)
	var s := Sprite2D.new(); s.texture = Arte.sinal("+", "#ffc21f", "#17246b"); s.position = meio + Vector2(0, -150); s.scale = Vector2.ZERO; c.add_child(s)
	t = c.create_tween(); t.tween_property(a, "modulate:a", 1.0, 0.7); t.parallel().tween_property(b, "modulate:a", 1.0, 0.7)
	await t.finished
	Som.toque("soma1")
	t = c.create_tween(); t.tween_property(s, "scale", Vector2.ONE * 0.62, 0.9).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	await casa.espera(1.3)
	a.andando = true; b.andando = true
	t = c.create_tween(); t.tween_property(a, "position:x", meio.x - 44, 2.6).set_trans(Tween.TRANS_SINE); t.parallel().tween_property(b, "position:x", meio.x + 44, 2.6).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(s, "scale", Vector2.ONE * 1.5, 2.6).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(s, "rotation", TAU, 2.6).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(a, "brilho", 1.0, 0.9).set_delay(1.7); t.parallel().tween_property(b, "brilho", 1.0, 0.9).set_delay(1.7)
	await t.finished
	Som.toque("soma2")
	var clarao := ColorRect.new(); clarao.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.add_child(clarao)
	for n in [a, b, s]: n.queue_free()
	f.color = Color("#ff5a47")
	var g := Pessoa.criar({ "valor": 2 }.merged(Gente.HEROIS.voce), p, 330); g.position = meio; g.sombra = false; g.humor = "dorme"; c.add_child(g); c.move_child(clarao, -1)
	var tinta := Respingos.new(); tinta.position = meio + Vector2(0, -150); c.add_child(tinta); c.move_child(tinta, 1)
	t = c.create_tween(); t.tween_property(clarao, "modulate:a", 0.0, 1.6)
	await casa.espera(2.6)
	g.humor = ""; g.olhar = Vector2(-1, 0); await casa.espera(0.9); g.olhar = Vector2(1, 0); await casa.espera(1.1); g.olhar = Vector2(0, 0.3); g.humor = "triste"; await casa.espera(1.2)
	t = c.create_tween(); t.tween_property(c, "modulate:a", 0.0, 0.7); await t.finished
	c.queue_free()

## A máquina do Regime: uma luz atravessa a tela e tudo que passa por ela perde a cor.
static func derivar(casa: Principal) -> void:
	var c := Derivar.new(); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); casa.frente.add_child(c)
	Som.toque("derivada")
	var t := c.create_tween()
	t.tween_property(c, "carga", 1.0, 1.4).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	t.tween_callback(func(): casa.tremer(14))
	t.tween_property(c, "passou", 1.0, 0.45)
	t.tween_interval(0.5)
	t.tween_property(c, "modulate:a", 0.0, 1.3)
	await t.finished
	c.queue_free()
class Derivar extends Control:
	var carga := 0.0; var passou := 0.0
	func _process(_d: float) -> void: queue_redraw()
	func _draw() -> void:
		var x := size.x * 0.5
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.05, 0.12, carga * 0.75))
		var w := 6.0 + carga * 26.0 + passou * size.x * 1.1
		draw_rect(Rect2(x - w / 2, 0, w, size.y), Color(1, 1, 1, minf(1, carga * 1.4)))
		var f := Estilo.titulo(); var a := clampf(passou * 3 - 0.3, 0, 1)
		if passou > 0:
			draw_string(f, Vector2(0, size.y * 0.56), "d/dx", HORIZONTAL_ALIGNMENT_CENTER, size.x, 210, Color(Estilo.TINTA, a * 0.16))
			draw_line(Vector2(0, size.y * 0.5), Vector2(size.x * passou, size.y * 0.5), Color(Estilo.TINTA, a), 5)

class Respingos extends Node2D:
	var g := []
	func _ready() -> void:
		for i in 70: g.append([Vector2.from_angle(randf() * TAU) * randf_range(120, 900), Vector2.ZERO, randf_range(5, 30), [Estilo.SOL, Estilo.TINTA, Estilo.PAPEL][i % 3]])
	func _process(d: float) -> void:
		for q in g: q[1] += q[0] * d; q[0] *= exp(-2.6 * d)
		queue_redraw()
	func _draw() -> void: for q in g: draw_circle(q[1], q[2], q[3], true, -1, true)

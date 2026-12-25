class_name Lugar
extends Button
## Alguém na luta: a figura, o nome, a vida (heróis) ou a intenção e a previsão (inimigos). A origem fica entre os pés.

var dados: Dictionary
var heroi := false
var luta: Luta
var gente: Pessoa
var da_vez := false
var previsao := "": set = _prev
var previsao_ok := false
var curta := "" ## a previsão em poucas letras, para quando há gente demais na tela
var sobre := false ## o mouse está em cima
var falando := false ## o balão de fala está no lugar do selo
var balao: PanelContainer

func _ready() -> void:
	flat = true; focus_mode = FOCUS_NONE; mouse_filter = MOUSE_FILTER_PASS
	for k in ["normal", "hover", "pressed", "focus", "disabled"]: add_theme_stylebox_override(k, StyleBoxEmpty.new())
	gente.show_behind_parent = true; add_child(gente) # os letreiros passam por cima da figura
	mouse_entered.connect(func(): sobre = true; if focus_mode != FOCUS_NONE: grab_focus())
	mouse_exited.connect(func(): sobre = false)
	if heroi:
		pressed.connect(func(): if luta.modo == "acao" and not dados.agiu and dados.vida > 0: luta.escolheu.emit({ "t": "heroi", "id": dados.id }))
func _has_point(o: Vector2) -> bool: return Rect2(-90, -230, 180, 250).has_point(o)
func _prev(v: String) -> void: previsao = v; queue_redraw()
func _process(_d: float) -> void: z_index = 1 if has_focus() or sobre else 0; queue_redraw()
## Encolhe a figura para caber no lugar dela, sem mexer nos letreiros.
func caber(k: float, anima := true) -> void:
	k = maxf(0.62, k)
	if not anima or absf(gente.scale.x - k) < 0.01: gente.scale = Vector2.ONE * k
	else: create_tween().tween_property(gente, "scale", Vector2.ONE * k, 0.3)
func alto_() -> float: return gente.altura * gente.scale.y

func mover(para: Vector2, anima := true) -> void:
	if not anima: position = para; return
	create_tween().tween_property(self, "position", para, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _texto(t: String, o: Vector2, tam: int, cor: Color, fundo := Color.TRANSPARENT, fonte: Font = null, borda := Estilo.TINTA) -> void:
	var f := fonte if fonte != null else Estilo.texto(720)
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var x := clampf(o.x - w / 2, 16 - position.x, luta.size.x - 20 - w - position.x)
	if fundo.a > 0:
		var r := Rect2(x - 12, o.y - tam - 2, w + 24, tam + 16)
		draw_style_box(Estilo.caixa(fundo, 10, 0, 4, 0, borda), r)
	draw_string(f, Vector2(x, o.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)

func _draw() -> void:
	if not dados.get("vivo", true): return
	var alto := alto_() + (72.0 if "cadeado" in String(dados.get("veste", "")).split(" ") else 0.0)
	var letra := Estilo.TINTA if Color(luta.p.chao).get_luminance() > 0.5 else Color("#fffdf2") # chão escuro pede letra clara
	if heroi:
		var f: float = dados.vida / float(dados.vida_max)
		draw_rect(Rect2(-58, 16, 116, 13), Color.WHITE); draw_rect(Rect2(-58, 16, 116 * f, 13), Estilo.VERDE if f > 0.35 else Estilo.CORAL); draw_rect(Rect2(-58, 16, 116, 13), Estilo.TINTA, false, 3.4)
		if luta.ks.any(func(k): return Batalha.riscavel(dados.valor, k)): _risco(alto)
		_texto("%s  %d/%d" % [dados.nome, dados.vida, dados.vida_max], Vector2(0, 52), 19, letra)
		gente.modulate = Color(1, 1, 1, 0.55) if dados.agiu and luta.modo != "" else Color.WHITE
		if da_vez and luta.modo != "":
			var y := -alto - 34 + sin(Time.get_ticks_msec() / 170.0) * 5
			draw_colored_polygon(PackedVector2Array([Vector2(-17, y - 6), Vector2(17, y - 6), Vector2(0, y + 18)]), Estilo.TINTA); draw_colored_polygon(PackedVector2Array([Vector2(-9, y - 2), Vector2(9, y - 2), Vector2(0, y + 10)]), Estilo.SOL)
		return
	_texto(dados.nome, Vector2(0, 40), 20, letra)
	if luta.b.dentro_de() == dados.uid: # no abraço da Parênteses
		var ab := 4.0 * sin(Time.get_ticks_msec() / 260.0)
		for k in [-1, 1]:
			var c := Vector2(-k * (alto * 0.32 - ab), -alto * 0.46); var m := 0.0 if k > 0 else PI
			draw_arc(c, alto * 0.86, m - 0.72, m + 0.72, 28, Estilo.TINTA, 19, true); draw_arc(c, alto * 0.86, m - 0.70, m + 0.70, 28, Color(luta.p.cor2), 9, true)
	# de longe, um selo curto; a frase inteira só em quem está em foco ou debaixo do mouse
	var perto: bool = has_focus() or sobre
	var cheio: bool = luta.cabe_tudo()
	var animo: String = dados.memoria.get("animo", "")
	var cor_selo := Color("#e7d2ff") if dados.perde_vez else Color("#ffc9bd") if animo == "raiva" else Color("#cfe6ff") if animo == "medo" else Estilo.AVISO
	if not falando: _texto(intencao() if perto or cheio else selo(), Vector2(0, -alto - 30), 19, Estilo.TINTA, cor_selo)
	if luta.ks.size() and luta.b.vai_ser_riscado(dados, dados.valor, luta.ks): _risco(alto)
	elif luta.b.leva_baixa(dados, dados.valor): _texto("leva baixa", Vector2(0, 80), 18, Color.WHITE, Estilo.VERDE)
	if previsao != "":
		var t := previsao if perto or cheio or curta == "" else curta
		if t == "-": pass
		elif previsao_ok: _texto(t, Vector2(0, -alto - 78), 30 if perto or cheio else 26, Color.WHITE, Estilo.TINTA if not has_focus() else Estilo.CORAL, Estilo.titulo())
		else: _texto(t, Vector2(0, -alto - 78), 19, Color("#5a6390"), Color("#e4e8f4"), null, Color("#9aa5c8"))
	if has_focus():
		var y := 62 + sin(Time.get_ticks_msec() / 150.0) * 4
		draw_colored_polygon(PackedVector2Array([Vector2(-18, y + 20), Vector2(18, y + 20), Vector2(0, y - 6)]), Estilo.CORAL)

func intencao() -> String:
	if dados.perde_vez: return dados.memoria.get("azar", "não sabe quem é: perde a vez")
	var i: Dictionary = dados.intencao; var s := _faz(i)
	if i.has("depois"): s += " · depois %s%s" % [i.depois[0], i.depois[1]]
	if i.has("crivo"): s += " · chama o %d" % i.crivo
	return s
## A intenção em poucas letras: quanto, em quem, e o que vem depois.
func selo() -> String:
	if dados.perde_vez: return "perde a vez"
	var i: Dictionary = dados.intencao; var s := ""
	match i.get("t", ""):
		"atacar":
			var quem = luta.b.heroi(i.get("alvo", ""))
			s = "%d em %s" % [luta.b.dano(dados) if luta.casa.ajustes.esquiva == false else luta.b.golpe(dados), "todos" if i.get("todos", false) else (quem.nome if quem != null else "alguém")]
		"operar": s = "faz %s %s" % [i.sinal, Luta.par(i.com)]
		"fechar": s = "fechado: %s" % dados.fechado
		"sugar": s = "bebe tinta"
		"chamar": s = "chama ajuda"
		"fugir": s = "quer ir embora"
		"puxar": s = "arrasta %s" % luta.b.empreitada.alvo
		"copiar": s = "vai copiar"
		"casar": s = "junta dois"
		"virar": s = "vira %s" % N.texto(i.para) if i.has("para") else "vai mudar"
		_: s = "pensando"
	if i.has("depois"): s += ", %s%s" % [i.depois[0], i.depois[1]]
	if i.has("crivo"): s += ", crivo %d" % i.crivo
	return s
## Marca de quem o crivo vai pegar no fim da rodada.
func _risco(alto: float) -> void:
	var k := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 160.0); var a := Vector2(-64, -alto * 0.26); var c := Vector2(64, -alto * 0.72)
	draw_line(a, c, Estilo.TINTA, 17, true); draw_line(a, c, Color("#e8213a").lerp(Color("#ff8a7a"), k), 9, true)
	_texto("vai ser riscado", Vector2(0, 80), 18, Color.WHITE, Color("#e8213a"))
func _faz(i: Dictionary) -> String:
	match i.get("t", ""):
		"atacar":
			var quem = luta.b.heroi(i.get("alvo", ""))
			var em: String = "todos" if i.get("todos", false) else (quem.nome if quem != null else "alguém")
			return "vai bater em %s: %d" % [em, luta.b.dano(dados)] if luta.casa.ajustes.esquiva == false else "vai pra cima de %s: %d por golpe" % [em, luta.b.golpe(dados)]
		"operar": return "vai fazer %s %s" % [i.sinal, Luta.par(i.com)]
		"fechar": return "fechado para %s" % dados.fechado
		"sugar": return "vai beber sua tinta"
		"chamar": return "vai chamar ajuda"
		"puxar": return "vai arrastar %s: mexa com ele, e ele larga" % luta.b.empreitada.alvo
		"fugir": return "quer ir embora daqui: deixe, e ele vai"
		"copiar": return "vai copiar o último número que vocês usarem"
		"casar": return "vai juntar os outros dois num só"
		"virar": return i.get("aviso", "vai virar %s" % N.texto(i.para))
	return i.get("aviso", "está pensando")

func avisar(t: String, cor: Color) -> void:
	var l := Estilo.rotulo(t, 30, cor, Estilo.titulo()); l.add_theme_constant_override("outline_size", 14); l.add_theme_color_override("font_outline_color", Color.WHITE)
	luta.arena.add_child(l); l.reset_size()
	l.position = Vector2(clampf(position.x - l.size.x / 2, 16, luta.size.x - l.size.x - 16), position.y - alto_() - 20)
	# um letreiro nunca passa por cima de outro: o novo sobe um degrau
	for o in luta.arena.get_children(): if o != l and o.is_in_group("aviso") and Rect2(l.position, l.size).intersects(Rect2(o.position, o.size)): l.position.y = maxf(4.0, o.position.y - l.size.y + 8)
	l.add_to_group("aviso")
	var t2 := l.create_tween(); t2.tween_property(l, "position:y", l.position.y - 62, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); t2.tween_property(l, "modulate:a", 0.0, 0.3); t2.tween_callback(l.queue_free)

func trocar(v: Vector3i) -> void:
	var t := create_tween()
	t.tween_property(gente, "estica", Vector2(1.35, 0.6), 0.09); t.parallel().tween_property(gente, "brilho", 0.9, 0.09)
	t.tween_callback(func(): gente.valor = v)
	t.tween_property(gente, "estica", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); t.parallel().tween_property(gente, "brilho", 0.0, 0.2)
	await luta.casa.espera(0.24) # o número já mudou: o balanço termina sozinho, sem segurar a luta
func tremer() -> void:
	var t := create_tween()
	for i in 5: t.tween_property(gente, "position:x", randf_range(-13, 13), 0.035)
	t.tween_property(gente, "position:x", 0.0, 0.04)
	gente.brilho = 0.9; create_tween().tween_property(gente, "brilho", 0.0, 0.3)
func girar() -> void:
	gente.humor = "triste"
	var t := create_tween(); t.tween_property(gente, "estica:x", -1.0, 0.13); t.tween_property(gente, "estica:x", 1.0, 0.13); t.tween_property(gente, "estica:x", -1.0, 0.13); t.tween_property(gente, "estica:x", 1.0, 0.13)
	await t.finished; await luta.casa.espera(0.12)
func passo_a_frente() -> void:
	var t := create_tween(); t.tween_property(gente, "position", Vector2(-44, -14), 0.13); t.tween_property(gente, "position", Vector2.ZERO, 0.28)
func investir(para: Vector2) -> void:
	var t := create_tween(); t.tween_property(gente, "position", Vector2(-34, 0), 0.16)
	t.tween_property(gente, "position", (para - position) * 0.78, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	create_tween().tween_property(gente, "position", Vector2.ZERO, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
func zerar() -> void:
	gente.humor = "dorme"; gente.cor = "#c3cbdf"
	var t := create_tween(); t.tween_interval(0.25); t.tween_property(gente, "estica", Vector2(1.2, 0.05), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN); t.tween_property(gente, "modulate:a", 0.0, 0.25)
	await t.finished; gente.visible = false
func reconhecer(quem: Lugar) -> void:
	gente.humor = ""; gente.brilho = 0.7; quem.gente.brilho = 0.7
	var s := Sprite2D.new(); s.texture = Arte.sinal("=", "#ffc21f", "#17246b"); s.position = (position + quem.position) / 2 + Vector2(0, -90); s.scale = Vector2.ZERO; luta.arena.add_child(s)
	var t := create_tween(); t.tween_property(s, "scale", Vector2.ONE * 0.75, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); t.parallel().tween_property(gente, "brilho", 0.0, 0.6); t.parallel().tween_property(quem.gente, "brilho", 0.0, 0.6)
	t.tween_interval(0.55); t.tween_property(s, "modulate:a", 0.0, 0.2)
	await t.finished; s.queue_free()
	if luta.b.vivos().is_empty(): await ir_embora()
	else: ir_embora() # quem fica já pode continuar
func ir_embora(espera := 0.0) -> void:
	if espera > 0: await luta.casa.espera(espera)
	gente.olhar = Vector2(-1, 0); gente.andando = true; gente.humor = ""
	var t := create_tween(); t.tween_property(gente, "position:x", -position.x - 160, 0.75); await t.finished; gente.visible = false

## dentro: é a Una, falando de dentro de você, no escuro.
func dizer(texto: String, rapido := false, dentro := false) -> void:
	var c := PanelContainer.new(); c.add_theme_stylebox_override("panel", Estilo.caixa(Color("#1b2350") if dentro else Color.WHITE, 14, 5, 4, 14))
	var r := Estilo.rico(texto, 23, Color("#fff6dc") if dentro else Estilo.TINTA); r.custom_minimum_size.x = clampf(texto.length() * 11.0, 160, 400); c.add_child(r)
	falando = true
	if heroi: luta.calar_faixa()
	luta.add_child(c); c.reset_size(); c.position = Vector2(clampf(position.x + 40, 20, luta.size.x - 460), position.y - alto_() - 120)
	var subir := func(): c.position.y = maxf(8.0, position.y - alto_() - c.size.y - 48) # o balão fica em cima da cabeça (e do chapéu), tenha uma linha ou três
	subir.call(); c.resized.connect(subir)
	Som.voz(int(absf(N.real(dados.valor))) + 1)
	var espera := 0.05 if rapido else 0.9 + texto.length() * 0.042
	var inteira := espera
	var pulou := false
	while espera > 0 and not pulou:
		await luta.get_tree().process_frame
		espera -= luta.get_process_delta_time(); pulou = inteira - espera > 0.3 and Input.is_action_just_pressed("confirmar")
	c.queue_free(); falando = false

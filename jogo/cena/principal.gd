class_name Principal
extends Node
## Junta tudo: mapa, falas, lutas, efeitos, caderno. É a interface de verdade do Mundo (veja nucleo/mundo.gd).

const ACOES := {
	"cima": [KEY_UP, KEY_W, JOY_BUTTON_DPAD_UP], "baixo": [KEY_DOWN, KEY_S, JOY_BUTTON_DPAD_DOWN], "esquerda": [KEY_LEFT, KEY_A, JOY_BUTTON_DPAD_LEFT], "direita": [KEY_RIGHT, KEY_D, JOY_BUTTON_DPAD_RIGHT],
	"confirmar": [KEY_Z, KEY_ENTER, KEY_SPACE, KEY_E, JOY_BUTTON_A], "voltar": [KEY_X, KEY_ESCAPE, KEY_BACKSPACE, JOY_BUTTON_B], "caderno": [KEY_C, KEY_TAB, KEY_ESCAPE, JOY_BUTTON_START, JOY_BUTTON_Y], "correr": [KEY_SHIFT, JOY_BUTTON_X],
}
var m: Mundo
var vaga := 1
var palco := Palco.new()
var camada_luta := CanvasLayer.new()
var tela := CanvasLayer.new()
var frente := CanvasLayer.new()
var camada_quadro := CanvasLayer.new() ## ilustrações de tela cheia: por cima do mapa e da luta, por baixo do painel, dos avisos e da fala
var quadro_: Quadro
var topo := CanvasLayer.new()
var fala_ := Dialogo.new()
var painel := Painel.new()
var avisos := VBoxContainer.new()
var iris := ColorRect.new()
var luta: Luta
var aberto: Control ## caderno, mesa ou loja na tela
var titulo_: Titulo
var placa := PlacaCrivo.new() ## no Pátio, o primo da vez
var ajustes := { "musica": 0.6, "efeitos": 0.8, "texto": 1.0, "cheia": false, "esquiva": true, "una": 1, "corre": false, "vibra": true, "painel": false }
var carreira: Control ## Carreira (a cama, o carrinho de sorvete) ou Queda
var pausa: Pausa

func _ready() -> void:
	_teclas()
	if Roteiro.cenas.is_empty(): Roteiro.carregar()
	if Mapas.todos.is_empty(): Mapas.carregar()
	_caber_na_tela()
	_ler_ajustes()
	Som.ligar(self)
	add_child(palco); palco.mexer.connect(func(c): m.interagir(c))
	camada_luta.layer = 5; camada_quadro.layer = 8; tela.layer = 10; frente.layer = 20; topo.layer = 40
	for c in [camada_luta, camada_quadro, tela, frente, topo]: add_child(c)
	tela.add_child(painel); painel.visible = false
	tela.add_child(placa); placa.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); placa.offset_left = -135; placa.legenda = "saia de cima dos múltiplos"
	palco.chamou.connect(func(ks): if ks == null: placa.passa = 1.0
	else: placa.ks = ks)
	tela.add_child(avisos)
	avisos.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); avisos.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	avisos.offset_right = -22; avisos.offset_left = -22; avisos.offset_top = 22; avisos.add_theme_constant_override("separation", 12); avisos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frente.add_child(fala_)
	iris.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); iris.mouse_filter = Control.MOUSE_FILTER_IGNORE
	iris.material = ShaderMaterial.new(); iris.material.shader = preload("res://cena/iris.gdshader"); topo.add_child(iris)
	var papel := ColorRect.new(); papel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	papel.material = ShaderMaterial.new(); papel.material.shader = preload("res://cena/papel.gdshader"); topo.add_child(papel)
	mostrar_titulo()

func _teclas() -> void:
	for a in ACOES:
		if InputMap.has_action(a): continue
		InputMap.add_action(a, 0.4)
		for k in ACOES[a]:
			var ev: InputEvent
			if k is int and k < 128 and k in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_START, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT] and k < 32:
				ev = InputEventJoypadButton.new(); ev.button_index = k
			else: ev = InputEventKey.new(); ev.physical_keycode = k
			InputMap.action_add_event(a, ev)
	for q in [["cima", JOY_AXIS_LEFT_Y, -1.0], ["baixo", JOY_AXIS_LEFT_Y, 1.0], ["esquerda", JOY_AXIS_LEFT_X, -1.0], ["direita", JOY_AXIS_LEFT_X, 1.0]]:
		var ev := InputEventJoypadMotion.new(); ev.axis = q[1]; ev.axis_value = q[2]; InputMap.action_add_event(q[0], ev)
	for k in [KEY_Z, KEY_E]:
		var ev := InputEventKey.new(); ev.physical_keycode = k; InputMap.action_add_event("ui_accept", ev)
	for q in [["ui_up", KEY_W], ["ui_down", KEY_S], ["ui_left", KEY_A], ["ui_right", KEY_D]]:
		var ev := InputEventKey.new(); ev.physical_keycode = q[1]; InputMap.action_add_event(q[0], ev)

# ---------- começo e fim ----------
func mostrar_titulo() -> void:
	m = null; palco.visible = false; palco.m = null; painel.visible = false
	if titulo_ != null: titulo_.queue_free()
	if quadro_ != null: quadro_.queue_free(); quadro_ = null
	titulo_ = Titulo.new(); titulo_.casa = self; tela.add_child(titulo_)
	Som.musica("titulo")
	_iris(1700.0)

func jogar(qual: int, e: Estado = null) -> void:
	vaga = qual
	await efeito("sair", {})
	titulo_.queue_free(); titulo_ = null
	m = Mundo.new(self, e)
	palco.visible = true; painel.visible = true
	if e == null: m.por("i")
	else: m.acertar()
	m.montar(); mudou_mapa()
	if e == null: m.marcar_descanso(); palco.deitar("C")
	await efeito("entrar", {})
	if e == null: await m.rodar(func(): await Roteiro.rodar(m.mapa().entrar, m))
	salvar()

func salvar() -> void:
	if m != null: m.e.salvar(vaga)
## Em notebook de 1366x768 a janela de 1280x720 ficava com a barra de título para fora da tela, e o X não se alcançava.
func _caber_na_tela() -> void:
	if DisplayServer.get_name() == "headless": return
	var tam := DisplayServer.window_get_size(); var moldura := DisplayServer.window_get_size_with_decorations() - tam
	var q := caber(tam, moldura, DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen()))
	if q.size == tam: return
	var canto := DisplayServer.window_get_position() - DisplayServer.window_get_position_with_decorations()
	DisplayServer.window_set_size(q.size); DisplayServer.window_set_position(q.position + canto)
## Tamanho da janela, por dentro, e canto da moldura, por fora: o maior que cabe na área livre sem mudar a proporção, no meio dela.
static func caber(tam: Vector2i, moldura: Vector2i, area: Rect2i) -> Rect2i:
	var livre := area.size - moldura
	if tam.x <= 0 or tam.y <= 0 or livre.x <= 0 or livre.y <= 0 or tam.x <= livre.x and tam.y <= livre.y: return Rect2i(area.position, tam)
	var novo := Vector2i(Vector2(tam) * minf(float(livre.x) / tam.x, float(livre.y) / tam.y))
	return Rect2i(area.position + (area.size - moldura - novo) / 2, novo)

func _ler_ajustes() -> void:
	var c := ConfigFile.new()
	if c.load("user://ajustes.cfg") == OK: for k in ajustes: ajustes[k] = c.get_value("jogo", k, ajustes[k])
	aplicar_ajustes(false)
func aplicar_ajustes(gravar := true) -> void:
	Som.volume_musica = ajustes.musica; Som.volume_efeitos = ajustes.efeitos; Som.ajustar()
	fala_.velocidade = ajustes.texto; Controle.vibra = ajustes.vibra; palco.corre_sempre = ajustes.corre; painel.sempre = ajustes.painel
	if DisplayServer.get_name() != "headless": # a tela cheia comum deixa uma linha preta na borda no Windows
		var quer := DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if ajustes.cheia else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != quer and (ajustes.cheia or DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]): DisplayServer.window_set_mode(quer); _anotar_tela()
	if gravar:
		var c := ConfigFile.new()
		for k in ajustes: c.set_value("jogo", k, ajustes[k])
		c.save("user://ajustes.cfg")

## Vai para o registro porque em tela cheia exclusiva a foto do Windows sai com um quadro velho: só o jogo sabe em que tamanho está desenhando.
func _anotar_tela() -> void:
	for i in 10: await get_tree().process_frame
	print("tela: janela %s, desenho %s" % [DisplayServer.window_get_size(), get_viewport().get_texture().get_image().get_size()])

func _notification(q: int) -> void:
	if q == NOTIFICATION_APPLICATION_FOCUS_OUT and not robo: pausar()
	if q == NOTIFICATION_WM_CLOSE_REQUEST and m != null and not m.ocupado: salvar()

func _process(d: float) -> void:
	_apressar()
	if m == null: return
	m.e.tempo += d / Engine.time_scale
	painel.mostrar(m, not m.ocupado and aberto == null, palco.eu.get_global_transform_with_canvas().origin - Vector2(0, 30) if palco.eu != null else Vector2(-999, -999))

func _input(ev: InputEvent) -> void:
	Controle.ouvir(ev)
	if ev.is_action_pressed("caderno") and em_acao() and not (luta != null and (luta.modo == "alvo" or ev is InputEventKey and ev.physical_keycode == KEY_TAB)):
		get_viewport().set_input_as_handled(); pausar()

## Luta ou fuga na tela: aí Esc para tudo em vez de abrir o caderno.
func em_acao() -> bool: return pausa == null and (luta != null or carreira != null) and not fala_.visible
func pausar() -> void:
	if not is_inside_tree() or not em_acao(): return
	pausa = Pausa.new(); pausa.casa = self; topo.add_child(pausa); get_tree().paused = true; Som.toque("pagina")
	await pausa.fechou
	get_tree().paused = false; pausa.queue_free(); pausa = null
	if luta != null and luta.modo != "": luta.focar()

## Um tranco: o mundo inteiro segura a respiração por um instante quando algo pega.
var _seco := 0
func golpe_seco(tempo: float) -> void:
	if robo or tempo <= 0: return
	_seco += 1; _acertar_tempo()
	await get_tree().create_timer(tempo, true, false, true).timeout
	_seco -= 1; _acertar_tempo()
## Segurar X enquanto os outros agem passa a luta depressa. Nunca na esquiva nem na mira, que são suas.
const PRESSA := 2.6
var _pressa := false
func _acertar_tempo() -> void: Engine.time_scale = 0.05 if _seco > 0 else PRESSA if _pressa else 1.0
func _apressar() -> void:
	var quer: bool = not robo and luta != null and luta.assistindo() and pausa == null and Input.is_action_pressed("voltar")
	if quer != _pressa: _pressa = quer; _acertar_tempo()

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and ev.physical_keycode == KEY_F11: ajustes.cheia = not ajustes.cheia; aplicar_ajustes(); return
	if m == null or m.ocupado or aberto != null: return
	if ev.is_action_pressed("confirmar"):
		get_viewport().set_input_as_handled(); palco.parar(); palco.agir()
	elif ev.is_action_pressed("caderno"):
		get_viewport().set_input_as_handled(); abrir_caderno()
	elif ev.is_action_pressed("voltar"): # a mão esquerda
		get_viewport().set_input_as_handled(); palco.parar(); m.mao_esquerda()
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT: palco.clicar(palco.get_global_mouse_position())

func abrir(c: Control) -> void:
	aberto = c; palco.travado = true; palco.parar()
	frente.add_child(c)
	await c.fechou
	c.queue_free(); aberto = null; palco.travado = false
func abrir_caderno() -> void:
	Som.toque("pagina"); m.e.bandeiras["sabeCaderno"] = 1
	var c := Caderno.new(); c.casa = self
	await abrir(c)
	if m != null: palco.grupo(); painel.lembrar()

# ---------- o que o Mundo pede ----------
func fala(q, t: String) -> void:
	fala_.paleta = palco.p
	await fala_.dizer(q, t)
func escolha(q, t: String, ops: Array) -> int:
	fala_.paleta = palco.p
	return await fala_.escolher(q, t, ops)
## Caiu: refaz a conta agora mesmo ou deixa que levem embora? vezes = quantas vezes já caiu nesta luta.
func de_novo(vezes: int) -> bool: return false if robo else await Cartoes.refazer(self, vezes)
## A casa que caiu sobe do buraco e se parte no primo que a voz chamou e no que sobrou.
func _partir(n: int) -> void:
	for k in m.patio.ks(): if n % k == 0:
		var o := palco.eu.position + Vector2(0, -40)
		for q in [[str(n), 0], [str(k), -1], [str(n / k), 1]]:
			var l := Estilo.rotulo(q[0], 54 if q[1] == 0 else 46, Color.WHITE if q[1] != -1 else Estilo.CORAL, Estilo.titulo()); l.add_theme_constant_override("outline_size", 16); l.add_theme_color_override("font_outline_color", Estilo.TINTA)
			l.z_index = 60; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; palco.add_child(l); l.size = Vector2(120, 60); l.pivot_offset = l.size / 2; l.position = o - l.size / 2
			var t := l.create_tween()
			if q[1] == 0: l.scale = Vector2(0.2, 0.2); t.tween_property(l, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(l, "position:y", l.position.y - 34, 0.3); t.tween_property(l, "modulate:a", 0.0, 0.06)
			else: l.modulate.a = 0; l.position.y -= 34; t.tween_interval(0.3); t.tween_property(l, "modulate:a", 1.0, 0.05); t.tween_property(l, "position:x", l.position.x + 46 * q[1], 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_interval(0.3); t.tween_property(l, "modulate:a", 0.0, 0.15)
			t.tween_callback(l.queue_free)
		return
func mesa() -> void: await abrir(Balcao.mesa(self))
func loja(c: Dictionary) -> void: await abrir(Balcao.loja(self, c))
func mudou_mapa() -> void:
	palco.montar(m); placa.ks = []
	Som.musica(Som.do_lugar(m))
	painel.lugar(m.mapa().nome)

func batalha(b: Batalha, op: Dictionary) -> void:
	var antes := Som.atual
	Som.toque("encontro")
	Som.musica(op.get("musica", Som.briga(m.mapa())), 0.25)
	await _piscar()
	placa.visible = false
	luta = Luta.new(); luta.b = b; luta.op = op.merged({ "regiao": m.mapa().regiao, "dentro": m.mapa().dentro, "clima": m.mapa().clima }); luta.p = palco.p; luta.casa = self
	camada_luta.add_child(luta); palco.visible = false; painel.visible = false
	if iris.material.get_shader_parameter("raio") < 1000.0: _iris(1700.0, 0.35) # vindo de uma queda, a tela estava fechada
	await luta.acabou
	await _iris(0.0, 0.45)
	luta.queue_free(); luta = null; placa.visible = true
	palco.visible = true; painel.visible = true; palco.conferir(); palco.camera.reset_smoothing()
	Som.musica(antes)
	if b.fim == "derrota": return
	if op.get("tipo", "") == "bicho": _iris(1700.0, 0.4); await espera(ABRINDO) # briga de caminho: ninguém tem mais nada a dizer
	else: await _iris(1700.0, 0.4)

func corrida(c: Corrida) -> void:
	var antes := Som.atual
	await _iris(0.0, 0.4)
	Som.musica(Som.CORRIDAS.get(c.tema, "corrida"), 0.2)
	var t: Control = Queda.new() if c.tema == "queda" else Carreira.new()
	t.casa = self; t.c = c; t.p = palco.p; t.robo = robo or not ajustes.esquiva
	carreira = t; camada_luta.add_child(t); palco.visible = false; painel.visible = false
	_iris(1700.0, 0.4)
	await t.acabou
	await _iris(0.0, 0.45)
	carreira = null; t.queue_free(); palco.visible = true; painel.visible = true
	Som.musica(antes); await _iris(1700.0, 0.4)

var robo := false ## os testes jogam sozinhos
func _piscar() -> void:
	var c := ColorRect.new(); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.color = Color(Color.WHITE, 0); frente.add_child(c)
	var t := create_tween()
	for i in 2: t.tween_property(c, "color:a", 0.9, 0.07); t.tween_property(c, "color:a", 0.0, 0.1)
	await t.finished
	await _iris(0.0, 0.3)
	c.queue_free()
	_iris(1700.0, 0.35)

const ABRINDO := 0.1 ## a mão volta com a tela ainda abrindo: basta ver onde está
var _iris_vez := 0
func _iris_centro() -> void:
	var c := get_viewport().get_visible_rect().size / 2
	if m != null and palco.visible and palco.eu != null: c = palco.eu.get_global_transform_with_canvas().origin - Vector2(0, 30)
	iris.material.set_shader_parameter("centro", c)
func _iris(ate: float, tempo := 0.35) -> void:
	_iris_vez += 1; var vez := _iris_vez # fechar no meio de uma abertura: só a última manda
	_iris_centro()
	if m != null and not palco.p.is_empty(): iris.material.set_shader_parameter("cor", Color(palco.p.tinta))
	var de: float = iris.material.get_shader_parameter("raio") if iris.material.get_shader_parameter("raio") != null else 1700.0
	var t := create_tween()
	t.tween_method(func(v): if vez == _iris_vez: _iris_centro(); iris.material.set_shader_parameter("raio", v), minf(de, 1000.0) if ate < 1.0 else de, minf(ate, 1000.0) if ate > 1.0 else -4.0, tempo).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN if ate < 1 else Tween.EASE_OUT)
	if ate > 1.0: t.tween_callback(func(): if vez == _iris_vez: iris.material.set_shader_parameter("raio", 3000.0))
	await t.finished

func tremer(forca := 9.0) -> void:
	for i in 16:
		var o := Vector2(randf_range(-forca, forca), randf_range(-forca, forca) * 0.8)
		palco.camera.offset = o; camada_luta.offset = o; await espera(0.03)
	palco.camera.offset = Vector2.ZERO; camada_luta.offset = Vector2.ZERO
func espera(s: float) -> void: await get_tree().create_timer(s).timeout

func efeito(nome: String, d: Dictionary) -> void:
	match nome:
		"sair": await _iris(0.0, 0.26)
		"entrar":
			await get_tree().process_frame
			if d.get("calma", true): await _iris(1700.0)
			else: _iris(1700.0); await espera(ABRINDO)
		"espera": await espera(float(d.a[0]))
		"musica": Som.musica(Som.do_lugar(m) if d.a[0] == "lugar" else d.a[0])
		"som": Som.toque(d.a[0])
		"tremor":
			Som.toque("tremor"); await tremer()
		"pegou": Som.toque("pega"); palco.conferir()
		"rasgou": Som.toque("rasga"); palco.conferir()
		"grupo": palco.grupo()
		"anda":
			palco.conferir()
			var n: Node2D = palco.nos[m.coisas.find(d.coisa)]
			if not n is Pessoa:
				var para := Palco.pe(d.coisa.x, d.coisa.y); var t := create_tween(); t.tween_property(n, "position", para, n.position.distance_to(para) / 150.0); await t.finished; return
			while is_instance_valid(n) and n.position.distance_to(Palco.pe(d.coisa.x, d.coisa.y)) > 3: await get_tree().process_frame
		"some":
			var n: Node2D = palco.nos[m.coisas.find(d.coisa)]
			var t := create_tween(); t.tween_property(n, "modulate:a", 0.0, 0.5); await t.finished
		"entrou":
			palco.grupo(); Som.toque("grupo")
			aviso("%s entrou no grupo" % Gente.HEROIS[d.id].nome, Estilo.SOL)
		"missao":
			var x: Dictionary = Missoes.TODAS[d.id]
			if d.passo == "feita":
				Som.toque("missao")
				var g := []
				if d.premio.has("virgulas"): g.append("+%d vírgulas" % d.premio.virgulas)
				if d.premio.has("vestigio"): g.append("vestígio de %s" % d.premio.vestigio)
				aviso("Missão feita: %s" % x.nome, Color("#a8e6b8"), ", ".join(g))
			else:
				Som.toque("nota" if not d.nova else "missao"); aviso(("Nova missão: %s" if d.nova else "%s") % x.nome, Estilo.PAPEL, "" if x.passos[d.passo] == m.objetivo() else x.passos[d.passo]) # o passo que já aparece no canto de baixo não se repete no aviso
		"vestigio": Som.toque("vestigio"); aviso("Vestígio de %s%s" % [N.texto(d.valor), " ×%d" % d.quantos if d.quantos > 1 else ""], Color("#bfe9fb"))
		"item": Som.toque("pega"); aviso("%s%s" % [Itens.TODOS[d.id].nome, " ×%d" % d.quantos if d.quantos > 1 else ""], Estilo.PAPEL, Itens.TODOS[d.id].sobre.replace("*", ""))
		"vestiu": Som.toque("grupo"); palco.grupo()
		"virgulas": Som.toque("moeda"); aviso("%+d vírgulas" % d.quantas, Estilo.SOL)
		"juros": Som.toque("agulha"); aviso("Um papel dobrado: −%d" % d.quantas, Estilo.PAPEL)
		"premio":
			var g := ["+%d de experiência" % d.xp]
			if d.virgulas: g.append("+%d vírgulas" % d.virgulas)
			for v in d.vestigios: g.append("vestígio de %s" % N.texto(v))
			if d.subiu and m.v("mediu"): g.append("dá para riscar mais alto")
			if d.get("esquivas", 0): g.append("estilo: %s" % ["meia-boca", "decente", "FODA", "PUTA QUE PARIU"][d.estilo])
			# a experiência enche à vista no próprio aviso; subir de nível ganha um aviso só dele, com o que mudou
			var e: Estado = m.e; var antes: float = e.xp - d.xp
			for k in d.subiu: antes += 8 + (e.nivel - 1 - k) * (e.nivel - 1 - k) * 4 # o que cada nível passado pedia (Estado.xp_para)
			var pedia: float = 8 + (e.nivel - d.subiu) * (e.nivel - d.subiu) * 4
			if d.subiu and m.v("mediu"): g.erase("dá para riscar mais alto")
			aviso("Fim da luta", Estilo.PAPEL, ", ".join(g), [clampf(antes / pedia, 0, 1), e.xp / float(e.xp_para()), d.subiu])
			if d.subiu:
				var n := ["todos inteiros", "integridade +%d" % ((4 if e.bandeiras.has("deAntes") else 3) * d.subiu)]
				var tinta_antes: int = 8 + (e.nivel - d.subiu) / 2
				if e.tinta_max() > tinta_antes: n.append("tinta %d" % e.tinta_max())
				if m.v("mediu"): n.append("dá para riscar mais alto")
				aviso("Nível %d" % d.nivel, Estilo.SOL, ", ".join(n)); Som.toque("nivel")
		"risco" when d.id == "": Som.toque("agulha"); aviso("Todo mundo cresceu", Estilo.PAPEL)
		"risco": Som.toque("agulha"); aviso("%s: %s" % ["Você" if d.id == "voce" else Gente.HEROIS[d.id].nome, "um risco" if d.quantos == 1 else "%d riscos" % d.quantos], Estilo.PAPEL, "Integridade máxima: %d" % d.vida)
		"dom": Som.toque("nivel"); aviso(d.nome, Estilo.SOL, d.sobre)
		"memoria": await Cartoes.memoria(self, d.id)
		"aprendeu": await Cartoes.aprendeu(self, d.sinal)
		"mudou": palco.eu.valor = d.depois; await Cartoes.mudou(self, d); palco.conferir()
		"soma": await Cartoes.soma(self)
		"dormir":
			Som.toque("dorme"); await _iris(0.0, 0.8); await espera(0.9); _iris(1700.0, 0.8)
		"caiu":
			await espera(0.3); await Cartoes.caiu(self, d.perde)
		"camera": await palco.olhar_para(float(d.a[0]), float(d.a[1]), float(d.a[2]) if d.a.size() > 2 else 1.0)
		"danca": palco.dancar(d.a[0] == "sim")
		"andaeu":
			var t := create_tween(); palco.eu.andando = true; t.tween_property(palco.eu, "position", Palco.pe(m.e.x, m.e.y), 0.35); await t.finished; palco.eu.andando = false
		"conferir": palco.conferir()
		"jeito": await palco.jeito.fazer(d.coisa, d.quem)
		"caixote": await palco.caixote(d)
		"duvida": palco.procura(d.coisa, d.numero, false); await espera(0.7)
		"balanca": Som.toque("porta"); palco.conferir()
		"arruma": Som.toque("pagina"); palco.caixotes()
		"azar": palco.jeito.tombo(d.coisa)
		"espelho": if palco.vidro != null: palco.vidro.position = Palco.pe(m.reflexo.x, m.reflexo.y)
		"buraco": # o chão sumiu debaixo de você
			palco.parar(); Som.toque("caiu"); Controle.vibrar(0.3, 1.0, 0.35); _partir(d.n); var t := create_tween(); t.tween_property(palco.eu, "scale", Vector2(0.05, 0.05), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.parallel().tween_property(palco.eu, "rotation", 2.5, 0.4); await t.finished
			if m.patio.quedas <= 3: await espera(0.55)
			placa.ks = []; await _iris(0.0, 0.22)
		"volta": palco.eu.scale = Vector2.ONE; palco.eu.rotation = 0; palco.eu.position = Palco.pe(m.e.x, m.e.y); palco.eu.olhar = Vector2.ZERO; palco._espalhar(); palco.camera.position = palco.eu.position; palco.camera.reset_smoothing(); await _iris(1700.0, 0.25)
		"derivar": await Cartoes.derivar(self)
		"quadro":
			if quadro_ != null: await quadro_.fechar(); quadro_ = null; await get_tree().process_frame # sai inteiro da memória antes do seguinte
			if d.a[0] != "fim": quadro_ = Quadro.abrir(d.a[0], m); camada_quadro.add_child(quadro_); await espera(0.45)
		"mao": await palco.mao.voar(palco.eu, palco.nos[m.coisas.find(d.coisa)], d.volta)
		"maoVista": await palco.mao.flagrar(palco.nos[m.coisas.find(d.quem)])
		_: push_warning("efeito sem tela: " + nome)

var _fila_avisos: Array = []
## Avisos de canto: no máximo dois à vista. O resto espera a vez, e passa mais depressa quando há fila.
## barra = [de, para, voltas]: uma barra que enche de `de` a `para` (0 a 1) dentro do aviso, dando `voltas` voltas completas antes (a experiência do fim da luta).
func aviso(t: String, cor := Estilo.PAPEL, sub := "", barra := []) -> void:
	_fila_avisos.append([t, cor, sub, barra]); _soltar_aviso()
func _soltar_aviso() -> void:
	while avisos.get_child_count() < 2 and _fila_avisos.size():
		var q: Array = _fila_avisos.pop_front(); var sub: String = q[2]
		var c := PanelContainer.new(); c.add_theme_stylebox_override("panel", Estilo.caixa(q[1], 11, 5, 4, 12)); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.size_flags_horizontal = Control.SIZE_SHRINK_END
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); c.add_child(v)
		v.add_child(Estilo.rotulo(q[0], 22, Estilo.TINTA, Estilo.texto(780)))
		if sub != "":
			var l := Estilo.rotulo(sub, 18, Estilo.TINTA_FRACA); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 330; v.add_child(l)
		if q[3].size():
			var x := Estilo.Barra.new(); x.custom_minimum_size = Vector2(330, 16); x.cor = Estilo.SOL; x.perigo = 0.0; x.cheio = q[3][0]; v.add_child(x)
			var tb := x.create_tween(); tb.tween_interval(0.45)
			for k in q[3][2]: tb.tween_property(x, "cheio", 1.0, 0.35); tb.tween_callback(func(): x.cheio = 0.0)
			tb.tween_property(x, "cheio", q[3][1], 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		avisos.add_child(c)
		c.modulate.a = 0
		var tw := c.create_tween()
		tw.tween_property(c, "modulate:a", 1.0, 0.18); tw.tween_interval((3.2 + sub.length() * 0.035) * (0.6 if _fila_avisos.size() else 1.0)); tw.tween_property(c, "modulate:a", 0.0, 0.4)
		tw.tween_callback(func(): avisos.remove_child(c); c.queue_free(); _soltar_aviso())

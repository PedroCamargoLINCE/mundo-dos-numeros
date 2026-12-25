class_name Titulo
extends Control
## Abertura: escolher caderno, começar, ajustar, sair.

var casa: Principal
var menu := VBoxContainer.new()
var cena := Node2D.new()
var gente: Array[Pessoa] = []
var letreiro: Label
var afasta := 0.0 ## os dois dão um passo para o lado quando a lista de cadernos precisa de espaço

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var f := Fundo.new(); f.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(f)
	add_child(cena)
	var p: Dictionary = Paletas.TODAS.vila
	for q in [["1", "cor1", "lenco", 640, 640, 330], ["1", "cor2", "laco", 1010, 640, 330]]:
		var g := Pessoa.criar({ "valor": q[0], "cor": q[1], "veste": q[2] }, p, q[5]); g.position = Vector2(q[3], q[4]); cena.add_child(g); gente.append(g)
	gente[0].olhar = Vector2(1, 0.1); gente[1].olhar = Vector2(-1, 0.1)
	var s := Sprite2D.new(); s.name = "Mais"; s.texture = Arte.sinal("+", "#ffc21f", p.tinta); s.position = Vector2(826, 505); s.scale = Vector2.ONE * 0.52; cena.add_child(s)
	var t := Estilo.rotulo("O CRIME\nDE SOMAR", 82, Color.WHITE, Estilo.titulo()); t.position = Vector2(62, 44); letreiro = t
	t.add_theme_constant_override("line_spacing", -26); t.add_theme_constant_override("outline_size", 30); t.add_theme_color_override("font_outline_color", Estilo.TINTA); add_child(t)
	var v := Estilo.rotulo("versão %s · uma ideia de Pedro" % ProjectSettings.get_setting("application/config/version"), 17, Estilo.TINTA, Estilo.texto(650)); add_child(v)
	v.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT); v.offset_left = 66; v.offset_top = -44; v.offset_bottom = -20
	add_child(menu); menu.position = Vector2(66, 288); menu.add_theme_constant_override("separation", 10)
	inicio()

func _process(_d: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	cena.get_node("Mais").rotation = sin(t * 1.3) * 0.12
	cena.position.x = maxf(0, (size.x - 1280) / 2) + afasta
	# em tela mais alta que 16:9 (notebook 16:10 ou 3:2) os dois continuam com o pé no chão, e o letreiro e o menu descem um pouco para não sobrar um vazio embaixo
	var sobra := maxf(0, size.y - 720)
	cena.position.y = sobra; letreiro.position.y = 44 + sobra * 0.45; menu.position.y = 288 + sobra * 0.45

func _limpar() -> void: for x in menu.get_children(): menu.remove_child(x); x.queue_free()
func _item(t: String, f: Callable, cor := Estilo.PAPEL) -> Button:
	var b := Estilo.botao(t, 25, cor); b.custom_minimum_size = Vector2(390, 52); b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(func(): Som.toque("confirma"); f.call()); menu.add_child(b); return b
func _focar() -> void: await get_tree().process_frame; if menu.get_child_count(): menu.get_child(0).grab_focus()

func inicio() -> void:
	_limpar(); create_tween().tween_property(self, "afasta", 0.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var ultimo := 0; var quando := ""
	for i in [1, 2, 3]:
		var d := Estado.ler(i)
		if d.get("quando", "") > quando: quando = d.quando; ultimo = i
	if ultimo: _item("Continuar · %s" % _resumo(Estado.ler(ultimo)), func(): _carregar(ultimo), Estilo.AVISO).custom_minimum_size.x = 470
	_item("Novo jogo", func(): vagas(true))
	if ultimo: _item("Abrir outro caderno", func(): vagas(false))
	_item("Tela cheia: %s" % ("sim" if casa.ajustes.cheia else "não"), func(): casa.ajustes.cheia = not casa.ajustes.cheia; casa.aplicar_ajustes(); inicio())
	_item("Sair", func(): get_tree().quit())
	_focar()

func vagas(novo: bool) -> void:
	_limpar(); create_tween().tween_property(self, "afasta", 140.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in [1, 2, 3]:
		var d := Estado.ler(i)
		var t := "Caderno %d: vazio" % i
		if d.has("mapa"): t = "Caderno %d · %s · %s" % [i, _resumo(d), _tempo(d.get("tempo", 0.0))]
		var b := _item(t, func(): (_novo(i, d.has("mapa")) if novo else _carregar(i))); b.custom_minimum_size.x = 560
		b.disabled = not novo and not d.has("mapa")
	_item("Voltar", inicio)
	_focar()
## Quem você era e onde parou, numa linha.
func _resumo(d: Dictionary) -> String: return "%s, %s" % [N.nome(d.get("valor", "1")), Mapas.todos[d.mapa].nome if Mapas.todos.has(d.get("mapa", "")) else "?"]
func _tempo(s: float) -> String: return "%d min" % maxi(1, int(s / 60)) if s < 3600 else "%dh%02d" % [int(s / 3600), int(s) % 3600 / 60]
func _novo(i: int, cheio: bool) -> void:
	if cheio:
		_limpar(); menu.add_child(Estilo.rotulo("O caderno %d já tem história.\nApagar e começar de novo?" % i, 24))
		_item("Não, voltar", func(): vagas(true)); _item("Sim, apagar", func(): _ir(i, null), Color("#ffb3a8"))
		await get_tree().process_frame; menu.get_child(1).grab_focus()
	else: _ir(i, null)
func _carregar(i: int) -> void:
	var e := Estado.carregar(i)
	if e != null: _ir(i, e)
func _ir(i: int, e: Estado) -> void:
	for b in menu.get_children(): if b is Button: b.disabled = true
	casa.jogar(i, e)

class Fundo extends Control:
	func _process(_d: float) -> void: queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Estilo.CORAL)
		var t := Time.get_ticks_msec() / 9000.0; var c := Vector2(size.x * 0.65, size.y * 0.62)
		for i in 18:
			var a := i * TAU / 18 + t
			draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a) * 1700, c + Vector2.from_angle(a + TAU / 36) * 1700]), Color("#ff7260"))
		var y := size.y - 128
		draw_rect(Rect2(0, y, size.x, 128), Color("#e6f0ff"))
		for i in int(size.x / 32) + 1: draw_line(Vector2(i * 32, y), Vector2(i * 32, size.y), Color("#bed5f8"), 2)
		for i in 5: draw_line(Vector2(0, y + i * 32), Vector2(size.x, y + i * 32), Color("#bed5f8"), 2)
		draw_line(Vector2(0, y), Vector2(size.x, y), Estilo.TINTA, 6)

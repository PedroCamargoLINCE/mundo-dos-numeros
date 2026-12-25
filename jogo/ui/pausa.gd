class_name Pausa
extends Control
## Para tudo no meio da ação: esquiva, luta ou fuga. Ao voltar, conta três batidas para a mão achar o lugar.

signal fechou
var casa: Principal
var _caixa := PanelContainer.new()
var _conta := 0
var _saindo := false

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var f := ColorRect.new(); f.color = Color(Estilo.TINTA, 0.55); f.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(f); f.name = "Fundo"
	_caixa.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.PAPEL, 16, 8, 5, 24)); add_child(_caixa)
	_caixa.set_anchors_and_offsets_preset(PRESET_CENTER); _caixa.grow_horizontal = GROW_DIRECTION_BOTH; _caixa.grow_vertical = GROW_DIRECTION_BOTH
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); _caixa.add_child(v)
	var t := Estilo.rotulo("Pausa", 40, Estilo.TINTA, Estilo.titulo()); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t)
	var c := Estilo.botao("Continuar", 24); v.add_child(c); c.pressed.connect(sair)
	for q in ["esquiva", "ritmo", "una"]:
		var b := Estilo.botao(rotulo(casa, q), 22); v.add_child(b)
		b.pressed.connect(func(): girar(casa, q); b.text = rotulo(casa, q))
	c.grab_focus()

const RITMO := [0.75, 1.0, 1.2] ## quanto o tempo da caixa de esquiva corre
const RITMOS := ["devagar", "normal", "depressa"]
const UNA := ["nunca", "quando eu cair", "sempre"]
static func rotulo(casa: Principal, q: String) -> String:
	match q:
		"cheia": return "Tela cheia (F11): %s" % ("sim" if casa.ajustes.cheia else "não")
		"esquiva": return "Desviar dos golpes: %s" % ("você, na mão" if casa.ajustes.esquiva else "automático")
		"una": return "A Una segura o tempo: %s" % UNA[casa.ajustes.una]
		"corre": return "Correr: %s" % ("sempre" if casa.ajustes.corre else "segurando a tecla")
		"vibra": return "Controle vibra: %s" % ("sim" if casa.ajustes.vibra else "não")
		"painel": return "Painel do mapa: %s" % ("sempre à vista" if casa.ajustes.painel else "some sozinho")
		"ritmo": return "Ritmo dos golpes: %s" % RITMOS[casa.ajustes.ritmo]
		"treme": return "Tela treme e pisca: %s" % ("sim" if casa.ajustes.treme else "não")
	return q
static func girar(casa: Principal, q: String) -> void:
	casa.ajustes[q] = (casa.ajustes[q] + 1) % 3 if q in ["una", "ritmo"] else not casa.ajustes[q]
	casa.aplicar_ajustes()

func _input(ev: InputEvent) -> void:
	if _saindo: get_viewport().set_input_as_handled(); return
	if ev.is_action_pressed("voltar") or ev.is_action_pressed("caderno"): get_viewport().set_input_as_handled(); sair()

func sair() -> void:
	if _saindo: return
	_saindo = true; _caixa.visible = false; get_node("Fundo").color.a = 0.2
	for i in 3:
		_conta = 3 - i; queue_redraw(); Som.toque("foco", 1.0 + i * 0.2)
		await get_tree().create_timer(0.32).timeout
	fechou.emit()

func _draw() -> void:
	if _conta == 0: return
	var f: Font = Estilo.titulo(); var t := str(_conta); var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 120).x
	var o := size / 2 + Vector2(-w / 2, 20); draw_string_outline(f, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 120, 28, Estilo.TINTA); draw_string(f, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 120, Estilo.SOL)

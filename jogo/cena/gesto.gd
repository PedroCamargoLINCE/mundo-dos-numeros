class_name Gesto
extends Control
## A mão de quem joga dentro de uma cena (comando `gesto`). Nunca se perde e nunca se erra: a cena só espera você.
## `gesto segura [segundos]`: apertar e não largar (um abraço, uma mão). Largou, volta devagar.
## `gesto passo c/b/e/d`: a história para até você andar. O passo é seu.
## `gesto danca [passos]`: um lado de cada vez, no tempo da valsa. Quem não aperta é levado. De quatro em quatro passos volta ao lugar.

signal pronto
const LADOS := { "c": Vector2.UP, "b": Vector2.DOWN, "e": Vector2.LEFT, "d": Vector2.RIGHT }
const LEVA := 1.5 ## na dança, depois disso o par leva você
var casa: Principal
var tipo := ""
var dura := 1.4
var lado := Vector2.DOWN
var passos := 8
var forca := 0.0 ## quanto do abraço já foi (0 a 1)
var _tecla: Tecla
var _bate := 0.0
var _t := 0.0
var _solta := false ## a tecla que passou a fala anterior não vale: tem de largar antes
var _feito := false

static func fazer(c: Principal, a: Array) -> void:
	var g := Gesto.new(); g.casa = c; g.tipo = a[0]
	match g.tipo:
		"segura": g.dura = float(a[1]) if a.size() > 1 else 1.4
		"passo": g.lado = LADOS[a[1]]
		"danca": g.passos = int(a[1]) if a.size() > 1 else 8
	c.frente.add_child(g); await g.pronto; g.queue_free()

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	if tipo == "danca": lado = Vector2.RIGHT
	_tecla = Tecla.criar("confirmar" if tipo == "segura" else "andar"); add_child(_tecla); _tecla.scale = Vector2.ZERO
	if tipo != "segura": _tecla.lado = lado
	_por()

## Perto de quem você é; com uma ilustração aberta, embaixo dela.
func _por() -> void:
	var p := Vector2(size.x / 2, size.y - 96)
	if casa.quadro_ == null and casa.palco.eu != null: p = casa.palco.eu.get_global_transform_with_canvas().origin + Vector2(0, 58 if tipo == "segura" else 84)
	_tecla.position = p.clamp(Vector2(90, 90), size - Vector2(90, 70))

func _process(d: float) -> void:
	if _feito: return
	_t += d; _por(); queue_redraw()
	var mexe := Input.get_vector("esquerda", "direita", "cima", "baixo", 0.4)
	if mexe == Vector2.ZERO and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and tipo != "segura": mexe = lado
	var aperta := Input.is_action_pressed("confirmar") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if not _solta: _solta = not aperta and mexe == Vector2.ZERO; return
	match tipo:
		"segura": _segurar(d, aperta)
		"passo": if mexe != Vector2.ZERO: _fim()
		"danca": _dancar(mexe)

func _segurar(d: float, aperta: bool) -> void:
	forca = clampf(forca + d / (dura if aperta else -dura * 1.6), 0, 1)
	if casa.quadro_ != null: casa.quadro_.pivot_offset = size / 2; casa.quadro_.scale = Vector2.ONE * (1 + 0.05 * smoothstep(0, 1, forca))
	if not aperta: _bate = 0.0; return
	_bate -= d
	if _bate <= 0: _bate = lerpf(0.75, 0.5, forca); Som.toque("coracao", 0.85, 0.35 + 0.4 * forca); Controle.vibrar(0.15, 0.4 * forca, 0.1)
	if forca >= 1: _fim()

func _dancar(mexe: Vector2) -> void:
	if _t < 0.35 or mexe == Vector2.ZERO and _t < LEVA: return
	var eu := casa.palco.eu; var de := eu.position; _t = 0.0; passos -= 1
	var t := create_tween(); t.tween_property(eu, "position", de + lado * 26, 0.22).set_trans(Tween.TRANS_SINE); t.parallel().tween_property(eu, "rotation", lado.x * 0.12, 0.22)
	Som.toque("passo_calcada%d" % (1 + passos % 4), 1.0, 0.7)
	if passos <= 0: await t.finished; _fim(); return
	lado = { Vector2.RIGHT: Vector2.UP, Vector2.UP: Vector2.LEFT, Vector2.LEFT: Vector2.DOWN, Vector2.DOWN: Vector2.RIGHT }[lado]; _tecla.lado = lado; _solta = false

func _fim() -> void:
	_feito = true; _tecla.some = true; forca = 1.0; queue_redraw()
	if casa.quadro_ != null: create_tween().tween_property(casa.quadro_, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)
	if tipo == "danca": var eu := casa.palco.eu; create_tween().tween_property(eu, "rotation", 0.0, 0.2)
	await get_tree().create_timer(0.35).timeout; pronto.emit()

## O anel que enche em volta da tecla: a mesma cor do coração, sem número.
func _draw() -> void:
	if tipo != "segura" or _feito: return
	var o := _tecla.position + Vector2(0, 4)
	draw_arc(o, 38, 0, TAU, 48, Color(Estilo.TINTA, 0.35), 10, true)
	if forca > 0: draw_arc(o, 38, -PI / 2, -PI / 2 + TAU * forca, 48, Estilo.TINTA, 12, true); draw_arc(o, 38, -PI / 2, -PI / 2 + TAU * forca, 48, Estilo.CORAL, 7, true)

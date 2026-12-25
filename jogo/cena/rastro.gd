class_name Rastro
extends Node
## A perseguição no corpo: o coração bate mais depressa quanto mais perto está quem corre atrás de você,
## a borda da tela pulsa junto, a câmera se afasta para você ver por onde fugir e o controle treme.

const LONGE := 620.0 ## a partir daqui o coração se acalma
const PERTO := 90.0

var palco: Palco
var medo := 0.0 ## 0 a 1
var _bate := 0.0
var _pulso := 0.0
var _borda := ColorRect.new()
var _zoom := 0.0

func _ready() -> void:
	var c := CanvasLayer.new(); c.layer = 4; add_child(c); c.add_child(_borda)
	_borda.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _borda.mouse_filter = Control.MOUSE_FILTER_IGNORE; _borda.visible = false
	_borda.material = ShaderMaterial.new(); _borda.material.shader = preload("res://cena/borda.gdshader")

## Esquece a câmera do mapa anterior.
func novo_mapa() -> void: medo = 0.0; _zoom = 0.0; _borda.visible = false

func distancia() -> float:
	var r := INF
	for i in palco.nos:
		var c: Dictionary = palco.m.coisas[i]
		if c.tipo == "bicho" and c.has("corre") and c.get("viu", false) and c.pausa <= 0 and palco.m.ativa(c): r = minf(r, palco.nos[i].position.distance_to(palco.eu.position))
	return r

func _process(d: float) -> void:
	if palco.m == null or palco.eu == null or not palco.visible: medo = 0.0; _borda.visible = false; return
	var quer := 0.0 if palco.m.ocupado or palco.travado else clampf(inverse_lerp(LONGE, PERTO, distancia()), 0, 1)
	medo = move_toward(medo, quer, d * (2.5 if quer > medo else 0.6))
	_pulso = move_toward(_pulso, 0, d * 3.2)
	if medo > 0.05:
		_bate -= d
		if _bate <= 0:
			_bate = lerpf(0.95, 0.34, medo); _pulso = 1.0
			Som.toque("coracao", 1.0 + medo * 0.12, 0.35 + medo * 0.65); Controle.vibrar(0.0, 0.25 + medo * 0.4, 0.07)
	_borda.visible = medo > 0.02
	if _borda.visible: _borda.material.set_shader_parameter("forca", medo * (0.35 + 0.65 * _pulso))
	var z := 0.14 * smoothstep(0.0, 0.5, medo)
	if palco.zoom_base > 1.0: z = 0.0 # lugar pequeno já cabe inteiro
	if z != _zoom: _zoom = move_toward(_zoom, z, d * 0.16); palco.camera.zoom = Vector2.ONE * palco.zoom_base * (1.0 - _zoom)

class_name ClaraoNo
extends ColorRect
## A nevasca na tela (regras em nucleo/clarao.gd): um pano branco por cima do mapa, furado onde há sombra.
## As sombras seguem os bonecos de verdade, então acompanham quem anda com a lanterna.

const FOLGA := 1400.0
var palco
var raio_meu := 0.0

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; visible = false
	material = ShaderMaterial.new(); material.shader = preload("res://cena/clarao.gdshader")

func preparar(p) -> void:
	palco = p; visible = Clarao.vale(p.m)
	if not visible: return
	var g: Array = p.m.mapa().grade
	position = Vector2(-FOLGA, -FOLGA); size = Vector2(g[0].length(), g.size()) * Palco.T + Vector2(FOLGA, FOLGA) * 2
	material.set_shader_parameter("origem", position)
	material.set_shader_parameter("frio", Color(p.p.get("agua", "#c7e0ff")).lerp(Color.WHITE, 0.55))
	material.set_shader_parameter("tinta", Color(p.p.tinta))
	raio_meu = Clarao.LANTERNA if Clarao.com_lanterna(p.m) else Clarao.SEM_NADA
	_process(0.0)

func _process(d: float) -> void:
	if not visible or palco == null or palco.m == null or palco.eu == null: return
	var m: Mundo = palco.m
	raio_meu = move_toward(raio_meu, Clarao.LANTERNA if Clarao.com_lanterna(m) else Clarao.SEM_NADA, d * 3.0) # ganhar a lanterna abre a sombra aos poucos
	var s: Array[Vector3] = [_s(palco.eu.position, raio_meu)]
	for i in palco.nos:
		var c: Dictionary = m.coisas[i]
		if c.has("escuro") and m.ativa(c) and s.size() < 16: s.append(_s(palco.nos[i].position, float(c.escuro)))
	var n := s.size()
	while s.size() < 16: s.append(Vector3.ZERO)
	material.set_shader_parameter("sombra", s); material.set_shader_parameter("quantas", n)
func _s(pe: Vector2, raio: float) -> Vector3: return Vector3(pe.x, pe.y - 26, raio * Palco.T)

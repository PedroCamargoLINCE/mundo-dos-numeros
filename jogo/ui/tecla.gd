class_name Tecla
extends Node2D
## Uma tecla (ou botão do controle) desenhada no mundo, na hora em que ela serve. Afunda sozinha, como quem mostra.
## A origem é o centro da tecla.

var acao := "confirmar"
var lado := Vector2.ZERO ## nas setas: se só uma serve agora, é ela que afunda
var botao := MOUSE_BUTTON_LEFT ## para quem está só com o mouse, qual botão faz isto aqui
var some := false ## já aprendeu: encolhe e vai embora
var _t := 0.0
var _abre := 0.0

static func criar(qual: String, onde := Vector2.ZERO) -> Tecla:
	var n := Tecla.new(); n.acao = qual; n.position = onde; n.z_index = 60
	return n

func _process(d: float) -> void:
	_t += d; _abre = move_toward(_abre, 0.0 if some else 1.0, d * 6)
	if some and _abre == 0: queue_free(); return
	scale = Vector2.ONE * (_abre * (2 - _abre)); queue_redraw()

func _draw() -> void:
	var aperta := smoothstep(0.55, 0.62, fmod(_t, 1.0)) - smoothstep(0.82, 0.9, fmod(_t, 1.0))
	if acao == "andar" and Controle.no_controle: _alavanca(); return
	if Controle.no_mouse and acao in ["andar", "confirmar"]: _rato(aperta); return
	if acao == "andar":
		var vez := int(_t * 2.2) % 4
		if lado != Vector2.ZERO: vez = [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT].find(lado) if fmod(_t, 0.7) < 0.45 else -1
		for i in 4:
			var o: Vector2 = [Vector2(0, -34), Vector2(34, 0), Vector2(0, 0), Vector2(-34, 0)][i]
			_quadrada(o, Vector2(30, 28), 1.0 if i == vez else 0.0)
			var od := o + Vector2(0, 5.0 if i == vez else 0.0)
			if Controle.letras and Controle.letra(i) != "": draw_string(Estilo.titulo(), od + Vector2(-15, 7), Controle.letra(i).left(3), HORIZONTAL_ALIGNMENT_CENTER, 30, 18, Estilo.TINTA)
			else: _seta(od, [-PI / 2, 0.0, PI / 2, PI][i])
		return
	var t := Controle.nome(acao); var f: Font = Estilo.titulo()
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
	if Controle.no_controle:
		draw_circle(Vector2(0, 5), 20, Estilo.TINTA, true, -1, true); draw_circle(Vector2(0, aperta * 4), 20, Estilo.TINTA, true, -1, true); draw_circle(Vector2(0, aperta * 4), 16, Estilo.SOL, true, -1, true)
	else: _quadrada(Vector2.ZERO, Vector2(maxf(32, w + 20), 32), aperta)
	draw_string(f, Vector2(-w / 2, 7 + aperta * 4), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Estilo.TINTA)

func _quadrada(o: Vector2, tam: Vector2, aperta: float) -> void:
	draw_style_box(Estilo.caixa(Estilo.TINTA, 8, 0, 0, 0), Rect2(o - tam / 2 + Vector2(-3, 0), tam + Vector2(6, 9)))
	draw_style_box(Estilo.caixa(Estilo.SOL if aperta > 0.5 else Estilo.PAPEL, 8, 0, 3, 0), Rect2(o - tam / 2 + Vector2(0, aperta * 5), tam))
func _seta(o: Vector2, a: float) -> void:
	var d := Vector2.from_angle(a); draw_colored_polygon(PackedVector2Array([o + d * 8, o - d * 5 + d.orthogonal() * 7, o - d * 5 - d.orthogonal() * 7]), Estilo.TINTA)
## Um mouse com o botão que serve aceso. Para andar, ele fica apertado e o mouse vai para o lado certo.
func _rato(aperta: float) -> void:
	var o := Vector2.ZERO
	if acao == "andar": o = (lado * 16 * smoothstep(0.1, 0.4, fmod(_t, 0.7))) if lado != Vector2.ZERO else Vector2.from_angle(_t * 4) * 8; aperta = 1.0
	draw_style_box(Estilo.caixa(Estilo.TINTA, 21, 0, 0, 0), Rect2(o - Vector2(20, 27), Vector2(40, 54)))
	draw_style_box(Estilo.caixa(Estilo.PAPEL, 17, 0, 0, 0), Rect2(o - Vector2(16, 23), Vector2(32, 46)))
	var x := -8.0 if botao == MOUSE_BUTTON_LEFT else 8.0
	draw_style_box(Estilo.caixa(Estilo.CORAL if aperta > 0.5 else Estilo.SOL, 6, 0, 0, 0), Rect2(o + Vector2(x - 6, -19), Vector2(12, 17)))
	draw_line(o + Vector2(0, -23), o + Vector2(0, -2), Estilo.TINTA, 3); draw_line(o + Vector2(-16, -1), o + Vector2(16, -1), Estilo.TINTA, 3)
func _alavanca() -> void:
	var o := Vector2.from_angle(_t * 4) * 9 if lado == Vector2.ZERO else lado * 13 * smoothstep(0.1, 0.3, fmod(_t, 0.7))
	draw_circle(Vector2.ZERO, 26, Estilo.TINTA, true, -1, true); draw_circle(Vector2.ZERO, 22, Estilo.PAPEL, true, -1, true); draw_circle(o, 14, Estilo.TINTA, true, -1, true); draw_circle(o, 10, Estilo.SOL, true, -1, true)

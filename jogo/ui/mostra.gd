class_name Mostra
extends Control
## Um sinal mostrado em vez de explicado: você faz a conta em alguém, de novo e de novo, sem uma palavra.

const VOLTA := 2.7
var sinal := "−"
var _t := 0.0
var _eu: Pessoa
var _par: Pessoa ## quem faz conluio com você
var _outro: Pessoa
var _era := Vector3i.ZERO
var _fica := Vector3i.ZERO
var _soma := Vector3i.ZERO ## o resultado do conluio
var _bateu := false

## v é o seu número agora: a conta mostrada é uma que você poderia fazer.
static func criar(s: String, v: Vector3i) -> Mostra:
	var n := Mostra.new(); n.sinal = s; n.mouse_filter = MOUSE_FILTER_IGNORE
	var p: Dictionary = Paletas.TODAS.vila; var eu: Vector3i = v if N.inteiro(v) and v.x > 0 and v.x < 100 else N.de(2)
	match s:
		"−": n._era = N.de(eu.x + 3)
		"+": n._era = N.de(4)
		"×": n._era = N.de(3)
		"÷": eu = N.de(maxi(eu.x, 2)); n._era = N.de(eu.x * 3)
		"^", "√": eu = N.de(2); n._era = N.de(3) if s == "^" else N.de(9)
		"=": n._era = eu
		"conluio": n._soma = N.de(eu.x + 5); n._era = N.de(n._soma.x + 2)
	n._fica = n._era if s == "=" else N.operar(n._era, "−", n._soma).valor if s == "conluio" else N.operar(n._era, s, eu).valor
	n._eu = Pessoa.criar(Gente.HEROIS.voce.merged({ "valor": eu }, true), p, 118); n._outro = Pessoa.criar({ "valor": n._era, "cor": "cor3" }, p, 118)
	if s == "conluio": n._par = Pessoa.criar(Gente.HEROIS.cinco, p, 118); n.add_child(n._par)
	n.add_child(n._eu); n.add_child(n._outro); n._eu.olhar = Vector2(1, 0); n._outro.olhar = Vector2(-1, 0)
	return n

func _process(d: float) -> void:
	_t += d
	if _t >= VOLTA: _t -= VOLTA; _bateu = false; _outro.valor = _era
	var vai := smoothstep(0.55, 0.95, _t); var volta := smoothstep(2.25, 2.6, _t)
	if sinal == "=": # não bate: encosta, e os dois ficam
		var k := vai * (1 - volta); _eu.position.x = lerpf(-130, -46, k); _outro.position.x = lerpf(130, 46, k); _eu.danca = k > 0.9; _outro.danca = k > 0.9
	else:
		_outro.position.x = 150; _eu.position.x = -150
		if _par != null: _eu.position.x = lerpf(-215, -170, vai * (1 - volta)); _par.position.x = lerpf(-70, -115, vai * (1 - volta))
		if _t > 1.15 and not _bateu:
			_bateu = true; _outro.valor = _fica; _outro.brilho = 1.0
			var w := create_tween(); w.tween_property(_outro, "brilho", 0.0, 0.3); w.parallel().tween_property(_outro, "estica", Vector2(1.25, 0.75), 0.07); w.tween_property(_outro, "estica", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_outro.modulate.a = 1.0 if sinal == "=" else 1 - smoothstep(2.5, 2.68, _t) if _t > 2 else smoothstep(0.0, 0.18, _t)
	queue_redraw()

func _draw() -> void:
	var f: Font = Estilo.titulo()
	if sinal == "=":
		var k := smoothstep(0.85, 1.05, _t) * (1 - smoothstep(2.2, 2.4, _t))
		if k > 0: _letra(f, "=", Vector2(0, -150 - 12 * k), int(58 * k), Estilo.SOL)
		return
	if _t < 0.6 or _t > 1.2: return
	var x := smoothstep(0.85, 1.15, _t); var de := Vector2(-142 if _par != null else -110, -62); var o := de.lerp(Vector2(130, -62), x * x)
	var s := "−" if sinal == "conluio" else sinal
	_letra(f, s + N.texto(_soma if _par != null else _eu.valor), o + Vector2(0, -46 * sin(PI * x)), int(50 * smoothstep(0.6, 0.75, _t)), Estilo.PAPEL)

func _letra(f: Font, t: String, o: Vector2, tam: int, cor: Color) -> void:
	if tam < 2: return
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x; var q := o + Vector2(-w / 2, tam * 0.36)
	draw_string_outline(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 14, Estilo.TINTA); draw_string(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)

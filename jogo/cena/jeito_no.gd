class_name JeitoNo
extends Node2D
## O que se vê do jeito de cada um (regras em nucleo/jeito.gd): a Meia entrando na fresta, a pilha caindo perto do Treze,
## e o azar dele no mapa: o gato preto cruza, a ronda tropeça e fica um tempo no chão.

var palco
var solto = null ## quem saiu da fila para fazer o que só ele faz; enquanto isso não segue ninguém

func _de(quem: String):
	var k: int = palco.m.e.grupo.find(quem) - 1
	return palco.atras[k] if k >= 0 and k < palco.atras.size() and is_instance_valid(palco.atras[k]) else null

func _process(d: float) -> void:
	if palco == null or palco.m == null: return
	for i in palco.nos:
		var c: Dictionary = palco.m.coisas[i]
		if c.tipo != "bicho" or not palco.nos[i] is Pessoa: continue
		var n: Pessoa = palco.nos[i]
		n.rotation = lerp_angle(n.rotation, 1.45 if Jeito.caido(c) else 0.0, 1.0 - exp(-14.0 * d))

func _andar(n: Pessoa, para: Vector2, vel := 300.0) -> void:
	n.andando = true
	while is_instance_valid(n) and n.position.distance_to(para) > 3:
		n.olhar = (para - n.position).normalized(); n.position = n.position.move_toward(para, vel * get_process_delta_time())
		await get_tree().process_frame
	if is_instance_valid(n): n.andando = false

## A Meia vai até a fresta, entra, demora, volta. O Treze chega perto e a coisa vem abaixo.
func fazer(c: Dictionary, quem: String) -> void:
	var n = _de(quem); var alvo: Node2D = palco.nos.get(palco.m.coisas.find(c))
	var onde := Palco.pe(c.x, c.y)
	if n == null:
		Som.toque("passa"); await get_tree().create_timer(0.5).timeout; return
	solto = n
	var volta: Vector2 = n.position
	var perto: Vector2 = palco.eu.position + (onde - palco.eu.position).orthogonal().normalized() * 34.0
	if quem == "meia":
		await _andar(n, perto); await _andar(n, onde.lerp(palco.eu.position, 0.35))
		n.olhar = (onde - n.position).normalized(); Som.toque("passa", 1.3, 0.7)
		var t := create_tween(); t.tween_property(n, "scale", Vector2(0.08, 1.0), 0.18); t.parallel().tween_property(n, "position", onde + Vector2(0, -6), 0.18); t.tween_property(n, "modulate:a", 0.0, 0.08)
		await t.finished
		await get_tree().create_timer(0.9).timeout
		Som.toque("pega", 1.1, 0.8)
		t = create_tween(); t.tween_property(n, "modulate:a", 1.0, 0.06); t.tween_property(n, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(n, "position", onde.lerp(palco.eu.position, 0.35), 0.2)
		await t.finished
	else:
		for lado in [Vector2(-56, 0), Vector2(56, 0)]: # ele para do lado da coisa, se houver chão
			var q: Vector2 = onde + lado
			if palco.m.livre(Vector2i(floori(q.x / Palco.T), floori(q.y / Palco.T)), true): perto = q; break
		await _andar(n, perto)
		n.olhar = (onde - n.position).normalized()
		if alvo != null:
			var t := create_tween()
			for k in 5: t.tween_property(alvo, "rotation", 0.07 * (1 if k % 2 else -1), 0.07)
			t.tween_callback(func(): Som.toque("parede", 1.2, 0.8))
			t.tween_property(alvo, "rotation", 1.5 * signf(onde.x - n.position.x + 0.01), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			if c.has("some"): t.tween_property(alvo, "modulate:a", 0.0, 0.25)
			await t.finished
			palco.poeira.solta(onde, Vector2.UP, 8)
		var p := create_tween(); p.tween_property(n, "estica", Vector2(1.08, 0.9), 0.07); p.tween_property(n, "estica", Vector2.ONE, 0.18)
		await get_tree().create_timer(0.35).timeout
	await _andar(n, volta)
	solto = null

## O azar do Treze: o Bernardo cruza na frente da ronda, ela cai, e ele pede desculpa de longe.
func tombo(c: Dictionary) -> void:
	var n: Node2D = palco.nos.get(palco.m.coisas.find(c))
	if n == null: return
	Som.toque("cai", 1.1, 0.8)
	var g := Gato.new(); g.tinta = Color(palco.p.tinta); g.z_index = 30; add_child(g)
	var lado := Vector2(-(palco.eu.position - n.position).y, (palco.eu.position - n.position).x).normalized()
	if lado == Vector2.ZERO: lado = Vector2.RIGHT
	var meio: Vector2 = n.position.lerp(palco.eu.position, 0.5)
	g.position = meio - lado * 150; g.scale.x = 1.0 if lado.x >= 0 else -1.0
	var t := create_tween(); t.tween_property(g, "position", meio + lado * 220, 0.55); t.tween_callback(g.queue_free)
	palco.poeira.solta(n.position, Vector2.UP, 5)
	var treze = _de("treze")
	if treze == null: return
	var l := Estilo.rotulo("Desculpa.", 22, Color.WHITE, Estilo.titulo())
	l.add_theme_constant_override("outline_size", 10); l.add_theme_color_override("font_outline_color", Color(palco.p.tinta)); l.position = Vector2(-44, -150); l.z_index = 30; treze.add_child(l)
	var f := create_tween(); f.tween_property(l, "position:y", -172.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); f.tween_interval(1.1); f.tween_property(l, "modulate:a", 0.0, 0.3); f.tween_callback(l.queue_free)

## O Bernardo. Tem mais medo do que vocês.
class Gato extends Node2D:
	var tinta := Color.BLACK
	func _process(_d: float) -> void: queue_redraw()
	func _draw() -> void:
		var k := sin(Time.get_ticks_msec() / 45.0)
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.3)); draw_circle(Vector2(0, 0), 20, Color(tinta, 0.17)); draw_set_transform(Vector2.ZERO)
		draw_line(Vector2(-16, -16), Vector2(14, -18), tinta, 15, true) # corpo
		draw_circle(Vector2(19, -24), 9.5, tinta, true, -1, true) # cabeça
		draw_colored_polygon(PackedVector2Array([Vector2(12, -30), Vector2(15, -41), Vector2(20, -31)]), tinta); draw_colored_polygon(PackedVector2Array([Vector2(20, -31), Vector2(25, -41), Vector2(27, -29)]), tinta)
		draw_polyline(PackedVector2Array([Vector2(-20, -17), Vector2(-30, -24), Vector2(-31, -38 + k * 2)]), tinta, 5, true) # rabo
		for x in [-14.0, -6.0, 6.0, 13.0]: draw_line(Vector2(x, -12), Vector2(x + k * 9 * (1 if x < 0 else -1), 0), tinta, 4.5, true)
		draw_circle(Vector2(22, -25), 2.4, Estilo.SOL, true, -1, true)

class_name ViolaNo
extends Node2D
## O que se vê e se ouve da viola do Cinco no mapa (regras em nucleo/viola.gd): ele para e toca onde o estalo pegou,
## os números da música sobem, quem ouve balança. Nas primeiras vezes, um selo ao lado da sua cabeça lembra do estalo
## quando há ronda por perto. Quem toca parado no mapa (toca=1) solta os mesmos números.

const TEMA := "112358" ## um mais um, e daí em diante

var palco
var selo := false
var tinta := Color.BLACK
var _notas: Array[Dictionary] = []
var _solta := 0.0
var _k := 0
var _tocava := false
var _som := AudioStreamPlayer.new()
var _abafa: Tween

func _ready() -> void:
	add_child(_som)
	if AudioServer.get_bus_index("Musica") >= 0: _som.bus = "Musica" # o volume da música do jogo vale para a viola também

## O Cinco que anda atrás de você, ou null.
func cinco():
	if palco == null or palco.m == null: return null
	var k: int = palco.m.e.grupo.find("cinco") - 1
	return palco.atras[k] if k >= 0 and k < palco.atras.size() and is_instance_valid(palco.atras[k]) else null

## Enquanto toca, ele não segue ninguém.
func segura(n) -> bool: return _tocava and n == cinco()

func _process(d: float) -> void:
	if palco == null or palco.m == null or palco.eu == null:
		if _tocava: _tocava = false; _ligar(false) # saiu do jogo no meio da música
		return
	var m: Mundo = palco.m; var v: Viola = m.viola; var n = cinco()
	var toca: bool = v.tocando() and n != null
	_solta -= d
	var vez := _solta <= 0
	if vez: _solta = 0.19 # meio tempo da música
	if toca:
		var para := Palco.pe(v.onde.x, v.onde.y)
		n.andando = n.position.distance_to(para) > 3
		n.position = n.position.move_toward(para, 420.0 * d)
		n.olhar = (para - n.position).normalized() if n.andando else Vector2(0, 1)
		if vez and not n.andando: _nota(n.position)
	if toca != _tocava:
		_tocava = toca; _ligar(toca)
		if n != null and not toca: n.danca = palco.danca
	for i in palco.nos:
		var c: Dictionary = m.coisas[i]
		if not c.tipo in ["npc", "loja", "bicho"] or not palco.nos[i] is Pessoa: continue
		var fixo: bool = c.has("toca") and m.ativa(c)
		palco.nos[i].danca = palco.danca or fixo or (toca and not n.andando and (v.ouvindo(i) or c.has("ouve")))
		if fixo and vez and palco.nos[i].position.distance_to(palco.eu.position) < 900: _nota(palco.nos[i].position)
	if toca: n.danca = not n.andando
	for q in _notas: q.t += d; q.p += q.v * d; q.v.x *= 1.0 - d
	_notas = _notas.filter(func(q): return q.t < 1.3)
	_selo(m, toca)
	queue_redraw()

func _nota(de: Vector2) -> void:
	_k += 1
	if _k % 2 == 0 and _k % 10 != 0: return # cinco por quatro: nem todo meio tempo tem nota
	_notas.append({ "p": de + Vector2((-24 if _k % 4 < 2 else 12) + randf_range(-6, 6), -100), "v": Vector2((-30 if _k % 4 < 2 else 30) + randf_range(-10, 10), -52), "t": 0.0, "s": TEMA[(_k / 2) % TEMA.length()] })

func _ligar(sim: bool) -> void:
	if _abafa != null: _abafa.kill()
	if sim:
		var arq := "res://som/m_ponteio.ogg"
		if ResourceLoader.exists(arq) and Som.no != null:
			var s = load(arq); s.loop = true; _som.stream = s; _som.volume_db = 0.0; _som.play()
		_abafar(0.25)
	else:
		_abafa = create_tween(); _abafa.tween_property(_som, "volume_db", -60.0, 0.5); _abafa.tween_callback(_som.stop)
		_abafar(1.0)

## A música do lugar recua para a viola tocar por cima. Quem sabe fazer isso é o maestro (som/maestro.gd, da frente de música).
func _abafar(q: float) -> void:
	if Som.maestro != null and Som.maestro.has_method("abafar"): Som.maestro.call("abafar", q)

## O selo: só enquanto a mão ainda não pegou o costume, e só quando serviria.
func _selo(m: Mundo, toca: bool) -> void:
	tinta = Color(palco.p.tinta)
	selo = not toca and not m.ocupado and not palco.travado and m.v("violas") < 3 and Viola.pode(m) and m.viola.folego == 0 and m.ao_lado() == null \
		and m.coisas.any(func(c): return c.tipo == "bicho" and not c.has("corre") and not c.has("manso") and m.ativa(c) and Viola.longe(c, m.aqui()) <= Viola.ATRAI)

func _draw() -> void:
	var f: Font = Estilo.titulo()
	for q in _notas:
		var a := clampf(1.0 - (q.t - 0.8) / 0.5, 0.0, 1.0) * clampf(q.t / 0.12, 0.0, 1.0)
		var tam := 30
		draw_string_outline(f, q.p, q.s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 9, Color(1, 1, 1, a)); draw_string(f, q.p, q.s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(tinta, a))
	if not selo: return
	var n = cinco()
	if n == null: return
	var o: Vector2 = n.position + Vector2(0, -126 + sin(Time.get_ticks_msec() / 220.0 + 2.1) * 3.0) # em cima dele: é ele que vai tocar
	draw_circle(o, 19, tinta, true, -1, true); draw_circle(o, 15.5, Color("#fff6da"), true, -1, true)
	estalo(self, o + Vector2(-2, 3), tinta, 0.5)
	var q := o + Vector2(15, 13)
	draw_circle(q, 10.5, tinta, true, -1, true); draw_string(f, q + Vector2(-5.5, 6), Controle.curto("voltar"), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)

## A luva estalando os dedos: o punho, o polegar no dedo do meio e três risquinhos de barulho.
static func estalo(n: CanvasItem, o: Vector2, tinta: Color, e := 1.0) -> void:
	for k in [[tinta, 3.2], [Color.WHITE, 0.0]]:
		var g: float = k[1] * e
		n.draw_line(o + Vector2(-5, 13) * e, o + Vector2(5, 13) * e, k[0], 10 * e + g * 2, true)
		n.draw_circle(o + Vector2(0, 3) * e, 11.0 * e + g, k[0], true, -1, true)
		n.draw_line(o + Vector2(-2, -3) * e, o + Vector2(3, -17) * e, k[0], 5.6 * e + g * 2, true); n.draw_circle(o + Vector2(3, -17) * e, 2.8 * e + g, k[0], true, -1, true)
		n.draw_line(o + Vector2(8, 3) * e, o + Vector2(7, -12) * e, k[0], 6.0 * e + g * 2, true); n.draw_circle(o + Vector2(7, -12) * e, 3.0 * e + g, k[0], true, -1, true)
	for a in [-0.5, 0.15, 0.8]:
		var r := Vector2.RIGHT.rotated(a - 1.1)
		n.draw_line(o + Vector2(8, -16) * e + r * 9 * e, o + Vector2(8, -16) * e + r * 17 * e, tinta, 3.0 * e, true)

class_name Miras
extends Node2D
## Cada um acerta no tempo do seu jeito. A conta anda em passo(), sem depender da tela; o desenho fica embaixo.
## Você usa o anel de sempre (Luta._mirar). Cinco bate no três e no cinco. Meia bate em duas metades.
## Treze segura e solta. O anel do Menos Quatro abre em vez de fechar. Quando a conta é com a Una, não há anel: ela grita e você confia.

const JANELA := 0.09
const FALA := {
	"cinco": "Comigo é no compasso. Um, dois, *três*, quatro, *cinco*. Todo mundo erra o cinco.",
	"meia": "Eu bato em duas prestações. A primeira não vale nada sem a segunda.",
	"treze": "Eu puxo a vassoura até lá atrás… *seguro*… e solto. Desculpa. Já estou pedindo antes.",
	"menosQuatro": "Eu chego na hora.",
	"una": "Não olha para anel nenhum. Quando eu gritar, você bate.",
}
const GRITOS := { "cinco": ["NO COMPASSO!", "OLHA A PALMA!"], "meia": ["DUAS METADES!", "FECHOU A CONTA!"], "treze": ["VARRIDO!", "DESCULPA!"], "menosQuatro": ["COBRADO!", "NA HORA!"], "una": ["ISSO!", "VIU SÓ?"] }

var quem := ""
var t := 0.0
var alvos: Array = [] ## os instantes certos
var notas: Array = [] ## um por alvo: "", "mosca" ou "errou"
var dura := 1.0
var segurando := -1.0 ## desde quando (Treze)
var soltou := false
var batidas: Array = [] ## só para o som e o desenho: os tempos do compasso
var primeira := false
var muda := false ## a Una antes de ter voz: o grito é um rabisco
var _tocou := 0

static func tem(id: String) -> bool: return FALA.has(id)
static func criar(id: String, sorte := 0.5) -> Miras:
	var m := Miras.new(); m.quem = id
	match id:
		"cinco": m.batidas = [0.24, 0.45, 0.66, 0.87, 1.08]; m.alvos = [0.66, 1.08]
		"meia": m.alvos = [0.5, 0.86]
		"treze": m.alvos = [0.95]
		"menosQuatro": m.alvos = [0.78]
		"una": m.alvos = [0.5 + 0.5 * sorte]
	m.notas = m.alvos.map(func(_a): return ""); m.dura = m.alvos[-1] + (0.42 if id == "una" else JANELA + 0.02)
	return m

func ritmo() -> float: return 0.55 if primeira else 1.0
## Quanto tempo de relógio leva para quem foi lançado chegar junto com a última batida.
func chega() -> float: return alvos[-1] / ritmo()
func acabou() -> bool: return t >= dura or notas.all(func(n): return n != "")
func quantos() -> int: return notas.count("mosca")
func cheio() -> bool: return quantos() == alvos.size()
## apertou: neste instante; segura: a tecla está embaixo.
func passo(d: float, apertou: bool, segura: bool) -> void:
	t += d
	if quem == "treze":
		if apertou and segurando < 0: segurando = t
		if segurando >= 0 and not segura and not soltou:
			soltou = true; notas[0] = "mosca" if absf(t - alvos[0]) <= JANELA + 0.02 and t - segurando > 0.2 else "errou"
		return
	for k in alvos.size():
		if notas[k] == "" and t > alvos[k] + _depois(): notas[k] = "errou"
	if not apertou or t < 0.12: return
	var k := notas.find("")
	if k < 0: return
	# apertar antes da hora gasta aquela batida
	if quem == "una": notas[k] = "mosca" if t - alvos[k] >= 0.05 else "errou"
	elif absf(t - alvos[k]) <= JANELA: notas[k] = "mosca"
	elif alvos[k] - t < 0.2: notas[k] = "errou"
func _depois() -> float: return 0.4 if quem == "una" else JANELA

# ---------- a tela ----------
func _process(_d: float) -> void:
	while _tocou < batidas.size() and t >= batidas[_tocou]:
		Som.toque("nota", [1.0, 1.12, 1.5, 1.26, 2.0][_tocou], 0.9 if batidas[_tocou] in alvos else 0.45); _tocou += 1
	queue_redraw()
func _cor(k: int) -> Color: return { "": Color(Estilo.CORAL), "mosca": Estilo.SOL, "errou": Color("#9aa5c8") }[notas[k]]
func _arco(r: float, a: float, b: float, cor: Color, g := 6.0) -> void: draw_arc(Vector2.ZERO, r, a, b, 40, Color(Estilo.TINTA, 0.9), g + 5, true); draw_arc(Vector2.ZERO, r, a, b, 40, cor, g, true)
func _draw() -> void:
	match quem:
		"cinco":
			for k in 5:
				var forte: bool = batidas[k] in alvos; var o := Vector2(-104 + k * 52, -8 - 26 * sin(PI * k / 4.0)); var r := 17.0 if forte else 8.0
				var cor := Color.WHITE if not forte else _cor(alvos.find(batidas[k])); var perto := maxf(0, 1 - absf(t - batidas[k]) / 0.12)
				draw_circle(o, r + 5 + 6 * perto, Estilo.TINTA, true, -1, true); draw_circle(o, r + 5 * perto, cor, true, -1, true)
				if forte and notas[alvos.find(batidas[k])] == "" and t < batidas[k]: draw_arc(o, r + 5 + 60 * (batidas[k] - t), 0, TAU, 32, Color.WHITE, 4, true)
			var x := clampf((t - batidas[0]) / 0.84, 0, 1); draw_circle(Vector2(-104 + 208 * x, -8 - 26 * sin(PI * x) - 34 - 14 * absf(sin(PI * (t - batidas[0]) / 0.21))), 8, Estilo.TINTA, true, -1, true)
		"meia":
			_arco(46, 0, TAU, Color.WHITE, 4)
			for k in 2:
				var f := clampf(1 - t / alvos[k], 0, 1); var a := PI / 2 + PI * k
				if notas[k] != "errou": _arco(46 + (150 if k == 0 else 210) * f, a + 0.05, a + PI - 0.05, _cor(k))
		"treze":
			# a vassoura vai para trás enquanto você segura; na marca, solta
			_arco(118, -PI * 0.8, -PI * 0.2, Color.WHITE, 4); var onde := -PI * 0.8 + PI * 0.6 * clampf(t / alvos[0], 0, 1.12); var marca := -PI * 0.2
			_arco(118, marca - 0.16, marca + 0.16, _cor(0), 12)
			var o := Vector2.from_angle(onde) * 118; draw_circle(o, 15, Estilo.TINTA, true, -1, true); draw_circle(o, 10, Estilo.SOL if segurando >= 0 and not soltou else Color.WHITE, true, -1, true)
		"menosQuatro": # do avesso: o anel nasce no meio e abre até encostar
			_arco(112, 0, TAU, Color.WHITE, 4); _arco(maxf(4, 112 * minf(t / alvos[0], 1.1)), 0, TAU, _cor(0))
		"una":
			_arco(46, 0, TAU, Color.WHITE, 4)
			if t >= alvos[0]:
				if muda: Dentro.rabisco(self, Vector2(0, 0), 5, 2.6, int(t * 14), Color("#ff9ec4")); return
				var k := clampf((t - alvos[0]) / 0.1, 0, 1); var f: Font = Estilo.titulo(); var tam := int(40 + 26 * k); var w := f.get_string_size("JÁ!", HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
				draw_string_outline(f, Vector2(-w / 2, 16), "JÁ!", HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 14, Estilo.TINTA); draw_string(f, Vector2(-w / 2, 16), "JÁ!", HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color("#ff9ec4"))

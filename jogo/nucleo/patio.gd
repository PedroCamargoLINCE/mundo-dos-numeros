class_name Patio
extends RefCounted
## O Pátio do Crivo: um chão de 1 a 100. De tempos em tempos ele chama um primo; os múltiplos acendem, caem e voltam.
## O próprio primo não cai, e o 1 também não. Não sabe de tela nem de mapa: quem cuida disso é o Mundo e o Palco.

const LADO := 10
const TODOS := [2, 3, 5, 7] ## todo composto até 100 é múltiplo de um destes
const AVISO := 1.15
const BURACO := 0.95

var canto := Vector2i.ZERO ## a casa 1, no mapa
var lista: Array = [] ## a ordem das chamadas: cada uma é uma lista de primos
var passo := 3.3 ## segundos de uma chamada à outra
var mudo := false ## não acende nada: só a voz
var acaba := false ## a lista acaba, em vez de recomeçar
var segura := 0 ## uma casa que não cai, aconteça o que acontecer (quem está nela é assunto da cena)
var quedas := 0

var i := 0
var t := 0.0
var fase := "calma"

func _init(m: Dictionary) -> void:
	var a: PackedStringArray = m.patio.split(" ", false)
	canto = Vector2i(int(a[0]), int(a[1]))
	for q in m.crivo.split(" ", false): lista.append(TODOS if q == "*" else Array(q.split("+")).map(func(x): return int(x)))
	if m.passo != "": passo = float(m.passo)
	mudo = m.mudo; acaba = m.patioFim != ""; segura = int(m.segura)

func ks(quando := i) -> Array: return lista[quando % lista.size()] if lista.size() else []
func numero(p: Vector2i) -> int:
	var q := p - canto
	return q.y * LADO + q.x + 1 if q.x >= 0 and q.y >= 0 and q.x < LADO and q.y < LADO else 0
func casa(n: int) -> Vector2i: return canto + Vector2i((n - 1) % LADO, (n - 1) / LADO)
static func derruba(n: int, quais: Array) -> bool: return n > 0 and quais.any(func(k): return n % k == 0 and n != k)

func _cai(n: int, quais: Array) -> bool: return n != segura and derruba(n, quais)
func caiu(p: Vector2i) -> bool: return fase == "caido" and _cai(numero(p), ks())
func vai_cair(p: Vector2i) -> bool: return fase == "avisa" and _cai(numero(p), ks())

func recomecar() -> void: i = 0; t = 0.0; fase = "calma"

## Anda no tempo. Devolve "avisa", "cai", "volta", "fim" ou "".
func anda(d: float) -> String:
	t += d
	match fase:
		"calma":
			if t < passo - AVISO - BURACO: return ""
			t = 0.0; fase = "avisa"; return "avisa"
		"avisa":
			if t < AVISO: return ""
			t = 0.0; fase = "caido"; return "cai"
		"caido":
			if t < BURACO: return ""
			t = 0.0; fase = "calma"; i += 1
			if acaba and i >= lista.size(): fase = "fim"; return "fim"
			return "volta"
	return ""

## A casa estará no buraco daqui a tantos segundos? (para o robô e para quem persegue)
func buraco_em(p: Vector2i, daqui: float) -> bool:
	var n := numero(p)
	if n == 0 or fase == "fim": return false
	var a := t + daqui; var f := fase; var q := i
	while true:
		var dura: float = { "calma": passo - AVISO - BURACO, "avisa": AVISO, "caido": BURACO }[f]
		if a < dura: return f == "caido" and _cai(n, ks(q))
		a -= dura
		match f:
			"calma": f = "avisa"
			"avisa": f = "caido"
			"caido": f = "calma"; q += 1
	return false

class_name TempoDela
extends RefCounted
## O tempo da esquiva, sem tela. Duas coisas moram aqui:
## 1. A primeira vez: quando o primeiro golpe vai pegar, o mundo quase para e só anda quando você se mexe.
##    Depois vem uma parede sem buraco, e o mundo só anda quando você atravessa. Quem já se vira sozinho nem percebe.
## 2. A primeira vez que o golpe vai pegar só o seu reflexo, o mundo para de novo, com a luz nele.
## 3. A primeira vez que dois ponteiros fecham em você, o mundo para com um deles encostando: só dá para sair por dentro.
## 4. Quando você já caiu nesta luta, a Una segura o tempo por um instante, algumas vezes por rodada.

const VE := 0.17 ## quantos segundos antes da pancada
const ESPERA := 9.0 ## ninguém fica preso: depois disso o tempo volta sozinho
const SEGURA := 0.42

var g: Golpes
var ensina := false
var vidro := false ## a caixa tem espelho e você ainda não apanhou por ele
var fecha := false ## você ainda não saiu do meio de dois ponteiros
var empurra := Vector2.ZERO ## quem só aperta, sem direção, atravessa para este lado
var onde := Vector2.ZERO ## quem o golpe vai pegar: você, ou o reflexo
var ajudas := 0 ## quantas vezes ela ainda pode segurar nesta rodada
var pede := "" ## "andar" ou "confirmar": o que o mundo está esperando
var saida := Vector2.ZERO ## enquanto o mundo espera você andar: para que lado o golpe não pega
var segurando := 0.0 ## tempo que ainda falta do instante dela
var parado := 0.0
var aprendeu := {} ## o que já ficou para trás nesta aula
var _andou := 0.0
var _parede = null
var _folga := 0.0 ## logo depois de soltar, o tempo volta aos poucos

func _init(golpes: Golpes, primeira := false, quantas := 0) -> void:
	g = golpes; ensina = primeira; ajudas = quantas
	if ensina: g.dura = maxf(g.dura, 5.6)

## Quanto o tempo anda neste quadro, de 0 a 1. d é o tempo de verdade.
func ritmo(d: float, mexe: Vector2, pular: bool) -> float:
	onde = g.eu if pede == "" or not vidro else g.reflexo()
	if ensina: _aula(d, mexe, pular)
	elif vidro: _aula_do_vidro(d, mexe)
	elif fecha: _aula_dos_ponteiros(d, pular)
	if g.pulo <= 0 and g.recarga <= 0 and pede == "": empurra = Vector2.ZERO
	if pede != "": return 0.0
	if _folga > 0: _folga -= d; return 0.45
	if segurando > 0: segurando -= d; return 0.25
	if not ensina and pede == "" and ajudas > 0 and g.intocavel <= 0 and g.pulo <= 0 and _vem(VE * 0.8):
		ajudas -= 1; segurando = SEGURA; return 0.25
	return 1.0

## Só vale quando é o reflexo sozinho que vai apanhar: aí não há como achar que foi outra coisa.
func _aula_do_vidro(d: float, mexe: Vector2) -> void:
	if pede == "":
		if g.intocavel <= 0 and g.pulo <= 0 and vai_pegar(g.reflexo(), VE) and not vai_pegar(g.eu, VE * 1.6): pede = "andar"; saida = Pressente.saida(g); onde = g.reflexo()
		return
	parado += d
	if parado > ESPERA or parado > 0.35 and mexe != Vector2.ZERO: aprendeu.vidro = true; vidro = false; pede = ""; parado = 0.0; _folga = 0.3

func _aula_dos_ponteiros(d: float, pular: bool) -> void:
	if pede == "":
		if g.intocavel > 0 or g.pulo > 0: return
		empurra = _entre_ponteiros()
		if empurra != Vector2.ZERO: pede = "confirmar"; saida = empurra; g.recarga = 0.0
		return
	parado += d
	if parado > ESPERA or pular:
		aprendeu.fecha = pular; fecha = false; pede = ""; parado = 0.0; _folga = 0.3
		if pular: g.intocavel = 0.6 # na primeira vez, atravessar dá certo para qualquer lado

## Um ponteiro encostando e outro vindo do outro lado: devolve para onde atravessar o primeiro, ou zero se ainda dá para andar.
func _entre_ponteiros() -> Vector2:
	var perto := Vector2.ZERO; var outros: Array[Vector2] = []
	for l in g.linhas:
		if not l.has("gira") or l.avisa > 0 or g.acertos.get(l.uid, 0) >= Golpes.MAX_ACERTOS: continue
		var o: Vector2 = Geometry2D.get_closest_point_to_segment(g.eu, l.a, l.b) - g.eu
		if signf((g.eu - l.a).angle_to(l.b - l.a)) == signf(l.gira): continue # já passou, está indo embora
		if o.length() < l.larg / 2 + Golpes.RAIO + 5: perto = o
		else: outros.append(o)
	return perto.normalized() if perto.length() > 1 and outros.any(func(o): return o.length() < 150 and o.dot(perto) < 0) else Vector2.ZERO

func _aula(d: float, mexe: Vector2, pular: bool) -> void:
	if pede != "":
		parado += d
		if parado > ESPERA or pede == "andar" and mexe != Vector2.ZERO or pede == "confirmar" and pular:
			aprendeu[pede] = parado <= ESPERA; pede = ""; parado = 0.0; _folga = 0.3
		return
	if mexe != Vector2.ZERO: _andou += d
	if not aprendeu.has("andar"):
		if _andou > 0.35: aprendeu.andar = true
		elif g.intocavel <= 0 and _vem(VE): pede = "andar"; saida = Pressente.saida(g)
	elif not aprendeu.has("confirmar"):
		if _parede == null and g.tempo > 2.1 and not g.calma() and g.porta == null:
			# de cima a baixo, sem vão: não há para onde ir a não ser por dentro
			var lado := 1.0 if g.eu.x > Golpes.TAM.x / 2 else -1.0
			_parede = { "p": Vector2(-24.0 if lado > 0 else Golpes.TAM.x + 24, Golpes.TAM.y / 2), "v": Vector2(lado * 260, 0), "r": 0.0, "caixa": Vector2(16, Golpes.TAM.y), "forma": "barra", "uid": g.fontes[0].uid, "idade": 0.0, "parede": true }
			g.balas = g.balas.filter(func(b): return false); g.balas.append(_parede)
			for f in g.fontes: f.t = maxf(f.t, 1.7)
		elif _parede != null:
			var falta: float = absf(_parede.p.x - g.eu.x) - 8 - Golpes.RAIO; var passou: bool = (_parede.p.x - g.eu.x) * _parede.v.x > 0
			if passou: aprendeu.confirmar = true
			elif g.pulo <= 0 and falta < 12: pede = "confirmar"; g.recarga = 0.0

func acabou() -> bool: return not ensina or aprendeu.size() >= 2

## Vem pancada em algum dos seus lugares? Separado da Una, você está em dois.
func _vem(em: float) -> bool: return g.corpos().any(func(o): return vai_pegar(o, em) or g.espelhada and vai_pegar(Vector2(Golpes.TAM.x - o.x, o.y), em))
## Alguma coisa vai pegar em o daqui a pouco, se ninguém sair do lugar?
func vai_pegar(o: Vector2, em: float) -> bool:
	for b in g.balas:
		if g.acertos.get(b.uid, 0) >= Golpes.MAX_ACERTOS: continue
		if b.has("caixa"):
			var q := Rect2(b.p - b.caixa / 2, b.caixa).merge(Rect2(b.p + b.v * em - b.caixa / 2, b.caixa))
			if o.distance_to(o.clamp(q.position, q.end)) < Golpes.RAIO: return true
		elif Geometry2D.get_closest_point_to_segment(o, b.p, b.p + b.v * em).distance_to(o) < b.r + Golpes.RAIO - 3: return true
	for l in g.linhas:
		if l.avisa < em and l.larg > 0 and Geometry2D.get_closest_point_to_segment(o, l.a, l.b).distance_to(o) < l.larg / 2 + Golpes.RAIO - 3: return true
	for c in g.casas: if c.avisa < em and c.q.has_point(o): return true
	for a in g.aneis:
		var q: Vector2 = o - a.p; var falta: float = q.length() - a.r
		if falta > minf(0, a.v * em) - 12 and falta < maxf(0, a.v * em) + 12 and absf(angle_difference(q.angle(), a.buraco)) > a.abre: return true
	return false

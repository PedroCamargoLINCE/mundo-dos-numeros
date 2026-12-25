class_name Golpes
extends RefCounted
## A vez do inimigo em tempo real, sem tela: uma caixa, você dentro, e o que cada um joga em você.
## Cada tipo de inimigo tem o seu jeito (ver JEITO); o tamanho do número dele manda na quantidade e na pressa.

const TAM := Vector2(640, 236)
const RAIO := 9.0 ## o seu tamanho para efeito de pancada
const VEL := 285.0
const PULO := 0.2 ## segundos em que o pulo atravessa tudo
const MAX_ACERTOS := 2 ## por inimigo, por rodada

const JEITO := {
	"resto": "mordidas", "restao": "mordidas", "fiscalTres": "reguas", "fiscalSeis": "reguas", "fiscalNove": "reguas",
	"oito": "infinito", "dado": "dados", "relogio": "ponteiros", "onze": "colunas", "umDez": "colunas", "umUm": "chuva",
}

var eu := TAM / 2
var olhar := Vector2.ZERO
var tempo := 0.0
var dura := 4.4
var espera := 0.7 ## respiro antes do primeiro golpe
var fontes: Array[Dictionary] = []
var balas: Array[Dictionary] = [] ## { p, v, r, forma, uid, … }
var linhas: Array[Dictionary] = [] ## { a, b, larg, avisa, ativa, uid, forma }
var aneis: Array[Dictionary] = [] ## { p, r, v, buraco, uid }
var acertos := {} ## uid -> quantas vezes pegou
var intocavel := 0.0
var pulo := 0.0
var recarga := 0.0
var gota = null ## um pingo de tinta para pegar no meio da confusão
var pegou_gota := false
var dado := RandomNumberGenerator.new()

## atacantes: [{ uid, tipo, valor }]
func _init(atacantes: Array, semente := 0) -> void:
	if semente: dado.seed = semente
	else: dado.randomize()
	for a in atacantes:
		var v := absf(N.real(a.valor))
		var k := clampf(0.6 + sqrt(v) * 0.22, 0.7, 2.0) / pow(atacantes.size(), 0.55)
		var j: String = a.get("jeito", JEITO.get(a.tipo, "chuva"))
		fontes.append({ "uid": a.uid, "v": v, "k": k, "jeito": j, "t": espera + fontes.size() * 0.35, "i": 0, "texto": N.texto(a.valor), "novo": true })
		acertos[a.uid] = 0
	dura += 0.5 * (atacantes.size() - 1)
	gota = { "p": Vector2(dado.randf_range(50, TAM.x - 50), dado.randf_range(40, TAM.y - 40)), "em": dado.randf_range(1.2, 2.2), "vida": 2.6 }

func acabou() -> bool: return tempo >= dura + espera
func ileso() -> bool: return acertos.values().all(func(n): return n == 0)

## Anda um pedacinho de tempo. Devolve o que aconteceu: ["acerto", uid], ["gota"], ["pulo"].
func passo(d: float, mexe: Vector2, pular := false) -> Array:
	var ev := []
	tempo += d
	intocavel = maxf(0, intocavel - d); pulo = maxf(0, pulo - d); recarga = maxf(0, recarga - d)
	if pular and recarga <= 0: pulo = PULO; recarga = 0.75; ev.append(["pulo"])
	if mexe.length() > 1: mexe = mexe.normalized()
	if mexe != Vector2.ZERO: olhar = mexe
	eu = (eu + mexe * VEL * (2.3 if pulo > 0 else 1.0) * d).clamp(Vector2(RAIO + 4, RAIO + 4), TAM - Vector2(RAIO + 4, RAIO + 4))
	if tempo < dura + espera - 0.5:
		for f in fontes: call("_" + f.jeito, f, d)
	for b in balas:
		b.idade = b.get("idade", 0.0) + d
		if b.has("cai"): b.v.y += b.cai * d
		b.p += b.v * d
		if b.has("quica"): _quicar(b)
	balas = balas.filter(func(b): return b.idade < 9.0 and Rect2(-Vector2(90, 90), TAM + Vector2(180, 180)).has_point(b.p))
	for l in linhas:
		if l.avisa > 0: l.avisa -= d
		else: l.ativa -= d
		if l.has("gira") and l.avisa <= 0: l.ang += l.gira * d; l.b = l.a + Vector2.from_angle(l.ang) * 420
	linhas = linhas.filter(func(l): return l.ativa > 0)
	for a in aneis: a.r += a.v * d
	aneis = aneis.filter(func(a): return a.r < 420)
	if intocavel <= 0 and pulo <= 0:
		var u = _pancada()
		if u != null:
			acertos[u] += 1; intocavel = 0.8; ev.append(["acerto", u])
	if gota != null and tempo > gota.em:
		gota.vida -= d
		if gota.p.distance_to(eu) < 26: gota = null; pegou_gota = true; ev.append(["gota"])
		elif gota.vida <= 0: gota = null
	return ev

func _vale(uid: int) -> bool: return acertos[uid] < MAX_ACERTOS
func _pancada():
	for b in balas:
		if not _vale(b.uid): continue
		if b.has("caixa"):
			var q := Rect2(b.p - b.caixa / 2, b.caixa)
			if eu.distance_to(eu.clamp(q.position, q.end)) < RAIO: return b.uid
		elif b.p.distance_to(eu) < b.r + RAIO - 3: return b.uid
	for l in linhas:
		if l.avisa > 0 or not _vale(l.uid): continue
		if Geometry2D.get_closest_point_to_segment(eu, l.a, l.b).distance_to(eu) < l.larg / 2 + RAIO - 3: return l.uid
	for a in aneis:
		var q: Vector2 = eu - a.p
		if _vale(a.uid) and absf(q.length() - a.r) < 7 + RAIO - 3 and absf(angle_difference(q.angle(), a.buraco)) > a.abre: return a.uid
	return null

func _quicar(b: Dictionary) -> void:
	if b.p.x < b.r and b.v.x < 0 or b.p.x > TAM.x - b.r and b.v.x > 0: b.v.x *= -1; b.bateu = b.idade
	if b.p.y > TAM.y - b.r and b.v.y > 0: b.v.y = -minf(absf(b.v.y), 430.0) * 0.98; b.bateu = b.idade; b.face = dado.randi_range(1, 6)

func _hora(f: Dictionary, cada: float, d: float) -> bool:
	f.t -= d
	if f.t > 0: return false
	f.t += cada / f.k; f.i += 1
	return true

# ---------- os jeitos ----------
## Restos: pedaços famintos que vêm de qualquer lado, na sua direção.
func _mordidas(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.38, d): return
	var p: Vector2 = [Vector2(dado.randf() * TAM.x, -14), Vector2(dado.randf() * TAM.x, TAM.y + 14), Vector2(-14, dado.randf() * TAM.y), Vector2(TAM.x + 14, dado.randf() * TAM.y)][dado.randi() % 4]
	var alvo := eu + Vector2(dado.randf_range(-34, 34), dado.randf_range(-34, 34))
	balas.append({ "p": p, "v": (alvo - p).normalized() * (150 + 46 * f.k), "r": 11.0 + minf(f.v, 12) * 0.5, "forma": "boca", "uid": f.uid })

## O próprio número chovendo.
func _chuva(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.33, d): return
	var x := eu.x + dado.randf_range(-30, 30) if f.i % 3 == 0 else dado.randf() * TAM.x
	balas.append({ "p": Vector2(x, -18), "v": Vector2(dado.randf_range(-36, 36), 135 + 44 * f.k), "r": 13.0, "forma": "texto", "texto": f.texto, "uid": f.uid })

## Fiscais: a régua desce onde você está. O risco pontilhado avisa antes.
func _reguas(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.98, d): return
	var de_pe: bool = f.i % 2 == 1
	for k in 2 if f.k > 1.15 else 1:
		var o := (eu.x if de_pe else eu.y) + (0.0 if k == 0 else (130.0 if de_pe else 84.0) * (1 if dado.randf() < 0.5 else -1))
		linhas.append({ "a": Vector2(o, -6) if de_pe else Vector2(-6, o), "b": Vector2(o, TAM.y + 6) if de_pe else Vector2(TAM.x + 6, o), "larg": 40.0, "avisa": 0.62 if f.k <= 1.15 else 0.74, "ativa": 0.2, "uid": f.uid, "forma": "regua" })

## Dados que quicam e trocam de face.
func _dados(f: Dictionary, _d: float) -> void:
	if not f.novo: return
	f.novo = false
	for i in roundi(1.2 + f.k * 1.5):
		var lado := 1 if i % 2 else -1
		balas.append({ "p": Vector2(TAM.x / 2 - lado * 250, -20 - i * 46), "v": Vector2(lado * dado.randf_range(120, 200), 40), "r": 18.0, "cai": 420.0, "quica": true, "forma": "dado", "face": dado.randi_range(1, 6), "uid": f.uid })

## Horas soltas: um ponteiro varre a caixa. Perto das treze, dois; nas treze, badaladas.
func _ponteiros(f: Dictionary, d: float) -> void:
	if f.novo:
		f.novo = false
		var centro := TAM / 2 + Vector2(0 if fontes.size() == 1 else (-130 if fontes.find(f) % 2 else 130), 0)
		f.centro = centro
		var a := (eu - centro).angle() + PI if eu.distance_to(centro) > 5 else -PI / 2
		for k in 2 if f.v >= 10 else 1:
			linhas.append({ "a": centro, "b": centro + Vector2.from_angle(a) * 420, "ang": a, "gira": (1.05 + 0.4 * f.k) * (1 if k == 0 else -0.62), "larg": 13.0 - k * 4, "avisa": 0.75, "ativa": dura - 0.9, "uid": f.uid, "forma": "ponteiro" })
	if f.v >= 13 and _hora(f, 1.7, d): aneis.append({ "p": f.centro, "r": 6.0, "v": 135.0, "buraco": (eu - f.centro).angle() + dado.randf_range(-1.0, 1.0), "abre": 0.55, "uid": f.uid })

## O presidente: dois traços retos, lado a lado, com um vão que nunca está onde você quer.
func _colunas(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.35, d): return
	var vao := 88.0; var y := clampf(f.get("y", TAM.y / 2) + dado.randf_range(-95, 95), 52, TAM.y - 52); f.y = y
	var vel: float = -(128 + 26 * f.k) * (1 if fontes.size() == 1 or fontes.find(f) % 2 == 0 else -1)
	for k in 2:
		var x := (TAM.x + 20 + k * 34) if vel < 0 else (-20.0 - k * 34)
		for q in [[0.0, y - vao / 2], [y + vao / 2, TAM.y]]:
			balas.append({ "p": Vector2(x, (q[0] + q[1]) / 2), "v": Vector2(vel, 0), "r": 0.0, "caixa": Vector2(16, q[1] - q[0]), "forma": "barra", "uid": f.uid })

## O fiscal que sonha ser infinito: bolas correndo num oito deitado, e carimbos no chão.
func _infinito(f: Dictionary, d: float) -> void:
	if f.novo:
		f.novo = false
		for i in 3 if f.v >= 6 else 2: balas.append({ "p": TAM / 2, "v": Vector2.ZERO, "r": 15.0, "forma": "texto", "texto": f.texto, "uid": f.uid, "fase": TAU * i / 3.0, "nasce": tempo })
	for b in balas:
		if b.uid == f.uid and b.has("fase"):
			b.fase += d * (1.5 + 0.5 * f.k); var abre := smoothstep(0.0, 0.9, tempo - b.nasce)
			b.p = TAM / 2 + Vector2(sin(b.fase) * TAM.x * 0.43, sin(b.fase * 2) * TAM.y * 0.38) * abre + (Vector2(0, -400) if abre < 0.25 else Vector2.ZERO)
	if _hora(f, 1.35, d): linhas.append({ "a": eu, "b": eu, "larg": 74.0, "avisa": 0.75, "ativa": 0.16, "uid": f.uid, "forma": "carimbo" })

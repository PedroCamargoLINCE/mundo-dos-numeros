class_name Golpes
extends RefCounted
## A vez do inimigo em tempo real, sem tela: uma caixa, você dentro, e o que cada um joga em você.
## Cada tipo de inimigo tem o seu jeito (ver JEITO); o tamanho do número dele manda na quantidade e na pressa.

const TAM := Vector2(640, 236)
const RAIO := 9.0 ## o seu tamanho para efeito de pancada
const VEL := 285.0
const PULO := 0.2 ## segundos em que o pulo atravessa tudo
const DIREITO: Array[String] = [] ## jeitos que não viram de cabeça para baixo quando quem ataca é negativo
const MAX_ACERTOS := 2 ## por inimigo, por rodada
const ABRE := 82.0 ## até onde cada metade vai quando você e a Una se soltam
const SOLTO := 0.95 ## quanto dura
const FURO := 27.0 ## meia largura de cada furo da grade

const JEITO := {
	"resto": "mordidas", "restao": "mordidas", "fiscalTres": "reguas", "fiscalSeis": "reguas", "fiscalNove": "reguas",
	"oito": "infinito", "dado": "dados", "relogio": "ponteiros", "onze": "colunas", "umDez": "colunas", "umUm": "chuva",
	"grude": "dupla", "duplaA": "dupla", "duplaB": "reguas", "juros": "juros", "reflexo": "cacos", "intimacao": "papeis", "cupido": "flechas", "carcereiro": "grades", "cadeado": "chaveiros", "prefeito": "divisao", "prefeitoVidro": "cacos",
	"cobrador": "gancho", "boleto": "boletos", "bolaNeve": "bolaNeve", "frenteFria": "frio", "avaliador": "martelo", "fiador": "papeis", "avesso": "sombra", "conta": "extrato", "parcela": "papeis", "caderneta": "papeis", "menosCem": "perolas",
	"capanga": "navalhas", "gemeo": "tiroteio", "testador": "crivo", "riscado": "riscos", "crupie": "cartas", "seguranca": "soco", "falsoPrimo": "divisao", "noventaUm": "lista", "madrinha": "agulhas",
}

var eu := TAM / 2
var olhar := Vector2.ZERO
var tempo := 0.0
var dura := 4.4
var espera := 0.7 ## respiro antes do primeiro golpe
var fontes: Array[Dictionary] = []
var balas: Array[Dictionary] = [] ## { p, v, r, forma, uid, … }
var novas: Array[Dictionary] = []
var linhas: Array[Dictionary] = [] ## { a, b, larg, avisa, ativa, uid, forma }
var aneis: Array[Dictionary] = [] ## { p, r, v, buraco, uid }
var tabela := {} ## o chão numerado, quando o ataque é o crivo: { de, k }
var casas: Array[Dictionary] = [] ## casas da tabela que vão cair: { q, avisa, ativa, uid }
var acertos := {} ## uid -> quantas vezes pegou
var intocavel := 0.0
var pulo := 0.0
var recarga := 0.0
var espelhada := false ## o seu reflexo também está na caixa, e também apanha
var gota = null ## um pingo de tinta para pegar no meio da confusão
var pegou_gota := false
var parente = null ## um pedaço que vale o mesmo que você: { uid, valor, texto, p, v, em, persegue }. Encostar não machuca
var pegos := {} ## uid -> o que você guardou dele
var pode_soltar := false ## você e a Una sabem se separar por um instante
var solto := 0.0 ## quanto tempo ainda dá para ficar separado
var folego := 0.0 ## quanto falta para poder de novo
var abertura := 0.0 ## a que distância do meio cada metade está
var porta = null ## uma grade com dois furos em que só passa quem se separa: { uid, y, x, v, aula }
var dado := RandomNumberGenerator.new()

## atacantes: [{ uid, tipo, valor }]; op: parente = { uid, valor, persegue }, soltar = true, porta = "aula" ou "sim"
func _init(atacantes: Array, semente := 0, op := {}) -> void:
	if semente: dado.seed = semente
	else: dado.randomize()
	for a in atacantes:
		var v := absf(N.real(a.valor))
		var k := clampf(0.6 + sqrt(v) * 0.22, 0.7, 2.0) / pow(atacantes.size(), 0.55)
		var j: String = a.get("jeito", JEITO.get(a.tipo, "chuva"))
		fontes.append({ "uid": a.uid, "v": v, "k": k, "jeito": j, "t": espera + fontes.size() * 0.35, "i": 0, "texto": N.texto(a.valor), "novo": true, "tipo": a.get("tipo", ""), "avesso": N.negativo(a.valor) and not j in DIREITO, "partido": not N.inteiro(a.valor) })
		if fontes[-1].partido: fontes[-1].k *= 1.3 # quem é pedaço joga pedaços: menores e mais depressa
		acertos[a.uid] = 0
		if j == "cacos": espelhada = true
	dura += 0.5 * (atacantes.size() - 1)
	pode_soltar = op.get("soltar", false)
	if op.has("porta"): porta = { "uid": atacantes[0].uid, "y": -22.0, "x": TAM.x / 2, "v": 150.0, "aula": op.porta == "aula", "em": 1.4 if op.porta == "aula" else dado.randf_range(1.6, 2.6) }
	if op.has("parente"):
		var q: Dictionary = op.parente; var lado := 1 if dado.randf() < 0.5 else -1
		parente = { "uid": q.uid, "valor": N.de(q.valor), "texto": N.texto(q.valor), "persegue": q.get("persegue", false), "em": 1.5 if q.get("persegue", false) else dado.randf_range(1.1, 2.2), "idade": 0.0,
			"p": Vector2(TAM.x / 2 - lado * (TAM.x / 2 + 20), dado.randf_range(56, TAM.y - 56)), "v": Vector2(lado * 235, 0) }
		if parente.persegue: parente.p = Vector2(TAM.x / 2, -24)
	gota = { "p": Vector2(dado.randf_range(50, TAM.x - 50), dado.randf_range(40, TAM.y - 40)), "em": dado.randf_range(1.2, 2.2), "vida": 2.6 }

func acabou() -> bool: return tempo >= dura + espera and not calma() and porta == null
## O pedaço que vem atrás de você cala todo o resto até encostar.
func calma() -> bool: return parente != null and parente.persegue and tempo > parente.em or porta != null and porta.aula and tempo > porta.em
## A grade está a um palmo e você ainda é um só: o tempo quase para.
func por_um_triz() -> bool: return porta != null and porta.aula and solto <= 0 and abertura < 6 and porta.y > eu.y - 62 and porta.y < eu.y
func ileso() -> bool: return acertos.values().all(func(n): return n == 0)

## Anda um pedacinho de tempo. Devolve o que aconteceu: ["acerto", uid], ["gota"], ["pulo"], ["igual", uid], ["solta"], ["junta"].
func passo(d: float, mexe: Vector2, pular := false, soltar := false) -> Array:
	var ev := []
	if por_um_triz(): d *= 0.05; mexe = Vector2.ZERO; pular = false
	tempo += d
	intocavel = maxf(0, intocavel - d); pulo = maxf(0, pulo - d); recarga = maxf(0, recarga - d)
	if pular and recarga <= 0: pulo = PULO; recarga = 0.75; ev.append(["pulo"])
	if mexe.length() > 1: mexe = mexe.normalized()
	if mexe != Vector2.ZERO: olhar = mexe
	eu = (eu + mexe * VEL * (2.3 if pulo > 0 else 1.0) * d).clamp(Vector2(RAIO + 4, RAIO + 4), TAM - Vector2(RAIO + 4, RAIO + 4))
	_separar(d, soltar, ev)
	if tempo < dura + espera - 0.5 and not calma():
		for f in fontes: _atacar(f, d)
	_impactos()
	for b in balas:
		b.idade = b.get("idade", 0.0) + d
		if b.has("cai"): b.v.y += b.cai * d
		if b.has("acel"): b.v += b.acel * d
		if b.has("mira"): _mirar(b)
		b.p += b.v * d
		if b.has("quica"): _quicar(b)
		if b.has("balanca"): b.p.x = b.x0 + sin(b.idade * 2.6 + b.balanca) * 46
		if b.has("cresce"): b.r = minf(b.r + b.cresce * d, 46)
		if b.has("rola"): b.p.y = b.r if b.has("avesso") != b.has("teto") else TAM.y - b.r
		if b.has("parte") and b.idade > b.parte: _partir(b)
	balas.append_array(novas); novas = []
	balas = balas.filter(func(b): return b.idade < 9.0 and Rect2(-Vector2(90, 90), TAM + Vector2(180, 180)).has_point(b.p))
	for l in linhas:
		if l.avisa > 0: l.avisa -= d
		else: l.ativa -= d
		if l.has("gira") and l.avisa <= 0: l.ang += l.gira * d; l.b = l.a + Vector2.from_angle(l.ang) * 420
	linhas = linhas.filter(func(l): return l.ativa > 0)
	for c in casas:
		if c.avisa > 0: c.avisa -= d
		else: c.ativa -= d
	casas = casas.filter(func(c): return c.ativa > 0)
	for a in aneis: a.r += a.v * d
	aneis = aneis.filter(func(a): return a.r < 420)
	if intocavel <= 0 and pulo <= 0:
		var u = _pancada()
		if u != null:
			acertos[u] += 1; intocavel = 0.8; ev.append(["acerto", u])
	if parente != null and tempo > parente.em and (porta == null or tempo < porta.em): _parente(d, ev)
	if porta != null and tempo > porta.em: _porta(d, ev)
	if gota != null and tempo > gota.em:
		gota.vida -= d
		if corpos().any(func(o): return gota.p.distance_to(o) < 26): gota = null; pegou_gota = true; ev.append(["gota"])
		elif gota.vida <= 0: gota = null
	return ev

func _vale(uid: int) -> bool: return acertos[uid] < MAX_ACERTOS
func reflexo() -> Vector2: return Vector2(TAM.x - eu.x, eu.y)
## Onde você está: num lugar só, ou em dois, quando a Una se solta.
func corpos() -> Array: return [eu] if abertura < 6 else [_dentro(eu - Vector2(abertura, 0)), _dentro(eu + Vector2(abertura, 0))]
func raio() -> float: return RAIO if abertura < 6 else 5.0
func _dentro(o: Vector2) -> Vector2: return o.clamp(Vector2(9, 9), TAM - Vector2(9, 9))
func _separar(d: float, quer: bool, ev: Array) -> void:
	folego = maxf(0, folego - d)
	if solto > 0:
		solto = maxf(0, solto - d)
		if solto == 0: folego = 1.0; ev.append(["junta"])
	elif quer and pode_soltar and folego <= 0: solto = SOLTO; ev.append(["solta"])
	abertura = move_toward(abertura, ABRE if solto > 0 else 0.0, 640 * d)

## A grade desce com os dois furos sempre em volta de você. Um corpo só não passa. Dois passam, e o pulo também.
func _porta(d: float, ev: Array) -> void:
	porta.y += porta.v * d
	if porta.y < eu.y - 30: porta.x = move_toward(porta.x, clampf(eu.x, ABRE + 30, TAM.x - ABRE - 30), 420 * d)
	if absf(porta.y - eu.y) < 14 and intocavel <= 0 and pulo <= 0 and _vale(porta.uid):
		if abertura < 6 or corpos().any(func(o): return absf(absf(o.x - porta.x) - ABRE) > FURO): acertos[porta.uid] += 1; intocavel = 0.8; ev.append(["acerto", porta.uid])
	if porta.y > TAM.y + 24: porta = null

## O pedaço igual a você: atravessa a caixa ondulando, ou vem direto, da primeira vez.
func _parente(d: float, ev: Array) -> void:
	var q: Dictionary = parente
	q.idade += d
	if q.persegue: q.p += (eu - q.p).normalized() * minf(128 + q.idade * 40, 290) * d
	else: q.p += Vector2(q.v.x, cos(q.idade * 3.4) * 120) * d
	if corpos().any(func(o): return q.p.distance_to(o) < 27): pegos[q.uid] = q.valor; parente = null; ev.append(["igual", q.uid])
	elif not q.persegue and (q.p.x < -40 or q.p.x > TAM.x + 40): parente = null

## Quem está abaixo de zero ataca do avesso: o ataque é o mesmo, com o chão no teto.
func _atacar(f: Dictionary, d: float) -> void:
	var nb := balas.size(); var nl := linhas.size(); var na := aneis.size()
	if f.avesso: eu.y = TAM.y - eu.y
	call("_" + f.jeito, f, d)
	if f.avesso:
		eu.y = TAM.y - eu.y
		for b in balas.slice(nb):
			b.p.y = TAM.y - b.p.y; b.v.y *= -1; b.avesso = true
			if b.has("cai"): b.cai *= -1
			if b.has("acel"): b.acel.y *= -1
		for l in linhas.slice(nl):
			l.a.y = TAM.y - l.a.y; l.b.y = TAM.y - l.b.y
			if l.has("gira"): l.gira *= -1; l.ang *= -1
		for a in aneis.slice(na): a.p.y = TAM.y - a.p.y; a.buraco *= -1
	if f.partido: for b in balas.slice(nb): b.r *= 0.7
## O punho que chega ao chão solta a pancada em volta.
func _impactos() -> void:
	for l in linhas:
		if l.forma == "punho" and l.avisa <= 0 and not l.has("ondas"): l.ondas = true; aneis.append({ "p": l.a, "r": l.larg / 2, "v": 165.0, "buraco": (eu - l.a).angle() + dado.randf_range(-1.1, 1.1), "abre": 0.8, "uid": l.uid })

func _pancada():
	for o in corpos():
		var u = _pancada_em(o)
		if u == null and espelhada: u = _pancada_em(Vector2(TAM.x - o.x, o.y))
		if u != null: return u
	return null
func _pancada_em(eu: Vector2):
	var R := raio()
	for b in balas:
		if not _vale(b.uid): continue
		if b.has("caixa"):
			var q := Rect2(b.p - b.caixa / 2, b.caixa)
			if eu.distance_to(eu.clamp(q.position, q.end)) < R: return b.uid
		elif b.p.distance_to(eu) < b.r + R - 3: return b.uid
	for l in linhas:
		if l.avisa > 0 or not _vale(l.uid): continue
		if Geometry2D.get_closest_point_to_segment(eu, l.a, l.b).distance_to(eu) < l.larg / 2 + R - 3: return l.uid
	for c in casas:
		if c.avisa <= 0 and _vale(c.uid) and c.q.has_point(eu): return c.uid
	for a in aneis:
		var q: Vector2 = eu - a.p
		if _vale(a.uid) and absf(q.length() - a.r) < 7 + R - 3 and absf(angle_difference(q.angle(), a.buraco)) > a.abre: return a.uid
	return null

func _quicar(b: Dictionary) -> void:
	if b.p.x < b.r and b.v.x < 0 or b.p.x > TAM.x - b.r and b.v.x > 0: b.v.x *= -1; b.bateu = b.idade
	if b.has("avesso"):
		if b.p.y < b.r and b.v.y < 0: b.v.y = minf(absf(b.v.y), 430.0) * 0.98; b.bateu = b.idade; b.face = dado.randi_range(1, 6)
	elif b.p.y > TAM.y - b.r and b.v.y > 0: b.v.y = -minf(absf(b.v.y), 430.0) * 0.98; b.bateu = b.idade; b.face = dado.randi_range(1, 6)

func _hora(f: Dictionary, cada: float, d: float) -> bool:
	f.t -= d
	if f.t > 0: return false
	f.t += cada / f.k; f.i += 1
	return true

## Uma bola vira duas metades, que podem virar quatro.
func _partir(b: Dictionary) -> void:
	b.idade = 99.0
	# uma metade ainda quer você, a outra vai cuidar da vida
	var quer: Vector2 = (eu - b.p).normalized() * b.v.length(); var lado := 1 if dado.randf() < 0.5 else -1
	for s in [0, 1]:
		var n := { "p": b.p, "v": quer.rotated(lado * (0.12 if s == 0 else -0.85)) * 1.08, "r": b.r * 0.74, "idade": 0.0, "forma": "bola", "uid": b.uid, "metade": N.operar(b.metade, "÷", 2, true).valor }
		if b.has("fatores"): n.metade = N.fazer(b.fatores[s])
		if b.vezes > 1: n.parte = 0.7; n.vezes = b.vezes - 1
		novas.append(n)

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

## Parelha: tudo vem em dobro, um de cada lado, ao mesmo tempo.
func _dupla(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.72, d): return
	var de_lado: bool = f.i % 3 == 0
	var a := dado.randf_range(30, TAM.y - 30) if de_lado else dado.randf_range(20, TAM.x * 0.46)
	if f.i % 2: a = clampf(eu.y, 24, TAM.y - 24) if de_lado else clampf(minf(eu.x, TAM.x - eu.x), 16, TAM.x * 0.47)
	for s in [-1, 1]:
		var p := Vector2(-16 if s < 0 else TAM.x + 16, a) if de_lado else Vector2(a if s < 0 else TAM.x - a, -16)
		balas.append({ "p": p, "v": Vector2(-s, 0) * (165 + 40 * f.k) if de_lado else Vector2(0, 140 + 42 * f.k), "r": 13.0, "forma": "texto", "texto": f.texto, "uid": f.uid })

## Juros: uma bola que quica e não para de crescer. De tempos em tempos vem outra parcela.
func _juros(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.5, d) or f.i > 4: return
	var lado := 1 if f.i % 2 else -1
	balas.append({ "p": Vector2(TAM.x / 2 - lado * 300, dado.randf_range(10, 90)), "v": Vector2(lado * (dado.randf_range(130, 210) + 26 * f.k), 40), "r": 13.0, "cresce": 8.0 + 2.5 * f.k, "cai": 330.0, "quica": true, "forma": "bola", "metade": N.fazer(roundi(f.v)), "uid": f.uid })

## Espelho: cacos de vidro caem, e o seu reflexo também está na caixa.
func _cacos(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.5, d): return
	var x := dado.randf() * TAM.x
	if f.i % 3 == 0: x = (eu if dado.randf() < 0.5 else reflexo()).x + dado.randf_range(-12, 12)
	balas.append({ "p": Vector2(x, -20), "v": Vector2(0, 150 + 36 * f.k), "r": 10.0, "forma": "caco", "gira": dado.randf_range(-4, 4), "uid": f.uid })

## Papelada: folhas que descem balançando, e um carimbo onde você estiver parado.
func _papeis(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.62, d): return
	var x := dado.randf_range(40, TAM.x - 40)
	balas.append({ "p": Vector2(x, -24), "x0": x, "balanca": dado.randf() * TAU, "v": Vector2(0, 92 + 26 * f.k), "r": 14.0, "forma": "papel", "uid": f.uid })
	if f.i % 3 == 0: linhas.append({ "a": eu, "b": eu, "larg": 78.0, "avisa": 0.78, "ativa": 0.16, "uid": f.uid, "forma": "carimbo" })

## Cupido: flechas que atravessam a caixa na sua altura. O pontilhado avisa.
func _flechas(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.1, d): return
	var y := clampf(eu.y + (0.0 if f.i % 2 else dado.randf_range(-70, 70)), 12, TAM.y - 12)
	var l: bool = f.i % 4 < 2
	linhas.append({ "a": Vector2(-6 if l else TAM.x + 6, y), "b": Vector2(TAM.x + 6 if l else -6, y), "larg": 20.0, "avisa": 0.72, "ativa": 0.22, "uid": f.uid, "forma": "flecha" })

## Carcereiro: grades que descem com um vão, e o molho de chaves quicando.
func _grades(f: Dictionary, d: float) -> void:
	if f.novo:
		f.novo = false
		balas.append({ "p": Vector2(90, 30), "v": Vector2(150, 30), "r": 17.0, "cai": 380.0, "quica": true, "forma": "chaves", "uid": f.uid })
	if not _hora(f, 1.9, d): return
	var vao := 112.0; var x := clampf(f.get("x", TAM.x / 2) + dado.randf_range(-165, 165), 70, TAM.x - 70); f.x = x
	for q in [[0.0, x - vao / 2], [x + vao / 2, TAM.x]]:
		balas.append({ "p": Vector2((q[0] + q[1]) / 2, -16), "v": Vector2(0, 86 + 16 * f.k), "r": 0.0, "caixa": Vector2(q[1] - q[0], 15), "forma": "barra", "uid": f.uid })

## Cadeado: chaves que caem girando e quicam uma vez.
func _chaveiros(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.0, d): return
	var lado := 1 if dado.randf() < 0.5 else -1
	balas.append({ "p": Vector2(eu.x - lado * dado.randf_range(60, 190), -20), "v": Vector2(lado * dado.randf_range(50, 120), 60), "r": 13.0, "cai": 260.0, "quica": true, "forma": "chaves", "uid": f.uid })

## Quem vive de metade: cada bola se parte em duas no meio do caminho.
func _divisao(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.15, d): return
	var lado := 1 if f.i % 2 else -1; var p := Vector2(-20 if lado > 0 else TAM.x + 20, dado.randf_range(40, TAM.y - 40))
	var v := roundi(f.v)
	var b := { "p": p, "v": (eu - p).normalized() * (135 + 24 * f.k), "r": 21.0, "forma": "bola", "metade": N.fazer(maxi(1, v)), "parte": 0.8 + dado.randf() * 0.4, "vezes": 2 if f.v >= 30 else 1, "uid": f.uid }
	var fs := N.fatores(maxi(1, v))
	if f.tipo == "falsoPrimo" and fs.size() > 1: b.fatores = [fs[0], v / fs[0]]; b.vezes = 1 # o falso primo se abre no que ele é
	balas.append(b)

# ---------- o Crivo ----------
## A bola para no ar, olha para você e só então vai.
func _mirar(b: Dictionary) -> void:
	if b.idade >= b.mira[2]: b.v = b.olha.normalized() * b.mira[3]; b.erase("mira")
	elif b.idade >= b.mira[1]:
		if not b.has("olha"): b.olha = eu - b.p
	elif b.idade >= b.mira[0]: b.v = Vector2.ZERO

## Capanga: navalhas que vão numa curva e voltam.
func _navalhas(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.05, d): return
	var lado := 1 if f.i % 2 else -1; var y := clampf(eu.y + dado.randf_range(-50, 50), 24, TAM.y - 24)
	var sobe := 1 if y < TAM.y / 2 else -1
	# vai rente a você e volta por outra altura
	balas.append({ "p": Vector2(-20 if lado > 0 else TAM.x + 20, y), "v": Vector2(lado * (400 + 40 * f.k), 0), "acel": Vector2(-lado * (250 + 40 * f.k), sobe * 46), "r": 15.0, "forma": "navalha", "uid": f.uid })

## Gêmeos: rajadas em número primo, 2, 3, 5, 7. O pontilhado mostra a mira.
func _tiroteio(f: Dictionary, d: float) -> void:
	if f.get("faltam", 0) > 0:
		f.ate -= d
		if f.ate <= 0:
			f.ate += 0.085; f.faltam -= 1
			balas.append({ "p": f.boca, "v": f.dir * (430 + 30 * f.k), "r": 7.0, "forma": "tiro", "uid": f.uid })
	if not _hora(f, 1.35, d): return
	var l: bool = (f.i + fontes.find(f)) % 2 == 0
	f.boca = Vector2(-10.0 if l else TAM.x + 10.0, dado.randf_range(20, TAM.y - 20)); f.dir = (eu - f.boca).normalized()
	f.faltam = [2, 3, 5, 7][(f.i - 1) % 4]; f.ate = 0.62
	linhas.append({ "a": f.boca, "b": f.boca + f.dir * 700, "larg": 0.0, "avisa": 0.6, "ativa": 0.01, "uid": f.uid, "forma": "mira" })

## O crivo: o chão tem números. Os múltiplos do que ele chama acendem e caem.
const COLUNAS := 8
const FILAS := 3
func _crivo(f: Dictionary, d: float) -> void:
	if tabela.is_empty(): tabela = { "de": dado.randi_range(2, 60), "k": 0 }
	if not _hora(f, 1.75, d): return
	var k: int = [2, 3, 5, 7][dado.randi() % 4]
	if k == tabela.k: k = 3 if k == 2 else 2
	tabela.k = k
	var t := TAM / Vector2(COLUNAS, FILAS)
	for i in COLUNAS * FILAS:
		if (tabela.de + i) % k == 0 and tabela.de + i != k: casas.append({ "q": Rect2(Vector2(i % COLUNAS, i / COLUNAS) * t, t), "avisa": maxf(0.72, 1.12 - 0.14 * f.k), "ativa": 0.34, "uid": f.uid })

## Riscado: riscos rápidos, de atravessado, um por cima do outro.
func _riscos(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.62, d): return
	var a := dado.randf_range(0.25, 0.9) * (1 if f.i % 2 else -1); var dir := Vector2.from_angle(a)
	var c := eu + (Vector2.ZERO if f.i % 3 else Vector2(dado.randf_range(-120, 120), 0))
	linhas.append({ "a": c - dir * 700, "b": c + dir * 700, "larg": 15.0, "avisa": 0.62, "ativa": 0.16, "uid": f.uid, "forma": "risco" })

## Crupiê: um leque de cartas que para no ar e depois vem em você, uma por uma.
func _cartas(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.85, d): return
	var o := Vector2(TAM.x * (0.2 if f.i % 2 else 0.8), -16); var n := roundi(2 + 1.4 * f.k)
	for i in n:
		var a := PI / 2 + (i - (n - 1) / 2.0) * 0.42
		balas.append({ "p": o, "v": Vector2.from_angle(a) * 210, "mira": [0.55, 0.7 + i * 0.2, 0.98 + i * 0.2, 265 + 25 * f.k], "r": 12.0, "forma": "carta", "naipe": i % 4, "uid": f.uid })

## Segurança: a sombra do punho cai onde você está e a pancada corre pelo chão.
func _soco(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.75, d): return
	linhas.append({ "a": eu, "b": eu, "larg": 104.0, "avisa": 0.8, "ativa": 0.24, "uid": f.uid, "forma": "punho" })

## Noventa e Um: recita a lista dos primos, em ordem, numa cortina que atravessa a caixa. No fim da frase há um vão.
const LISTA := [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97]
func _lista(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.17, d): return
	if not f.has("x"): f.x = 24.0; f.vai = 1.0; f.vao = dado.randi_range(2, 7)
	f.x += f.vai * TAM.x / 11
	if f.x < 0 or f.x > TAM.x: f.vai *= -1; f.x = clampf(f.x, 14, TAM.x - 14); f.vao = dado.randi_range(2, 8); f.t += 0.42; f.passos = 0
	f.passos = f.get("passos", 0) + 1
	if f.passos == f.vao or f.passos == f.vao + 1: return
	var n: int = f.get("n", 0); f.n = (n + 1) % LISTA.size()
	balas.append({ "p": Vector2(f.x, -18), "v": Vector2(0, 178 + 20 * f.k), "r": 13.0, "forma": "texto", "texto": str(LISTA[n]), "uid": f.uid })

## Madrinha: a agulha fura de um lado e sai do outro, e a linha fica.
func _agulhas(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.92, d): return
	if not f.has("de"): f.de = Vector2(TAM.x * 0.5, -4)
	var baixo: bool = f.de.y < TAM.y / 2
	var para := Vector2(clampf(eu.x + (eu.x - f.de.x) * 0.8 + dado.randf_range(-60, 60), 20, TAM.x - 20), TAM.y + 4 if baixo else -4.0)
	if absf(para.x - f.de.x) < 60: para.x = clampf(para.x + (130 if para.x < TAM.x / 2 else -130), 20, TAM.x - 20)
	linhas.append({ "a": f.de, "b": para, "larg": 13.0, "avisa": 0.66, "ativa": 1.9, "uid": f.uid, "forma": "costura", "inteira": 1.9 })
	f.de = para

# ---------- Abaixo de Zero ----------
## Cobrador: o gancho desce reto e, perto de você, puxa para o lado. A curva é sempre a mesma: um jota.
func _gancho(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.95, d): return
	var lado := 1.0 if f.i % 2 else -1.0
	var x := clampf(eu.x - lado * 70 + dado.randf_range(-24, 24), 20, TAM.x - 20)
	balas.append({ "p": Vector2(x, -16), "v": Vector2(0, 250 + 30 * f.k), "acel": Vector2(lado * (380 + 60 * f.k), -200), "r": 12.0, "forma": "gancho", "lado": lado, "uid": f.uid })

## Boleto: o código de barras desce inteiro. Uma das barras falta.
func _boletos(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.7, d): return
	var vao := clampf(eu.x + dado.randf_range(-90, 90), 50, TAM.x - 50); var x := 6.0
	while x < TAM.x:
		var w := dado.randf_range(7, 20)
		if absf(x + w / 2 - vao) > 36 + w / 2: balas.append({ "p": Vector2(x + w / 2, -30), "v": Vector2(0, 100 + 20 * f.k), "r": 9.0, "caixa": Vector2(w, 44), "forma": "codigo", "uid": f.uid })
		x += w + dado.randf_range(5, 12)

## Bola de Neve: uma rola pelo chão, outra pelo teto, e as duas engordam no caminho. Sobra o corredor do meio, onde caem os flocos.
func _bolaNeve(f: Dictionary, d: float) -> void:
	f.floco = f.get("floco", 0.5) - d * f.k
	if f.floco <= 0: f.floco += 0.6; balas.append({ "p": Vector2(eu.x + (dado.randf_range(-12, 12) if dado.randf() < 0.5 else dado.randf_range(-220, 220)), -12), "v": Vector2(dado.randf_range(-16, 16), 84 + 18 * f.k), "r": 6.0, "forma": "floco", "uid": f.uid })
	if not _hora(f, 2.0 * f.k, d): return
	var lado := 1 if f.i % 2 else -1
	for k in [1, -1]:
		var b := { "p": Vector2(TAM.x / 2 - k * lado * (TAM.x / 2 + 16), TAM.y - 14), "v": Vector2(k * lado * (140 + 26 * f.k), 0), "r": 14.0, "cresce": 8.0 + 2 * f.k, "rola": true, "forma": "neve", "uid": f.uid }
		if k < 0: b.teto = true; b.p.y = 14
		balas.append(b)


## Frente Fria: o teto congela em fila e os pingentes caem um atrás do outro, na ordem em que o vento passou. Numa coluna o gelo não pegou.
func _frio(f: Dictionary, d: float) -> void:
	if not _hora(f, 2.3, d): return
	var n := 7; var vai: bool = eu.x > TAM.x / 2; var falta := clampi(int(eu.x / (TAM.x / n)) + (1 if dado.randf() < 0.5 else -1), 0, n - 1) # o vento vem do lado em que você não está
	for i in n:
		if i == falta: continue
		var x := (i + 0.5) * TAM.x / n
		linhas.append({ "a": Vector2(x, -6), "b": Vector2(x, TAM.y + 6), "larg": 74.0, "avisa": 0.65 + (i if vai else n - 1 - i) * 0.15 / maxf(1.0, f.k * 0.8), "ativa": 0.2, "uid": f.uid, "forma": "pingente" })

## Avaliador: dou-lhe uma, dou-lhe duas, vendido. A terceira é maior e vem mais depressa.
func _martelo(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.62, d): return
	var vez: int = (f.i - 1) % 4
	if vez == 3: return
	linhas.append({ "a": eu, "b": eu, "larg": [70.0, 70.0, 112.0][vez], "avisa": [0.75, 0.65, 0.55][vez], "ativa": 0.2, "uid": f.uid, "forma": "martelo" })

## Avesso: ele atira de onde você não está. O tiro nasce no seu lugar ao contrário, olha para você e vem.
func _sombra(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.8, d): return
	var o := TAM - eu
	if o.distance_to(eu) < 150: o = Vector2(TAM.x - 20 if eu.x < TAM.x / 2 else 20.0, TAM.y - eu.y)
	balas.append({ "p": o, "v": Vector2.ZERO, "mira": [0.0, 0.36, 0.5, 200 + 24 * f.k], "r": 11.0, "forma": "sombra", "uid": f.uid })

## A Conta: o extrato sobe linha por linha. Em cada linha faltam dois lançamentos, e o que falta anda uma casa por vez.
func _extrato(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.5 * f.k, d): return
	var n := 8
	if not f.has("vao"): f.vao = clampi(int(eu.x / (TAM.x / n) - 0.5), 1, n - 3); f.vai = 1 if dado.randf() < 0.5 else -1
	if f.i % 6 == 0: f.t += 0.45; return
	if f.i % 4 == 2: linhas.append({ "a": eu, "b": eu, "larg": 70.0, "avisa": 0.8, "ativa": 0.16, "uid": f.uid, "forma": "carimbo" })
	for i in n:
		if i != f.vao and i != f.vao + 1: balas.append({ "p": Vector2((i + 0.5) * TAM.x / n, TAM.y + 16), "v": Vector2(0, -(95 + 20 * f.k)), "r": 10.0, "caixa": Vector2(66, 22), "forma": "lancamento", "texto": "−%d" % dado.randi_range(1, 99), "uid": f.uid })
	f.vao = clampi(f.vao + f.vai * (2 if f.i % 3 == 0 else 1), 0, n - 2) # de três em três linhas, pula uma casa
	if f.vao <= 0 or f.vao >= n - 2: f.vai *= -1

## Menos Cem: o colar arrebenta e as pérolas vêm quicando em fila, todas pelo mesmo caminho.
func _perolas(f: Dictionary, d: float) -> void:
	if f.get("fila", 0) > 0:
		f.resta -= d
		if f.resta <= 0: f.resta += 0.085; f.fila -= 1; balas.append({ "p": Vector2(TAM.x / 2 - f.de * (TAM.x / 2 + 10), 30), "v": Vector2(f.de * f.vel, 60), "cai": 520.0, "quica": true, "r": 8.0, "forma": "perola", "uid": f.uid })
	if not _hora(f, 2.0, d): return
	f.fila = 9; f.resta = 0.0; f.de = 1 if f.i % 2 else -1; f.vel = dado.randf_range(150, 215)

## Menos Cem: o abraço. Dois braços fecham dos lados, na sua altura. Sobra o chão ou o teto.
func _abraco(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.9, d): return
	var cy := clampf(eu.y, 70, TAM.y - 70)
	for lado in [-1, 1]:
		for i in 7:
			var a := (i - 3) * 0.33
			balas.append({ "p": Vector2(TAM.x / 2 + lado * (TAM.x / 2 + 34) - lado * 62 * (1 - cos(a)), cy + 62 * sin(a)), "v": Vector2(-lado * (170 + 16 * f.k), 0), "r": 9.0, "forma": "perola", "uid": f.uid })

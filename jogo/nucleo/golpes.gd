class_name Golpes
extends RefCounted
## A vez do inimigo em tempo real, sem tela: uma caixa, você dentro, e o que cada um joga em você.
## Cada tipo de inimigo tem o seu jeito (ver JEITO); o tamanho do número dele manda na quantidade e na pressa.

const TAM := Vector2(640, 236)
const RAIO := 9.0 ## o seu tamanho para efeito de pancada
const VEL := 285.0
const PERTO := 46.0 ## a que distância de quem caiu dá para puxar a pessoa
const LEVANTA := 1.3 ## segundos ao lado dela; não precisam ser seguidos
const PULO := 0.2 ## segundos em que o pulo atravessa tudo
const DIREITO: Array[String] = [] ## jeitos que não viram de cabeça para baixo quando quem ataca é negativo
const MAX_ACERTOS := 2 ## por inimigo, por rodada
const ABRE := 82.0 ## até onde cada metade vai quando você e a Una se soltam
const SOLTO := 0.95 ## quanto dura
const FURO := 27.0 ## meia largura de cada furo da grade

const JEITO := {
	"maoLeve": "trombada", "parenteses": "parenteses", "porcento": "fatias",
	"resto": "mordidas", "restao": "mordidas", "fiscalTres": "reguas", "fiscalSeis": "reguas", "fiscalNove": "reguas",
	"oito": "infinito", "dado": "dados", "relogio": "ponteiros", "onze": "colunas", "umDez": "colunas", "umUm": "chuva",
	"grude": "dupla", "duplaA": "dupla", "duplaB": "reguas", "juros": "juros", "reflexo": "cacos", "intimacao": "papeis", "cupido": "flechas", "carcereiro": "grades", "cadeado": "chaveiros", "prefeito": "divisao", "prefeitoVidro": "cacos",
	"cobrador": "gancho", "boleto": "boletos", "bolaNeve": "bolaNeve", "frenteFria": "frio", "avaliador": "martelo", "fiador": "papeis", "devedor": "corrente", "avesso": "sombra", "conta": "extrato", "parcela": "papeis", "caderneta": "papeis", "menosCem": "perolas",
	"capanga": "navalhas", "gemeo": "tiroteio", "testador": "crivo", "riscado": "riscos", "crupie": "cartas", "seguranca": "soco", "falsoPrimo": "divisao", "noventaUm": "lista", "madrinha": "agulhas",
}

## O segundo ataque de cada um. Quem bate mais de uma vez na mesma luta alterna entre os dois.
const SEGUNDO := {
	"resto": "corrente", "restao": "corrente", "fiscalTres": "trena", "fiscalSeis": "trena", "fiscalNove": "carimbada", "duplaA": "trena", "duplaB": "carimbada",
	"maoLeve": "mordidas", "parenteses": "abraco", "porcento": "papeis",
	"dado": "estilhaco", "relogio": "sinos", "grude": "abraco", "juros": "parcelas", "intimacao": "carimbada", "cupido": "abraco",
	"capanga": "cerco", "gemeo": "corredor", "crupie": "roleta", "seguranca": "encontrao", "falsoPrimo": "cerco", "riscado": "corrente",
	"cobrador": "cerco", "boleto": "carimbada", "bolaNeve": "avalanche", "frenteFria": "geada", "avaliador": "trena", "fiador": "parcelas", "parcela": "parcelas",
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
var caido = null ## um de vocês, deitado na caixa: { id, p, em, folego }. Ficar ao lado dele levanta
var ergueu := "" ## quem você levantou
var parente = null ## um pedaço que vale o mesmo que você: { uid, valor, texto, p, v, em, persegue }. Encostar não machuca
var pegos := {} ## uid -> o que você guardou dele
var pode_soltar := false ## você e a Una sabem se separar por um instante
var solto := 0.0 ## quanto tempo ainda dá para ficar separado
var folego := 0.0 ## quanto falta para poder de novo
var abertura := 0.0 ## a que distância do meio cada metade está
var clima := "" ## o lugar da luta mexendo na caixa (nucleo/clima.gd)
var porta = null ## uma grade com dois furos em que só passa quem se separa: { uid, y, x, v, aula }
var gelado := 0.0 ## por quanto tempo o chão ainda escorrega
var _embalo := Vector2.ZERO
var corpo := "" ## de quem é a vez de desviar (nucleo/corpo.gd)
var moldura := "" ## o chefe manda até no papel: corredor, cela ou laco (_apertar)
var campo := Rect2(Vector2.ZERO, TAM) ## o pedaço da caixa em que dá para pisar agora
var duo = null ## dois que atacam juntos: os números deles se encontram no meio e fazem uma conta (_juntos)
var dado := RandomNumberGenerator.new()

## atacantes: [{ uid, tipo, valor }]; op: parente = { uid, valor, persegue }, soltar = true, porta = "aula" ou "sim"
func _init(atacantes: Array, semente := 0, op := {}) -> void:
	if semente: dado.seed = semente
	else: dado.seed = randi()
	for a in atacantes:
		var v := absf(N.real(a.valor))
		var k := clampf(0.6 + sqrt(v) * 0.22, 0.7, 2.0) / pow(atacantes.size(), 0.55)
		var j: String = a.get("jeito", SEGUNDO[a.tipo] if int(a.get("vez", 0)) % 2 and SEGUNDO.has(a.tipo) else JEITO.get(a.tipo, "chuva"))
		fontes.append({ "uid": a.uid, "v": v, "k": k, "jeito": j, "t": espera + fontes.size() * 0.35, "i": 0, "texto": N.texto(a.valor), "novo": true, "tipo": a.get("tipo", ""), "avesso": N.negativo(a.valor) and not j in DIREITO, "partido": not N.inteiro(a.valor) })
		if fontes[-1].partido: fontes[-1].k *= 1.3 # quem é pedaço joga pedaços: menores e mais depressa
		fontes[-1].ritmo = { "duvida": 0.5, "raiva": 1.15 }.get(a.get("animo", ""), 1.0)
		acertos[a.uid] = 0
		if j == "cacos": espelhada = true
	if op.get("curta", false): dura = 2.9
	dura += 0.5 * (atacantes.size() - 1)
	pode_soltar = op.get("soltar", false); clima = op.get("clima", ""); moldura = op.get("moldura", ""); corpo = op.get("corpo", "")
	if op.has("juntos"): duo = { "a": _fonte(op.juntos[0]), "b": _fonte(op.juntos[1]), "va": N.de(op.juntos[2]), "vb": N.de(op.juntos[3]), "eu": op.juntos[4], "fase": "", "t": espera, "i": 0, "sinal": "", "p": TAM / 2 }
	if op.has("porta"): porta = { "uid": atacantes[0].uid, "y": -22.0, "x": TAM.x / 2, "v": 150.0, "aula": op.porta == "aula", "em": 1.4 if op.porta == "aula" else dado.randf_range(1.6, 2.6) }
	if op.has("parente"):
		var q: Dictionary = op.parente; var lado := 1 if dado.randf() < 0.5 else -1
		parente = { "uid": q.uid, "valor": N.de(q.valor), "texto": N.texto(q.valor), "persegue": q.get("persegue", false), "em": 1.5 if q.get("persegue", false) else dado.randf_range(1.1, 2.2), "idade": 0.0,
			"p": Vector2(TAM.x / 2 - lado * (TAM.x / 2 + 20), dado.randf_range(56, TAM.y - 56)), "v": Vector2(lado * 235, 0) }
		if parente.persegue: parente.p = Vector2(TAM.x / 2, -24)
	if op.has("caido"): caido = { "id": op.caido, "p": Vector2(TAM.x * (0.16 if dado.randf() < 0.5 else 0.84), TAM.y - 58), "em": 0.8, "folego": 0.0 }
	gota = { "p": Vector2(dado.randf_range(50, TAM.x - 50), dado.randf_range(40, TAM.y - 40)), "em": dado.randf_range(1.2, 2.2), "vida": 2.6 }
	if moldura != "": gota.p.x = TAM.x / 2 + (gota.p.x - TAM.x / 2) * 0.25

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
	if pular and recarga <= 0:
		pulo = Corpo.pulo(corpo); recarga = pulo + 0.55; ev.append(["pulo"])
		if corpo == "treze" and Corpo.varrer(self): ev.append(["varreu"])
	if corpo == "cinco" and Corpo.palma(self, tempo - d): ev.append(["palma"])
	if mexe.length() > 1: mexe = mexe.normalized()
	if mexe != Vector2.ZERO: olhar = mexe
	gelado = maxf(0, gelado - d)
	var quer := mexe * VEL * (2.3 if pulo > 0 else Clima.pisa(clima, eu)) * Corpo.passo(corpo)
	_embalo = quer if pulo > 0 or not gelo() else _embalo.lerp(quer, 1 - exp(-4.5 * d)); _apertar(); eu = grampo(eu + _embalo * d)
	_separar(d, soltar, ev)
	if tempo < dura + espera - 0.5 and not calma():
		if duo != null: _juntos(d, ev)
		for f in fontes: if duo == null or f != duo.a and f != duo.b: _atacar(f, d)
	_impactos()
	var inteiro := d; d *= Clima.passo(clima, tempo) * (1.0 if clima != "holofote" else 1.4 if Clima.na_luz(clima, eu, tempo) else 0.85); var sopra := Clima.rajada(clima, tempo) * inteiro
	eu = grampo(eu + Vector2(sopra * 0.8, 0))
	for b in balas:
		b.idade = b.get("idade", 0.0) + d
		if sopra != 0 and not b.has("caixa") and not b.has("pendulo"): b.p.x += sopra
		if b.has("cai"): b.v.y += b.cai * d
		if b.has("acel"): b.v += b.acel * d
		if b.has("mira"): _mirar(b)
		if b.has("pendulo"): _pendurar(b, d)
		b.p += b.v * d
		if b.has("onda"): b.p.y = b.onda[0] + sin(b.idade * 3.2 + b.onda[2]) * b.onda[1]
		if b.has("quica"):
			_quicar(b)
			if b.has("solta") and b.get("bateu", -1.0) == b.idade and absf(b.v.y) > 60: _estilhacar(b)
		if b.has("balanca"): b.p.x = b.x0 + sin(b.idade * 2.6 + b.balanca) * 46
		if b.has("cresce"): b.r = minf(b.r + b.cresce * d, 46)
		if b.has("rola"): b.p.y = b.r if b.has("avesso") != b.has("teto") else TAM.y - b.r
		if b.has("parte") and b.idade > b.parte: _partir(b)
	balas.append_array(novas); novas = []
	balas = balas.filter(func(b): return b.idade < b.get("dura", 9.0) and (b.has("larga") or Rect2(-Vector2(90, 90), TAM + Vector2(180, 180)).has_point(b.p)))
	for l in linhas:
		if l.avisa > 0: l.avisa -= d
		else: l.ativa -= d
		if l.has("gira") and l.avisa <= 0: l.ang += l.gira * inteiro; l.b = l.a + Vector2.from_angle(l.ang) * 420 # o ponteiro é dono do próprio passo
	linhas = linhas.filter(func(l): return l.ativa > 0)
	for c in casas:
		if c.avisa > 0: c.avisa -= d
		else: c.ativa -= d
	casas = casas.filter(func(c): return c.ativa > 0)
	for a in aneis: a.r += a.v * d
	aneis = aneis.filter(func(a): return a.r < 420 and a.r > 10)
	d = inteiro
	if intocavel <= 0 and pulo <= 0:
		var u = _pancada()
		if u != null:
			acertos[u] += 1; intocavel = 0.8; ev.append(["acerto", u])
	if parente != null and tempo > parente.em and (porta == null or tempo < porta.em): _parente(d, ev)
	if porta != null and tempo > porta.em: _porta(d, ev)
	if caido != null and tempo > caido.em and corpos().any(func(o): return caido.p.distance_to(o) < PERTO):
		caido.folego += d / LEVANTA
		if caido.folego >= 1: ergueu = caido.id; caido = null; ev.append(["ergueu"])
	if gota != null and tempo > gota.em:
		gota.vida -= d
		if corpos().any(func(o): return gota.p.distance_to(o) < 26): gota = null; pegou_gota = true; ev.append(["gota"])
		elif gota.vida <= 0: gota = null
	return ev

func _vale(uid: int) -> bool: return acertos[uid] < MAX_ACERTOS
func reflexo() -> Vector2: return Vector2(TAM.x - eu.x, eu.y)
## Onde você está: num lugar só, ou em dois, quando a Una se solta.
func corpos() -> Array: return [eu] if abertura < 6 else [_dentro(eu - Vector2(abertura, 0)), _dentro(eu + Vector2(abertura, 0))]
func raio() -> float: return Corpo.raio(corpo) if abertura < 6 else 5.0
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

func _fonte(uid: int) -> Dictionary: return fontes.filter(func(f): return f.uid == uid)[0]
func gelo() -> bool: return gelado > 0 or clima == "gelo"
func grampo(o: Vector2) -> Vector2: return o.clamp(campo.position + Vector2(RAIO + 4, RAIO + 4), campo.end - Vector2(RAIO + 4, RAIO + 4))
## A moldura fecha devagar e empurra quem estiver no caminho; encostar nela não machuca.
## corredor: fila indiana, no meio · cela: um quadradinho que troca de lugar · laco: o fio aperta e passeia
func _apertar() -> void:
	if moldura == "": return
	var t := tempo - espera - 0.2; var k := smoothstep(0.0, 0.9, t) * (1 - smoothstep(dura - 1.0, dura - 0.4, t)); var fim := Rect2(Vector2.ZERO, TAM)
	match moldura:
		"corredor": fim = Rect2(TAM.x / 2 - 130, 0, 260, TAM.y)
		"cela": fim = Rect2(TAM.x / 2 - 125 + 165 * clampf(sin(t * 1.5) * 1.5, -1, 1), 18, 250, TAM.y - 36)
		"laco": fim = Rect2(TAM.x / 2 - 190 + 90 * sin(t * 0.9), 22 + 14 * sin(t * 2.1), 380, TAM.y - 44)
	campo = Rect2(fim.position * k, TAM + (fim.size - TAM) * k)
## Dois do mesmo bando, um de cada lado. O sinal aparece no ponto do encontro, e você lê a conta antes de ela acontecer.
## +: vira um número maior que vem atrás de você, e a batida abre uma onda com um vão. −: sobra um número pequeno e ligeiro.
## Se não sobra nada, tudo o que estava na caixa some junto. Se o que sobra é você, não machuca: é um pedaço igual.
func _juntos(d: float, ev: Array) -> void:
	duo.t -= d
	if duo.t > 0: return
	match duo.fase:
		"":
			duo.i += 1; duo.sinal = "+" if duo.i % 2 else "−"; duo.fase = "avisa"; duo.t = 0.75
			if duo.sinal == "−" and N.real(duo.vb) > N.real(duo.va): var x = duo.a; duo.a = duo.b; duo.b = x; x = duo.va; duo.va = duo.vb; duo.vb = x # o maior perde o menor
			duo.p = Vector2(TAM.x / 2 + dado.randf_range(-110, 110), clampf(eu.y, 40, TAM.y - 40))
			for k in 2: linhas.append({ "a": Vector2(0.0 if k == 0 else TAM.x, duo.p.y), "b": duo.p, "larg": 0.0, "avisa": 0.75, "ativa": 0.01, "uid": [duo.a, duo.b][k].uid, "forma": "mira" })
		"avisa":
			duo.fase = "voa"; duo.t = 0.6
			for k in 2:
				var de := Vector2(-30.0 if k == 0 else TAM.x + 30.0, duo.p.y); balas.append({ "p": de, "v": (duo.p - de) / 0.6, "r": 20.0, "forma": "conta", "texto": [duo.a, duo.b][k].texto, "dura": 0.6, "uid": [duo.a, duo.b][k].uid })
		"voa":
			duo.fase = ""; duo.t = 1.55; ev.append(["conta", duo.p])
			var r := N.operar(duo.va, duo.sinal, duo.vb, true)
			if not r.ok: return
			var u: int = [duo.a, duo.b][duo.i % 2].uid
			if N.zero(r.valor): balas.clear(); aneis.clear(); return
			if parente == null and duo.eu != null and r.valor == duo.eu:
				parente = { "uid": u, "valor": r.valor, "texto": N.texto(r.valor), "persegue": false, "em": tempo, "idade": 0.0, "p": duo.p, "v": Vector2(70 * (1 if duo.p.x < TAM.x / 2 else -1), 0) }; return
			var vem: Vector2 = (eu - duo.p).normalized() if eu.distance_to(duo.p) > 1 else Vector2.UP
			if duo.sinal == "+":
				aneis.append({ "p": duo.p, "r": 24.0, "v": 190.0, "buraco": vem.angle() + dado.randf_range(-0.7, 0.7), "abre": 0.7, "uid": u })
				balas.append({ "p": duo.p, "v": vem * 95, "r": 24.0, "forma": "conta", "texto": N.texto(r.valor), "dura": 1.9, "uid": u })
			else: balas.append({ "p": duo.p, "v": vem.rotated(dado.randf_range(-0.5, 0.5)) * 265, "r": 12.0, "quica": true, "teto": true, "forma": "conta", "texto": N.texto(r.valor), "dura": 2.6, "uid": u })

## Quem está abaixo de zero ataca do avesso: o ataque é o mesmo, com o chão no teto.
func _atacar(f: Dictionary, d: float) -> void:
	var nb := balas.size(); var nl := linhas.size(); var na := aneis.size()
	if f.avesso: eu.y = TAM.y - eu.y
	call("_" + f.jeito, f, d * f.ritmo)
	if f.avesso:
		eu.y = TAM.y - eu.y
		for b in balas.slice(nb):
			b.p.y = TAM.y - b.p.y; b.v.y *= -1; b.avesso = true
			if b.has("cai"): b.cai *= -1
			if b.has("acel"): b.acel.y *= -1
			if b.has("onda"): b.onda[0] = TAM.y - b.onda[0]; b.onda[1] *= -1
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
	if b.has("teto"):
		if b.p.y < b.r and b.v.y < 0 or b.p.y > TAM.y - b.r and b.v.y > 0: b.v.y *= -1; b.bateu = b.idade
	elif b.has("avesso"):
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
	# a badalada espera os ponteiros se abrirem: um pulo por vez
	var p := linhas.filter(func(l): return l.uid == f.uid and l.has("gira"))
	if f.v >= 13 and p.size() == 2 and absf(angle_difference(p[0].ang, p[1].ang)) > 1.5 and _hora(f, 1.9, d): aneis.append({ "p": f.centro, "r": 6.0, "v": 135.0, "buraco": (eu - f.centro).angle() + dado.randf_range(-1.0, 1.0), "abre": 0.55, "uid": f.uid })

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

# ---------- os segundos ataques ----------
## Restos de mãos dadas: uma fila que atravessa ondulando. Ninguém ali combinou a direção, mas ninguém solta.
func _corrente(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.75, d): return
	var lado := 1 if f.i % 2 else -1; var y := clampf(eu.y, 70, TAM.y - 70)
	var fase := dado.randf() * TAU; var n := roundi(4 + 1.6 * f.k); var v: float = lado * (150 + 28 * f.k)
	for i in n: balas.append({ "p": Vector2(TAM.x / 2 - lado * (TAM.x / 2 + 16 + i * 25), y), "v": Vector2(v, 0), "onda": [y, 58.0, fase], "idade": -i * 0.13, "r": 11.0, "forma": "boca", "uid": f.uid })

## A trena: duas paredes fecham em volta de uma faixa, medem você e abrem. Lá dentro ainda cai carimbo.
func _trena(f: Dictionary, d: float) -> void:
	if not _hora(f, 2.7, d): return
	var x := clampf(eu.x + dado.randf_range(-120, 120), 150, TAM.x - 150); var meia := maxf(66.0, 96.0 - 12 * f.k)
	# entram freando e voltam: chegam na faixa em 1,1 s
	for q in [[-TAM.x / 2 - 8, x - meia - TAM.x / 2], [TAM.x * 1.5 + 8, x + meia + TAM.x / 2]]:
		var a: float = q[1] - q[0]; balas.append({ "p": Vector2(q[0], TAM.y / 2), "v": Vector2(2 * a / 1.1, 0), "acel": Vector2(-2 * a / 1.21, 0), "r": 0.0, "caixa": Vector2(TAM.x, TAM.y + 20), "forma": "barra", "larga": true, "dura": 2.25, "uid": f.uid })
	linhas.append({ "a": Vector2(x, TAM.y / 2), "b": Vector2(x, TAM.y / 2), "larg": 78.0, "avisa": 1.25, "ativa": 0.16, "uid": f.uid, "forma": "carimbo" })

## Carimbada: a página inteira de uma vez, com um campo em branco.
func _carimbada(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.55, d): return
	var livre: int = f.get("livre", 0); livre = (livre + 1 + dado.randi() % 2) % 4; f.livre = livre
	var meio: int = f.i % 2 # uma página sim, outra não, as colunas andam meia casa: nenhum canto é seguro para sempre
	for i in 4 + meio:
		if i == livre + meio: continue
		for y in [0.28, 0.72]: var o := Vector2(TAM.x * (i + 0.5 - meio * 0.5) / 4, TAM.y * y); linhas.append({ "a": o, "b": o, "larg": 154.0, "avisa": 0.98, "ativa": 0.18, "uid": f.uid, "forma": "carimbo" })

## O dado grande: cada vez que bate no chão, espalha tantas fichas quantas a face mandar.
func _estilhaco(f: Dictionary, _d: float) -> void:
	if not f.novo: return
	f.novo = false
	var lado := 1 if dado.randf() < 0.5 else -1
	balas.append({ "p": Vector2(TAM.x / 2 - lado * 250, 0), "v": Vector2(lado * (110 + 20 * f.k), 40), "r": 30.0, "cai": 330.0, "quica": true, "solta": true, "forma": "dado", "face": dado.randi_range(1, 6), "uid": f.uid })
func _estilhacar(b: Dictionary) -> void:
	var cima := -1 if not b.has("avesso") else 1
	for i in b.face: novas.append({ "p": b.p + Vector2(0, cima * 14), "v": Vector2.from_angle(cima * (PI / 2) + (i - (b.face - 1) / 2.0) * 0.36) * 190, "cai": -cima * 120.0, "r": 6.0, "forma": "tiro", "uid": b.uid, "idade": 0.0 })

## Sinos: pesos de relógio que balançam de um lado ao outro. Depois das dez, dois.
func _sinos(f: Dictionary, _d: float) -> void:
	if not f.novo: return
	f.novo = false
	var n := 2 if f.v >= 10 else 1; var meio := TAM.x / 2 + (0 if fontes.size() == 1 else (-110 if fontes.find(f) % 2 else 110))
	for i in n: balas.append({ "p": Vector2(meio, -60), "v": Vector2.ZERO, "pendulo": [Vector2(meio, -70), 215.0 - i * 78, 1.12, 1.3 + 0.25 * f.k, PI * i], "r": 23.0 - i * 5, "forma": "sino", "dura": 99.0, "uid": f.uid })
func _pendurar(b: Dictionary, d: float) -> void:
	var q: Array = b.pendulo; var a: float = sin(b.idade * q[3] + q[4] - PI / 2) * q[2]; var o: Vector2 = q[0] + Vector2(sin(a), cos(a)) * q[1] * smoothstep(0.0, 0.6, b.idade)
	if b.has("avesso"): o.y = TAM.y - o.y
	b.v = (o - b.p) / d if b.idade > 0.05 else Vector2.ZERO
	if b.idade <= 0.05: b.p = o

## Abraço: um vem de cada lado, na sua altura, e se encontram onde você estava.
func _abraco(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.95, d): return
	var o := Vector2(clampf(eu.x, 60, TAM.x - 60), clampf(eu.y, 20, TAM.y - 20)); var t := maxf(0.95, 1.5 - 0.2 * f.k); var pe: bool = f.i % 3 == 0
	for s in [-1, 1]:
		var p := o + (Vector2(0, s * (TAM.y / 2 + 90)) if pe else Vector2(s * TAM.x * 0.55, 0))
		balas.append({ "p": p, "v": (o - p) / t, "r": 15.0, "forma": "coracao", "dura": t + 0.12, "uid": f.uid })

## Doze parcelas: uma escada de boletos, cada um caindo um pouco depois do outro. A última é maior.
func _parcelas(f: Dictionary, d: float) -> void:
	if f.get("faltam", 0) > 0:
		f.ate -= d
		if f.ate <= 0:
			f.ate += 0.15; f.faltam -= 1; var i: int = 11 - f.faltam
			if i == f.carencia: return # a que o banco deixa você pular
			balas.append({ "p": Vector2(f.x + f.lado * i * 53, -24), "balanca": 0.0, "x0": f.x + f.lado * i * 53, "v": Vector2(0, 120 + 9 * i + 16 * f.k), "r": 13.0 if i < 11 else 22.0, "forma": "papel", "uid": f.uid })
	if not _hora(f, 2.5, d): return
	f.lado = 1 if f.i % 2 else -1; f.x = 28.0 if f.lado > 0 else TAM.x - 28; f.faltam = 12; f.ate = 0.0; f.carencia = dado.randi_range(2, 8)

## Cerco: fazem uma roda em volta de você e entram um por um.
func _cerco(f: Dictionary, d: float) -> void:
	if not _hora(f, 2.1, d): return
	var n := roundi(3 + 1.2 * f.k); var gira := dado.randf() * TAU; var c := Vector2(clampf(eu.x, 100, TAM.x - 100), TAM.y / 2)
	for i in n: balas.append({ "p": c + Vector2.from_angle(gira + TAU * i / n) * Vector2(150, 104), "v": Vector2.ZERO, "mira": [0.0, 0.62 + i * 0.24, 0.84 + i * 0.24, 330 + 20 * f.k], "r": 12.0, "nasce": true, "forma": "navalha", "uid": f.uid })

## Corredor: tiro cerrado em cima e embaixo, com um vão que sobe e desce. É andar junto ou levar.
func _corredor(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.17, d): return
	var c := TAM.y / 2 + sin(f.i * 0.17 * (0.8 + 0.12 * f.k) + (0.0 if f.uid % 2 else 0.4)) * 62; var vai := -1 if fontes.find(f) == 0 else 1
	# com dois gêmeos, cada um cuida de um lado do vão
	for s in ([-1, 1] if fontes.size() == 1 else [vai]):
		for i in 3: balas.append({ "p": Vector2(TAM.x + 12, c + s * (50 + i * 34)), "v": Vector2(-250, 0), "r": 7.0, "forma": "tiro", "uid": f.uid })

## Roleta: gira no meio da mesa e solta fichas em espiral.
func _roleta(f: Dictionary, d: float) -> void:
	if f.novo: # a mesa avisa antes de rodar
		f.novo = false; f.sentido = 1 if dado.randf() < 0.5 else -1; f.t = 1.0
		linhas.append({ "a": TAM / 2, "b": TAM / 2, "larg": 64.0, "avisa": 0.95, "ativa": dura - 1.2, "uid": f.uid, "forma": "roleta" })
	if not _hora(f, 0.24, d): return
	for s in 2: balas.append({ "p": TAM / 2, "v": Vector2.from_angle(f.i * 0.33 * f.sentido + PI * s) * (120 + 16 * f.k), "r": 9.0, "forma": "ficha", "cor": f.i % 2, "uid": f.uid })

## Encontrão: o ombro do segurança toma metade da caixa. Ele sempre avisa de que lado, porque é educado.
func _encontrao(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.7, d): return
	var alto: float = TAM.y * 0.56; var y := alto / 2 if eu.y < TAM.y / 2 else TAM.y - alto / 2; var lado := 1 if f.i % 2 else -1
	linhas.append({ "a": Vector2(-6, y), "b": Vector2(TAM.x + 6, y), "larg": alto - 22, "avisa": 0.85, "ativa": 0.32, "inteira": 0.32, "lado": lado, "uid": f.uid, "forma": "ombro" })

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

## Bola de Neve, a segunda: a encosta inteira desce de viés. Sobra um claro na frente da avalanche, e ele anda com ela.
func _avalanche(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.45 * f.k, d): return
	var lado := 1 if f.i % 2 else -1; var v := Vector2(lado * 95.0, 125 + 14 * f.k); var chega := eu.x - v.x * (eu.y / v.y) + (1 if dado.randf() < 0.5 else -1) * dado.randf_range(75, 120)
	for i in range(-5, 16):
		var x := i * 60.0
		if absf(x - chega) > 56: balas.append({ "p": Vector2(x, -24 - 10 * (i % 2)), "v": v, "r": 13.0, "forma": "neve", "uid": f.uid })
## Frente Fria, a segunda: o chão vira gelo por um instante e a rajada vem de lado, com uma fresta.
func _geada(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.8, d): return
	gelado = 1.5; var lado := 1 if f.i % 2 else -1; var n := 7; var falta := int(eu.y / (TAM.y / n)); falta = clampi(falta + (2 if falta < 2 else -2 if falta > 4 else 2 if dado.randf() < 0.5 else -2), 0, n - 1)
	for i in n:
		if absi(i - falta) > 1: balas.append({ "p": Vector2(TAM.x / 2 - lado * (TAM.x / 2 + 20 + absi(i - falta) * 22), (i + 0.5) * TAM.y / n), "v": Vector2(lado * (190 + 20 * f.k), 0), "r": 7.0, "forma": "floco", "uid": f.uid })

## Mão Leve: vem correndo da beirada, esbarra em você e volta por onde veio.
func _trombada(f: Dictionary, d: float) -> void:
	if not _hora(f, 0.66, d): return
	var lado := 1 if f.i % 2 else -1; var y := clampf(eu.y + dado.randf_range(-34, 34), 20, TAM.y - 20)
	for k in 2 if f.i % 3 == 0 else 1:
		balas.append({ "p": Vector2(TAM.x / 2 - lado * (TAM.x / 2 + 16 + k * 46), y + k * 26), "v": Vector2(lado * 470, 0), "acel": Vector2(-lado * 330, 0), "r": 13.0, "dura": 3.0, "forma": "virgula", "uid": f.uid })

## Dona Parênteses: um abraço que fecha em volta de você. Sai-se por onde ele não encosta.
func _parenteses(f: Dictionary, d: float) -> void:
	if aneis.any(func(a): return a.uid == f.uid and a.r > 46) or not _hora(f, 0.4, d): return # um abraço de cada vez
	var c := eu.clamp(Vector2(70, 70), TAM - Vector2(70, 70))
	var deita := PI / 2 if f.i % 3 == 0 else 0.0 # de vez em quando ela deita o abraço, e a saída passa para os lados
	for k in [0.0, PI]: aneis.append({ "p": c, "r": 178.0, "v": -(104.0 + 16 * f.k), "buraco": k + deita, "abre": PI - 1.05, "uid": f.uid })

## Dez Por Cento: corta a caixa em dez fatias, e só duas são suas.
func _fatias(f: Dictionary, d: float) -> void:
	if casas.any(func(c): return c.uid == f.uid) or not _hora(f, 0.35, d): return # uma cobrança de cada vez
	var w := TAM.x / 10.0; var anda := dado.randi_range(1, 3); var minha := clampi(int(eu.x / w) + (anda if eu.x < TAM.x / 2 else -anda - 1), 0, 8)
	for i in 10: # as de longe caem antes: dá para ver para que lado correr
		var longe := minha - i if i < minha else i - minha - 1
		if longe > 0: casas.append({ "q": Rect2(i * w, 0, w, TAM.y), "avisa": 1.25 - 0.1 * f.k - 0.06 * longe, "ativa": 0.26, "uid": f.uid })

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

## Menos Cem: o abraço dela. Dois braços de pérola fecham dos lados, na sua altura. Sobra o chão ou o teto.
func _bracos(f: Dictionary, d: float) -> void:
	if not _hora(f, 1.9, d): return
	var cy := clampf(eu.y, 70, TAM.y - 70)
	for lado in [-1, 1]:
		for i in 7:
			var a := (i - 3) * 0.33
			balas.append({ "p": Vector2(TAM.x / 2 + lado * (TAM.x / 2 + 34) - lado * 62 * (1 - cos(a)), cy + 62 * sin(a)), "v": Vector2(-lado * (170 + 16 * f.k), 0), "r": 9.0, "forma": "perola", "uid": f.uid })

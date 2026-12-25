class_name Corrida
extends RefCounted
## Fuga ladeira abaixo, sem tela: quatro faixas, coisas no caminho e a Régua atrás.
## Passar por uma caixa joga aquela conta em quem persegue. Zerou (ou passou do zero), ficou para trás.

const FAIXAS := 4
const ESQ := 0.0
const DIR := 1280.0
const CASA := 330.0 ## onde a cama corre quando ninguém mexe
const RODAS := 5
const BOAS := [["−", 3], ["−", 5], ["−", 8], ["−", 9], ["÷", 2], ["÷", 3]]
const RUINS := [["+", 4], ["+", 7], ["×", 2]]

var y := 1.5 ## faixa, com meio-termo
var x := CASA
var vel := 380.0
var rodas := RODAS
var tempo := 0.0
var intocavel := 0.0
var coisas: Array[Dictionary] = [] ## { x, f, tipo: barril|buraco|barraca|caixa|roda, sinal, num }
var tiros: Array[Dictionary] = [] ## { f, avisa, ativa }
var ondas: Array = [] ## { nome, valor, quem, [tempo] }
var onda := -1
var atras := {} ## quem persegue agora
var descanso := 1.6 ## respiro entre um perseguidor e outro
var fim := ""
var conta := { "caixas": 0, "batidas": 0, "trocas": 0, "raspoes": 0 }
var _rumo := 0.0 ## para que lado você ia na última vez que mexeu
var dado := RandomNumberGenerator.new()
var _fila := 0.8
var _tiro := 2.0
var _livre := 1

func _init(quem: Array, semente := 0) -> void:
	ondas = quem
	if semente: dado.seed = semente
	else: dado.seed = randi()

func passo(d: float, mexe: Vector2) -> Array:
	var ev := []
	if fim != "": return ev
	tempo += d; intocavel = maxf(0, intocavel - d)
	vel = move_toward(vel, 400.0 + 45.0 * maxi(onda, 0), 30 * d)
	if mexe.y != 0: _rumo = signf(mexe.y); y = clampf(y + mexe.y * 5.4 * d, 0, FAIXAS - 1)
	else: y = move_toward(y, encaixe(), 5.4 * d)
	x = clampf(x + mexe.x * 260 * d, 230, 620)
	if atras.is_empty():
		descanso -= d
		if descanso <= 0:
			onda += 1
			if onda >= ondas.size(): fim = "venceu"; ev.append(["venceu"]); return ev
			atras = ondas[onda].duplicate(); atras.valor = N.de(atras.valor); atras.f = 1.5; atras.x = -160.0; atras.resta = atras.get("tempo", 0.0); _tiro = 2.4
			ev.append(["onda", onda])
	else:
		atras.x = move_toward(atras.x, 92.0, 150 * d); atras.f = move_toward(atras.f, y, 0.9 * d)
		_atirar(d, ev)
		if atras.has("tempo"):
			atras.resta -= d
			if atras.resta <= 0: _largar(ev, "desistiu")
	_encher(d)
	for c in coisas: c.x -= vel * d
	for c in coisas:
		if c.has("foi") or absf(c.x - x) > (62.0 if c.tipo in ["caixa", "roda"] else 72.0) or absf(c.f - y) > 0.56: continue
		match c.tipo:
			"caixa": c.foi = true; _jogar(c, ev)
			"roda": c.foi = true; rodas = mini(RODAS, rodas + 1); ev.append(["roda"])
			_: if intocavel <= 0: c.foi = true; _bater(ev)
	for c in coisas: # passou rente: conta como raspão
		if c.has("foi") or c.has("viu") or c.tipo in ["caixa", "roda"] or c.x > x - 72: continue
		c.viu = true
		if intocavel <= 0 and absf(c.f - y) < 0.85: conta.raspoes += 1; ev.append(["raspou", c.f])
	coisas = coisas.filter(func(c): return c.x > -140 and not (c.has("foi") and c.tipo in ["caixa", "roda"]))
	for t in tiros:
		if t.avisa > 0:
			t.avisa -= d
			if t.avisa <= 0: ev.append(["tiro", t.f])
		else: t.ativa -= d
		if t.avisa <= 0 and t.ativa > 0 and intocavel <= 0 and absf(t.f - y) < 0.5: _bater(ev)
	tiros = tiros.filter(func(t): return t.ativa > 0)
	return ev

## Soltou a tecla no meio do caminho: a cama termina de entrar na faixa para onde você ia.
func encaixe() -> float:
	if _rumo == 0: return y # ainda nem pegou no volante
	var perto := roundf(y)
	if absf(y - perto) < 0.22: return perto
	return clampf(ceilf(y) if _rumo > 0 else floorf(y), 0, FAIXAS - 1)

func _bater(ev: Array) -> void:
	intocavel = 1.3; rodas -= 1; conta.batidas += 1; ev.append(["bateu"])
	if rodas <= 0: rodas = RODAS; intocavel = 2.5; conta.trocas += 1; tiros = []; ev.append(["trocou"])

func _jogar(c: Dictionary, ev: Array) -> void:
	conta.caixas += 1
	if atras.is_empty() or atras.has("tempo"): ev.append(["caixa", c.sinal, c.num, null, null]); return
	var antes: Vector3i = atras.valor
	var r := N.operar(antes, c.sinal, c.num, true)
	if not r.ok: return
	atras.valor = r.valor if r.valor.y <= Batalha.PICADO else N.de(roundi(N.real(r.valor)))
	ev.append(["caixa", c.sinal, c.num, antes, atras.valor])
	if N.real(atras.valor) <= 0: _largar(ev, "zero" if N.zero(atras.valor) else "avesso")

func _largar(ev: Array, como: String) -> void:
	ev.append(["largou", onda, como]); atras = {}; tiros = []; descanso = 2.2

## Quanto maior o número de quem persegue, mais réguas voam.
func _atirar(d: float, ev: Array) -> void:
	_tiro -= d
	if _tiro > 0: return
	var v := absf(N.real(atras.valor)); _tiro = clampf(3.0 - sqrt(v) * 0.16, 1.25, 3.0)
	var minha := roundi(y); var alvos := [minha]
	if atras.has("tempo"): alvos = [(minha + 2) % FAIXAS] # este erra de propósito
	elif v >= 50: alvos.append((minha + (1 if dado.randf() < 0.5 else FAIXAS - 1)) % FAIXAS)
	for f in alvos: tiros.append({ "f": f, "avisa": 0.85, "ativa": 0.28 })
	ev.append(["mira"])

## Cada fileira deixa sempre uma faixa livre, a no máximo uma de distância da anterior.
func _encher(d: float) -> void:
	_fila -= d * vel / 400.0
	if _fila > 0: return
	_fila = 0.92
	_livre = clampi(_livre + dado.randi_range(-1, 1), 0, FAIXAS - 1)
	var faixas := range(FAIXAS).filter(func(f): return f != _livre); _baralhar(faixas)
	var n := 1 + int(dado.randf() < 0.55) + int(onda >= 1 and dado.randf() < 0.25)
	for i in mini(n, faixas.size()): coisas.append({ "x": DIR + 90 + dado.randf_range(0, 50), "f": faixas[i], "tipo": ["barril", "buraco", "barraca"][dado.randi() % 3] })
	if rodas <= 2 and dado.randf() < 0.3: coisas.append({ "x": DIR + 110, "f": _livre, "tipo": "roda" })
	elif not atras.is_empty() and not atras.has("tempo") and dado.randf() < 0.8:
		var q: Array = BOAS[dado.randi() % BOAS.size()] if n >= 3 or dado.randf() < 0.62 else RUINS[dado.randi() % RUINS.size()]
		coisas.append({ "x": DIR + 110, "f": _livre, "tipo": "caixa", "sinal": q[0], "num": q[1] })
func _baralhar(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1): var j := dado.randi() % (i + 1); var t = a[i]; a[i] = a[j]; a[j] = t

## Quem dirige sozinho: serve para os testes e para quem deixou a esquiva no automático.
func piloto() -> Vector2:
	var melhor := y; var nota := -INF
	for f in FAIXAS:
		var n := -absf(f - y) * 1.6
		for c in coisas:
			var falta: float = c.x - x
			if falta < -60 or falta > 560 or absf(c.f - f) > 0.56: continue
			var peso := 1.0 - falta / 760.0
			if c.tipo == "caixa": n += (9.0 if c.sinal in ["−", "÷"] else -14.0) * peso
			elif c.tipo == "roda": n += 10 * peso
			else: n -= 40 * peso * peso
		# mudar de faixa sem raspar em quem está do lado
		for c in coisas:
			if c.tipo in ["caixa", "roda"] or c.x - x > 120 or c.x - x < -80: continue
			if c.f > minf(y, f) - 0.56 and c.f < maxf(y, f) + 0.56: n -= 45
		for t in tiros: if absf(t.f - f) < 0.5: n -= 34 if t.avisa < 0.45 else 10
		if n > nota: nota = n; melhor = f
	return Vector2(0, clampf((melhor - y) * 6, -1, 1))

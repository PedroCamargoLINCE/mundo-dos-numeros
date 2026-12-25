class_name Caixote
## Caixotes numerados. Empurrou, anda uma casa. Empurrou contra outro, os dois viram um, com a soma pintada do lado.
## Até caixote: neste mundo, encostar soma. No gelo o caixote escorrega até bater (nucleo/gelo.gd).
## Uma balança (`balanca=<regra de portão>`, como "=3", `par`, `m12`) com o caixote certo em cima destranca a porta de `abre=`
## e marca a bandeira de `marca=`. Saiu do mapa, os caixotes voltam para o lugar; o que abriu fica aberto.
## `arruma=1` numa coisa faz dela o jeito de pôr tudo de volta sem sair.

static func valor(c: Dictionary) -> int: return int(c.caixote)
static func em(m: Mundo, p: Vector2i):
	for c in m.coisas:
		if c.has("caixote") and c.x == p.x and c.y == p.y and m.ativa(c): return c
	return null

## O chão desta casa aceita um caixote? Parede, gente, móvel e porta não; balança, sim.
static func cabe(m: Mundo, p: Vector2i) -> bool:
	if p == m.aqui() or Mundo.SOLIDOS.contains(m.chao(p)) or m.fixo.has(p): return false
	var c = m.coisa_em(p)
	return c == null or c.has("balanca") or c.tipo == "marca"

## Empurra o caixote `c` para o lado `d`. Devolve { ok, juntou (o caixote que recebeu a soma, ou null), casas }.
static func empurrar(m: Mundo, c: Dictionary, d: Vector2i) -> Dictionary:
	var r := { "ok": false, "juntou": null, "casas": 0, "coisa": c }
	var p := Vector2i(c.x, c.y)
	while true:
		var q := p + d
		var o = em(m, q)
		if o != null:
			o.caixote = str(valor(o) + valor(c)); c.sumiu = true; c.x = q.x; c.y = q.y
			r.ok = true; r.juntou = o; r.casas += 1
			m.e.bandeiras.somasDeCaixote = m.v("somasDeCaixote") + 1
			return r
		if not cabe(m, q): break
		p = q; c.x = p.x; c.y = p.y; r.ok = true; r.casas += 1
		if not Gelo.tem(m, p): break
	return r

## Olha as balanças do mapa. Devolve as que acabaram de acertar o peso.
static func pesar(m: Mundo) -> Array:
	var novas := []
	for b in m.coisas:
		if not b.has("balanca") or not m.ativa(b) or pesou(m, b): continue
		var c = em(m, Vector2i(b.x, b.y))
		if c == null or not Mundo.regra(b.balanca)[1].call(N.de(c.caixote)): continue
		m.e.bandeiras["pesou:%s:%s" % [m.e.mapa, b.id]] = 1
		if b.has("marca"): m.e.bandeiras[b.marca] = 1
		if b.has("abre"): m.e.bandeiras["aberta:%s:%s" % [m.e.mapa, b.abre]] = 1
		novas.append(b)
	return novas

static func pesou(m: Mundo, b: Dictionary) -> bool: return bool(m.v("pesou:%s:%s" % [m.e.mapa, b.id]))

## Tudo de volta para onde o mapa manda.
static func arrumar(m: Mundo) -> void:
	for c in m.coisas:
		if not c.has("caixote"): continue
		c.x = c.x0; c.y = c.y0; c.sumiu = false; c.caixote = str(m.mapa().coisas[c.id].caixote)

## O que o narrador diz de uma balança.
static func ler(b: Dictionary) -> String: return "Uma balança de chão, com um mostrador. Ela diz: *%s*." % Mundo.regra(b.balanca)[0]

# ---------- o que o Mundo chama ----------
## Você encostou no caixote e continuou andando.
static func empurrao(m: Mundo, c: Dictionary) -> bool:
	if m.ocupado or not _vai(m, c): return false
	await m.rodar(func(): await _empurra(m, c))
	return true

## Dá para empurrar daqui, para onde você olha? (sem mexer em nada)
static func _vai(m: Mundo, c: Dictionary) -> bool:
	var d: Vector2i = Mundo.DIRS[m.e.dir]; var q := Vector2i(c.x, c.y) + d
	return Vector2i(c.x, c.y) - d == m.aqui() and (em(m, q) != null or cabe(m, q))

static func _empurra(m: Mundo, c: Dictionary) -> void:
	var r := empurrar(m, c, Mundo.DIRS[m.e.dir])
	await m.ui.efeito("caixote", r)
	if r.juntou != null and not m.v("visto.caixoteSoma") and Roteiro.cenas.has("caixoteSoma"): await Roteiro.rodar("caixoteSoma", m)
	for b in pesar(m):
		await m.ui.efeito("balanca", { "coisa": b })
		if b.has("cena"): await Roteiro.rodar(b.cena, m)

## Z (ou o clique) num caixote empurra, igual a andar contra ele. Numa balança, lê o mostrador. No que arruma a sala, arruma.
static func olhar(m: Mundo, c: Dictionary) -> void:
	var cx = em(m, m.aqui() + Mundo.DIRS[m.e.dir])
	if cx != null and (c == cx or c.has("balanca")):
		if _vai(m, cx): await _empurra(m, cx)
		else: await m.narrar("O caixote de *%s* não vai para esse lado. Tem coisa atrás." % cx.caixote)
	elif c.has("arruma"):
		if c.has("cena"): await Roteiro.rodar(c.cena, m)
		arrumar(m); await m.ui.efeito("arruma", {})
	elif c.has("balanca"): await m.narrar(ler(c))
	else: await m.narrar("Um caixote. Do lado, pintado à mão: *%s*." % c.caixote)

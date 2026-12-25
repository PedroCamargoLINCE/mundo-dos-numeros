class_name Mao
extends RefCounted
## A mão esquerda. Depois da soma ela é da Una, e faz o que você não mandou: afana o bolso de quem não está olhando.
## Você fala com Z. Ela mexe com X. O que ela tira, você pode devolver. O desenho está em docs/MECANICAS.md.

const ALCANCE := 3 ## até quantas casas alguém enxerga o que a mão faz
const PAREDE := "#!^$@"

## O que a mão faria agora com a coisa c: { t, c, quem }.
## t: "" nada · "afanar" · "devolver" · "deixar" (zerado: ela deixa em vez de tirar) · "nao" (criança) · "olho" (quem está vendo)
static func olhar(m: Mundo, c) -> Dictionary:
	var r := { "t": "", "c": c, "quem": null }
	if c == null or not m.v("maoSolta") or not c.tipo in ["npc", "loja"] or not m.ativa(c) or not c.has("nome"): return r
	var k := chave(c.nome)
	var ja: int = m.e.bandeiras.get("afanou." + k, 0)
	if c.has("crianca"): r.t = "nao" if not m.v("maoRecusou." + k) else ""; return r
	if N.zero(N.de(c.get("valor", "1"))): r.t = "deixar" if ja == 0 and m.e.virgulas > 0 else ""; return r
	if ja == 1:
		if tem(m, Bolsos.de(c)): r.t = "devolver"
		return r
	if ja != 0 or m.v("olhoVivo." + k): return r
	r.quem = quem_ve(m, c)
	r.t = "olho" if r.quem != null else "afanar"
	return r

## Quem está vendo você agora, a começar pela própria vítima. null se ninguém.
static func quem_ve(m: Mundo, c: Dictionary):
	if ve(m, c): return c
	for o in m.coisas:
		if o == c or not m.ativa(o): continue
		if o.tipo in ["npc", "loja"] and not o.has("crianca") and o.get("humor", "") != "dorme" and ve(m, o): return o
		if o.tipo == "bicho" and o.has("fiscal") and absi(o.x - m.e.x) + absi(o.y - m.e.y) <= ALCANCE + 1 and _sem_parede(m, Vector2i(o.x, o.y), m.aqui()): return o
	return null

## Cada um enxerga um leque para o lado em que está virado. De costas ninguém vê nada.
static func ve(m: Mundo, o: Dictionary) -> bool:
	if o.get("humor", "") == "dorme" or N.zero(N.de(o.get("valor", "1"))): return false
	var d := m.aqui() - Vector2i(o.x, o.y); var f: Vector2i = Mundo.DIRS[o.get("dir", "b")]
	var frente := d.x * f.x + d.y * f.y; var lado := absi(d.x * f.y) + absi(d.y * f.x)
	return frente > 0 and lado <= frente and frente <= ALCANCE and _sem_parede(m, Vector2i(o.x, o.y), m.aqui())

static func _sem_parede(m: Mundo, a: Vector2i, b: Vector2i) -> bool:
	var n := maxi(absi(b.x - a.x), absi(b.y - a.y))
	for i in range(1, n):
		var p := Vector2i(roundi(lerpf(a.x, b.x, float(i) / n)), roundi(lerpf(a.y, b.y, float(i) / n)))
		if PAREDE.contains(m.chao(p)) or m.fixo.has(p): return false
	return true

## “Seu Sete” → “SeuSete”: o nome que as marcas e as condições das cenas usam (afanou.SeuSete).
static func chave(nome: String) -> String:
	var s := ""
	for ch in nome: if ch.to_upper() != ch.to_lower(): s += ch
	return s

## Você ainda tem o que ela tirou?
static func tem(m: Mundo, b: Dictionary) -> bool:
	match b.t:
		"virgulas": return m.e.virgulas >= b.n
		"item": return m.e.itens.get(b.id, 0) > 0
		"vestigio": return m.e.vestigios.get(N.chave(b.id), 0) > 0
	return false

## Aperta X. Devolve true se a mão fez alguma coisa.
static func usar(m: Mundo, c) -> bool:
	var o := olhar(m, c)
	if o.t == "": return false
	await m.rodar(func():
		var k := chave(c.nome); var b := Bolsos.de(c)
		match o.t:
			"nao":
				m.e.bandeiras["maoRecusou." + k] = 1
				await m.narrar(_vez(m, "maoNao", Bolsos.NAO))
			"olho":
				await m.ui.efeito("maoVista", { "coisa": c, "quem": o.quem })
				var t := _vez(m, "maoOlho", Bolsos.OLHO).replace("{quem}", o.quem.get("chama", o.quem.get("nome", "o fiscal")))
				await m.narrar(t.substr(0, 1).to_upper() + t.substr(1))
			"deixar":
				m.e.bandeiras["afanou." + k] = 3; m.e.virgulas -= 1; _soma(m, "deixados")
				await m.ui.efeito("mao", { "coisa": c, "volta": false })
				await m.narrar(Bolsos.DEIXA)
			"afanar":
				if b.t == "nada": # ela olhou e não quis
					m.e.bandeiras["afanou." + k] = 2; _soma(m, "poupados")
					await m.ui.efeito("mao", { "coisa": c, "volta": false }); await m.narrar(b.texto); return
				m.e.bandeiras["afanou." + k] = 1; _soma(m, "afanados"); m.e.vigiar(2)
				await m.ui.efeito("mao", { "coisa": c, "volta": true })
				if b.has("cena"): await Roteiro.rodar(b.cena, m)
				else: await m.narrar(b.texto)
				await _dar(m, b, 1)
				if not b.has("cena"): await _una(m)
			"devolver":
				m.e.bandeiras["afanou." + k] = 2; _soma(m, "devolvidos"); m.e.vigiar(-3)
				await m.ui.efeito("mao", { "coisa": c, "volta": false })
				await _dar(m, b, -1)
				if b.has("devolve_cena"): await Roteiro.rodar(b.devolve_cena, m)
				else: await m.narrar(b.get("devolve", _vez(m, "maoDevolve", Bolsos.DEVOLVE)))
	)
	return true

static func _dar(m: Mundo, b: Dictionary, s: int) -> void:
	match b.t:
		"virgulas": await m.comando("virgulas", [str(b.n * s)], {})
		"item":
			m.e.guardar_item(b.id, s)
			if s > 0: await m.ui.efeito("item", { "id": b.id, "quantos": 1 })
		"vestigio":
			m.e.guardar_vestigio(N.chave(b.id), s)
			if s > 0: await m.ui.efeito("vestigio", { "valor": N.de(b.id), "quantos": 1 })

## Depois que a Una começa a falar, de vez em quando ela comenta o próprio serviço.
static func _una(m: Mundo) -> void:
	if not m.v("unaVoz") or m.v("afanados") % 3 != 0: return
	await m.falar("Una", _vez(m, "maoUna", Bolsos.UNA))

static func _soma(m: Mundo, q: String) -> void: m.e.bandeiras[q] = m.e.bandeiras.get(q, 0) + 1
static func _vez(m: Mundo, q: String, lista: Array) -> String:
	var i: int = m.e.bandeiras.get("rodizio." + q, 0); m.e.bandeiras["rodizio." + q] = i + 1
	return lista[i % lista.size()]

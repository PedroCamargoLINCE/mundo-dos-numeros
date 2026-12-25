class_name Vestir
## Adereços vestidos: cada um fica com uma pessoa do grupo, aparece no desenho dela e só vale enquanto ela estiver junto.
## O item diz o que é em `adereco`: { "lugar", "veste", e o que faz }. As falas moram em dados/cenas/x_progressao_vestir.txt:
## `veste_<item>_<quem>` quando há uma própria, senão `vestir_<quem>`.
##   vida: integridade máxima de quem usa · inicio: tinta a mais no começo da luta · gratis: a primeira conta da pessoa sai de graça
##   retalho: vida por gente poupada (nucleo/colcha.gd) · botao: tinta por gente zerada (nucleo/botoes.gd)
##   disfarce: os outros miram menos nela · abafa: ela sofre um quarto a menos · firme: uma vez por luta, não cai

const ANTES := { "gorro": 4, "alianca": 7, "colete": 10, "novelo": 9 } ## quanto cada um dava a todos, só de estar no bolso
const TIRA := { "cabeca": ["chapeu", "coco"] } ## o que a pessoa já usava e sai para dar lugar

static func e_adereco(id: String) -> bool: return Itens.TODOS.get(id, {}).has("adereco")
static func de(id: String) -> Dictionary: return Itens.TODOS[id].adereco
static func usados(e: Estado, quem: String) -> Array: return e.vestidos.keys().filter(func(i): return e.vestidos[i] == quem and e.itens.get(i, 0) > 0)

## A pessoa como ela está agora, com o que ganhou. É o que todo desenho de herói usa.
static func heroi(e: Estado, quem: String) -> Dictionary:
	var g: Dictionary = Gente.HEROIS[quem]
	var usa := usados(e, quem)
	if usa.is_empty(): return g
	var roupa: Array = Array(str(g.get("veste", "")).split(" ", false))
	for i in usa: roupa = roupa.filter(func(x): return not x in TIRA.get(de(i).lugar, []))
	return g.merged({ "veste": " ".join(roupa + usa.map(func(i): return de(i).veste + (str(clampi(e.retalhos, 1, Colcha.CABEM)) if de(i).has("retalho") else str(Botoes.cheio(e)) if de(i).has("botao") else ""))) }, true)

static func soma(e: Estado, quem: String, q: String) -> int:
	var s := 0
	for i in usados(e, quem): s += int(de(i).get(q, 0)) + (Colcha.vida(e) if q == "vida" and de(i).has("retalho") else Botoes.inicio(e) if q == "inicio" and de(i).has("botao") else 0)
	return s

## Entrega o adereço. quem = "" guarda no bolso. O que a pessoa usava no mesmo lugar volta para o bolso.
static func por(e: Estado, id: String, quem: String) -> void:
	e.vestidos.erase(id)
	if quem != "":
		for i in usados(e, quem): if de(i).lugar == de(id).lugar: e.vestidos.erase(i)
		e.vestidos[id] = quem
	for h in e.vida: if Gente.HEROIS.has(h): e.vida[h] = mini(e.vida[h], e.vida_max(h))

## Chegou um adereço novo: com quem fica?
static func oferecer(m: Mundo, id: String) -> void:
	var e := m.e
	if not e_adereco(id) or e.itens.get(id, 0) < 1 or e.vestidos.has(id): return
	var quem := "voce"
	if e.grupo.size() > 1:
		var r: int = await m.escolher("", "*%s*. Com quem fica?" % Itens.TODOS[id].nome, e.grupo.map(func(h): return "Comigo" if h == "voce" else Gente.HEROIS[h].nome) + ["No bolso, por enquanto"])
		if r >= e.grupo.size(): return
		quem = e.grupo[r]
	por(e, id, quem)
	await m.ui.efeito("vestiu", { "id": id, "quem": quem })
	for cena in ["veste_%s_%s" % [id, quem], "vestir_" + quem]:
		if Roteiro.cenas.has(cena): await Roteiro.rodar(cena, m); return

## Jogo de antes dos adereços vestidos: o que estava no bolso acha dono sozinho, começando por quem usa menos coisa.
## Ninguém acorda mais fraco: o que o bolso dava a todos continua valendo para quem usa menos que isso (`bolsoAntigo`).
static func arrumar(e: Estado) -> void:
	var antes: int = ANTES.keys().reduce(func(s, i): return s + (ANTES[i] if e.itens.get(i, 0) > 0 else 0), 0)
	if antes: e.bandeiras.bolsoAntigo = antes
	for id in e.itens:
		if not e_adereco(id): continue
		var livres: Array = e.grupo.filter(func(h): return not usados(e, h).any(func(i): return de(i).lugar == de(id).lugar))
		if livres.is_empty(): continue
		livres.sort_custom(func(a, b): return usados(e, a).size() < usados(e, b).size())
		por(e, id, livres[0])

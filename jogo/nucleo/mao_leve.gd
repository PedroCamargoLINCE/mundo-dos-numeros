class_name MaoLeve
## O ladrão de vírgulas. Rouba no meio da luta e tenta ir embora na rodada seguinte.
## Se escapa, gasta o dinheiro em roupa, e aparece com ela na próxima vez. Quem pega ele leva de volta tudo o que ele já roubou no jogo.
## Bandeiras: `levaram` (quantas vezes escapou) e `levado` (quanto, somado).
const LEVA := 12
const ROUPA := ["boina luva", "cartola luva", "cartola monoculo cravo luva"]
const VOLTA := ["", "Gostaram da cartola? Foram *vocês* que pagaram.", "Comprei um monóculo. Agora eu vejo o seu bolso de longe."]

static func roubar(b: Batalha, i: Dictionary, ev: Array) -> void:
	var q := mini(LEVA, b.bolso)
	i.memoria.tem = q; b.bolso -= q
	ev.append({ "t": "roubou", "uid": i.uid, "quanto": q })
## Como ele aparece desta vez.
static func vestir(e: Estado, d: Dictionary) -> void:
	var n := mini(e.bandeiras.get("levaram", 0), ROUPA.size() - 1)
	d.veste = ROUPA[n]
	if n: d.apresenta = VOLTA[n]; d.volta = true
## No fim da luta: o que saiu do bolso e o que voltou para ele. Devolve quantas vírgulas entram (ou saem).
static func acertar(e: Estado, b: Batalha) -> int:
	var r := 0
	for i in b.inimigos:
		if i.get("tipo", "") != "maoLeve": continue
		if i.saida in ["zerado", "igualado"]:
			r += e.bandeiras.get("levado", 0); e.bandeiras.erase("levado"); e.bandeiras.erase("levaram")
		elif i.memoria.has("tem"):
			r -= i.memoria.tem; e.bandeiras.levado = e.bandeiras.get("levado", 0) + i.memoria.tem; e.bandeiras.levaram = e.bandeiras.get("levaram", 0) + 1
	return r

class_name Colcha
## Quem vocês deixam ir embora inteiro manda um retalho. A luta anota os tipos de gente poupada, e na próxima noite
## o pano está na beirada da cama. No terceiro alguém costura, e a colcha vira um adereço que cresce a cada gente nova.
## Só manda retalho quem tem a cena `retalho_<tipo>` em dados/cenas/x_progressao_colcha.txt.

const COSTURA := 3 ## com quantos retalhos vira colcha
const VIDA := 3 ## integridade máxima por retalho, para quem usa
const CABEM := 12 ## até quantos retalhos contam
const POR_NOITE := 2 ## até ela ficar pronta; depois, um a mais
const SAIDAS := ["igualado", "confessou", "baixa"] ## foi embora sendo alguém

static func anotar(e: Estado, b: Batalha) -> void:
	for i in b.inimigos:
		var t: String = i.get("tipo", "")
		if i.get("saida", "") in SAIDAS and Roteiro.cenas.has("retalho_" + t) and not t in e.poupados: e.poupados.append(t)

## Devolve se foi noite de estreia: o primeiro retalho, ou a colcha pronta.
static func noite(m: Mundo) -> bool:
	var e := m.e; var tinha := e.retalhos
	if not m.v("somou"): return false
	for k in POR_NOITE + int(e.retalhos >= COSTURA):
		if e.retalhos >= e.poupados.size(): break
		var t: String = e.poupados[e.retalhos]
		if e.retalhos == 0: await Roteiro.rodar("retalhoPrimeiro", m)
		await Roteiro.rodar("retalho_" + t, m)
		e.retalhos += 1
		if e.retalhos == COSTURA:
			await Roteiro.rodar("colchaPronta", m)
			await m.comando("item", ["colcha"], {})
	if e.retalhos > maxi(tinha, COSTURA): # um aviso só, no fim
		await m.ui.efeito("dom", { "nome": "Mais um retalho" if e.retalhos - tinha == 1 else "Mais %d retalhos" % (e.retalhos - tinha), "sobre": "A colcha tem %d. Integridade máxima de quem usa: +%d." % [e.retalhos, vida(e)] })
		await m.ui.efeito("vestiu", {})
	return e.retalhos > tinha and tinha < COSTURA and (tinha == 0 or e.retalhos >= COSTURA)

static func vida(e: Estado) -> int: return mini(e.retalhos, CABEM) * VIDA

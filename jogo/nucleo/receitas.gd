class_name Receitas
## Cartas da Vó. Em cada cidade há uma caixa de correio (comando `vale`) que leva dinheiro para casa. A Vó paga com ele o que deve
## desde a Tabuada, e na noite seguinte responde com uma receita de cozinha, que é truque de fuga disfarçado: a Régua abre as cartas.
## Textos em dados/cenas/x_progressao_receitas.txt: `receita_<id>`. Quantas já chegaram: marca `receitas`. Vale a caminho: marca `vale`.

const TODAS := [
	{ "id": "bolo", "custa": 30, "nome": "Bolo de Ar", "sobre": "A vigilância sobe um terço a menos." },
	{ "id": "caldo", "custa": 60, "nome": "Caldo de Osso", "sobre": "Comida recupera metade a mais." },
	{ "id": "cafe", "custa": 100, "nome": "Café de Três Dias", "sobre": "A primeira luta depois de dormir começa com o tinteiro cheio." },
	{ "id": "pao", "custa": 150, "nome": "Pão com Recheio", "sobre": "Quem cai na luta não perde mais vírgulas." },
	{ "id": "sal", "custa": 220, "nome": "Sal Grosso", "sobre": "Tudo custa um quinto a menos nas lojas." },
	{ "id": "avental", "custa": 300, "nome": "Conta paga", "sobre": "A Vó não deve mais nada a ninguém." },
]

static func tem(e: Estado, id: String) -> bool:
	for k in mini(e.bandeiras.get("receitas", 0), TODAS.size()): if TODAS[k].id == id: return true
	return false

## A caixa de correio.
static func caixa(m: Mundo) -> void:
	var e := m.e; var n: int = m.v("receitas")
	if not m.v("somou"): return
	if m.v("semCorreio"): await Roteiro.rodar("valeFechado", m); return
	if m.v("vale"): await Roteiro.rodar("valeACaminho", m); return
	if n >= TODAS.size(): await Roteiro.rodar("valeNaoMande", m); return
	if not m.v("valePrimeira"): e.bandeiras.valePrimeira = 1; await Roteiro.rodar("valePrimeira", m)
	var custa: int = TODAS[n].custa
	if e.virgulas < custa: await m.narrar("O menor envelope que a Vó não devolveria leva %d vírgulas. Você tem %d." % [custa, maxi(0, e.virgulas)]); return
	if await m.escolher("", "Mandar dinheiro para a Vó?", ["Mandar %d vírgulas" % custa, "Agora não"]) != 0: return
	e.bandeiras.vale = 1
	await m.comando("virgulas", [str(-custa)], {})
	await Roteiro.rodar("valeMandou", m)

## Ao dormir. Devolve se chegou carta. Com a marca `semCorreio`, que é da história, nenhuma carta sai nem chega, e ninguém diz por quê.
static func noite(m: Mundo) -> bool:
	var e := m.e
	if not m.v("vale") or m.v("semCorreio"): return false
	var r: Dictionary = TODAS[m.v("receitas")]
	e.bandeiras.erase("vale"); e.bandeiras.receitas = m.v("receitas") + 1
	await Roteiro.rodar("receita_" + r.id, m)
	await m.ui.efeito("dom", { "nome": r.nome, "sobre": r.sobre })
	return true

static func vigia(e: Estado, q: int) -> int: return ceili(q * 2 / 3.0) if q > 0 and tem(e, "bolo") else q
static func cura(e: Estado, q: int) -> int: return ceili(q * 1.5) if tem(e, "caldo") else q
static func preco(e: Estado, q: int) -> int: return ceili(q * 0.8) if tem(e, "sal") else q

## Comida repartida com o grupo, fora da luta. Dupla que divide o prato aproveita mais (nucleo/duplas.gd).
static func dividir(e: Estado, quanto: int) -> void:
	for h in e.grupo: e.vida[h] = mini(e.vida_max(h), e.vida[h] + ceili(cura(e, quanto) / float(e.grupo.size()) * Duplas.prato(e, h)))

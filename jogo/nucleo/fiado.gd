class_name Fiado
## Comprar sem ter: as vírgulas ficam abaixo de zero, e a caderneta é a mesma em toda loja que aceita (`fiado=cena` no mapa).
## De quem ela é só se conta no ato 4 (docs/atos/4_abaixo.md). Aqui ninguém diz o nome.
## Marcas: `caderneta` (já assinou), `fiadoDevia` (tem conta aberta), `fiadoPago` (quantas contas fechou), `noVermelho` (sem juros).

const JURO := 0.1 ## por noite dormida
const PAGINA := 20 ## quanto cabe na primeira página
const POR_NIVEL := 5
const POR_CONTA := 10 ## quem paga ganha uma página maior
const CONTAS := 3 ## até quantas contas pagas isso vale

## O teto só vale para comprar. A história e os juros podem passar dele.
static func teto(m: Mundo) -> int: return PAGINA + POR_NIVEL * m.e.nivel + POR_CONTA * mini(m.v("fiadoPago"), CONTAS)
static func cabe(m: Mundo, preco: int) -> bool: return m.e.virgulas - preco >= -teto(m)
## "compra": tem as vírgulas. "fiado": vai para a caderneta. "oferece": aqui fazem fiado, mas você ainda não assinou. "cheia": não cabe na página. "nao".
static func como(m: Mundo, c: Dictionary, preco: int) -> String:
	if m.e.virgulas >= preco: return "compra"
	if not c.has("fiado"): return "nao"
	if not cabe(m, preco): return "cheia" if m.v("caderneta") else "nao"
	return "fiado" if m.v("caderneta") and m.v("visto." + c.fiado) else "oferece"

## A primeira vez em cada loja é uma conversa. Devolve se dá para levar.
static func oferecer(m: Mundo, c: Dictionary) -> bool:
	await Roteiro.rodar("fiadoOutra" if m.v("caderneta") else "fiadoAssinar" if m.v("visto." + c.fiado) else c.fiado, m)
	if m.v("caderneta"): m.e.bandeiras["visto." + c.fiado] = 1
	return bool(m.v("caderneta"))

static func anotar(m: Mundo) -> void:
	m.e.bandeiras.fiadoDevia = 1; m.e.bandeiras.fiado = m.v("fiado") + 1

## Ao abrir uma loja da caderneta com a conta paga, alguém risca a página.
static func fechar_conta(m: Mundo, c: Dictionary) -> void:
	if not c.has("fiado") or not m.v("fiadoDevia") or m.e.virgulas < 0: return
	m.e.bandeiras.fiadoDevia = 0; m.e.bandeiras.fiadoPago = m.v("fiadoPago") + 1
	await Roteiro.rodar("fiadoPagou", m)

## Cada noite a dívida cresce um pouco, até o dobro do que cabe na página.
static func noite(m: Mundo) -> void:
	var deve: int = m.v("devendo")
	if deve <= 0 or m.v("noVermelho") or deve >= 2 * teto(m): return
	var juro := ceili(deve * JURO)
	m.e.virgulas -= juro
	if not m.v("visto.fiadoNoite"): await Roteiro.rodar("fiadoNoite", m)
	else: await m.ui.efeito("juros", { "quantas": juro })

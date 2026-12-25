class_name Botoes
## O outro lado da colcha. De cada pessoa zerada sobra um botão no seu bolso. Ninguém dá lição: você só esvazia o bolso para dormir.
## Conta por `e.zerados`, então vale para jogo salvo antigo. Cenas `botao_1` a `botao_4` em dados/cenas/x_progressao_botoes.txt.
## Na terceira os botões ganham um vidro, que é adereço e enche no desenho. No Lago Zero (ato 4) a história pode devolver: `botoesDevolvidos`.

const NOITES := [1, 5, 12, 25] ## com quantos zerados cada noite acontece

static func noite(m: Mundo) -> bool:
	var n: int = m.v("noitesDeBotao")
	if not m.v("somou") or n >= NOITES.size() or tem(m.e) < NOITES[n]: return false
	m.e.bandeiras.noitesDeBotao = n + 1
	await Roteiro.rodar("botao_%d" % (n + 1), m)
	return true

static func tem(e: Estado) -> int: return maxi(0, e.zerados - e.bandeiras.get("botoesDevolvidos", 0))
## Tinta a mais no começo da luta para quem anda com o vidro: quem ouve chegar já sabe.
static func inicio(e: Estado) -> int: return clampi((tem(e) + 10) / 15, 0, 3)
## Quanto o vidro parece cheio, de 0 a 9.
static func cheio(e: Estado) -> int: return clampi(tem(e) / 4, 0, 9)

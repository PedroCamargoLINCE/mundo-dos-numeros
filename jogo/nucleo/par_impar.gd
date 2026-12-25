class_name ParImpar
## Par ou ímpar de bar. Cada um abre a mão com um a cinco dedos; soma par, leva quem pediu par, e leva a soma em vírgulas.
## Por isso a mão cheia é aposta alta e um dedo é aposta baixa. Quem joga é gente de dados/apostadores.gd, cada um com
## um vício de mão que ele mesmo conta sem querer. Numa cena: `parouimpar <id>`. Uma rodada por conversa.

const DEDOS := [1, 2, 4, 5]
const OPCOES := ["Um dedo", "Dois dedos", "Quatro dedos", "A mão inteira", "Hoje não"]
const MINIMO := 10 ## o máximo que uma rodada pode custar: cinco dedos de cada lado

static func k(id: String, nome: String) -> String: return "parimpar.%s.%s" % [id, nome]
## Quanto ainda dá para ganhar dele.
static func resta(m: Mundo, id: String) -> int: return maxi(0, int(Apostadores.TODOS[id].bolsa) - int(m.v(k(id, "saldo"))))
## O que ele vai pôr agora. Não tem sorte nenhuma: é o vício dele.
static func mao(m: Mundo, id: String) -> int:
	var a: Dictionary = Apostadores.TODOS[id]; var n: int = m.v(k(id, "rodadas"))
	match a.mania:
		"impares": return [3, 5, 1][n % 3]
		"copia": return int(m.v(k(id, "ultima"))) if n > 0 else 2
		"proprio": return a.dedos[n % a.dedos.size()]
	return 1 + m.dado.randi() % 5
## Você ganha com esta soma?
static func ganha(id: String, soma: int) -> bool: return (soma % 2 == 0) != (Apostadores.TODOS[id].lado == "par")

## Uma rodada: devolve { eu, ele, soma, ganhei, paga }, já com as vírgulas e as marcas acertadas.
static func rodada(m: Mundo, id: String, eu: int) -> Dictionary:
	var ele := mao(m, id); var soma := eu + ele; var venci := ganha(id, soma)
	var paga := mini(soma, resta(m, id) if venci else m.e.virgulas)
	var n: int = m.v(k(id, "rodadas"))
	m.e.bandeiras[k(id, "rodadas")] = n + 1; m.e.bandeiras[k(id, "ultima")] = eu
	m.e.bandeiras[k(id, "saldo")] = int(m.v(k(id, "saldo"))) + (paga if venci else -paga)
	m.e.bandeiras.paresOuImpares = m.v("paresOuImpares") + 1
	return { "eu": eu, "ele": ele, "soma": soma, "ganhei": venci, "paga": paga, "rodada": n }

static func jogar(m: Mundo, id: String) -> void:
	var a: Dictionary = Apostadores.TODOS[id]
	if resta(m, id) <= 0: await m.falar(a.nome, a.limpo); return
	if m.e.virgulas < MINIMO: await m.falar(a.nome, a.duro); return
	var r := await m.escolher(a.nome, a.chama, OPCOES)
	if r >= DEDOS.size(): return
	var j := rodada(m, id, DEDOS[r])
	await m.ui.efeito("parimpar", { "nome": a.nome, "eu": j.eu, "ele": j.ele })
	var falas: Array = a.perde if j.ganhei else a.ganha
	await m.falar(a.nome, "%s seu, %s meu: %s. %s. %s" % [N.nome(j.eu), N.nome(j.ele).to_lower(), N.nome(j.soma).to_lower(), "Par" if j.soma % 2 == 0 else "Ímpar", falas[j.rodada % falas.size()]])
	await m.comando("virgulas", [str(j.paga if j.ganhei else -j.paga)], {})
	if j.ganhei and resta(m, id) <= 0:
		m.e.bandeiras["limpou." + id] = 1; m.e.bandeiras.limpos = m.v("limpos") + 1
		await m.falar(a.nome, a.limpo)

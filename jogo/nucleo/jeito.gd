class_name Jeito
## O que só um do grupo sabe fazer no mapa. Uma coisa com jeito=meia é uma fresta: só a Meia passa.
## Uma coisa com jeito=treze está bamba: perto do Treze, cai. Sem a pessoa no grupo, o narrador só olha:
## é assim que o mundo mostra a fresta e a pilha muito antes de alguém poder mexer nelas.
## O que a coisa guarda vai escrito nela, como num item: virgulas=, vestigio=, item=, texto=, abre=<porta>, cena=. some=1 tira a coisa do caminho depois.
## E o azar do Treze, que não precisa de mapa: a primeira vez que uma ronda ia pegar você, ela tropeça (`azar`).

const ANTES := {
	"meia": ["Uma fresta na parede, da largura de um palmo. Passa meia pessoa, se tanto.", "Outra fresta. Um inteiro não passa nem de lado."],
	"treze": ["Está bem firme. Só cai com muito azar.", "Firme. Alguém empilhou isto com capricho e sem imaginar o pior."],
}
const DEPOIS := { "meia": "A fresta. A Meia já passou por ela e não deixou nem o pó.", "treze": "Já caiu tudo o que tinha para cair." }
const ENTRA := {
	"meia": ["A Meia entra na fresta de lado. Para ela, de lado e de frente dá no mesmo.", "A Meia some na fresta.", "A Meia olha a fresta, olha você, suspira e entra."],
	"treze": ["O Treze chega perto, com todo o cuidado.", "O Treze nem chega perto. Só olha."],
}
const TAXA := ["Metade é minha. Taxa de fresta.", "Metade para cada um. Eu sou uma pessoa coerente.", "Dividido por quem entrou e por quem ficou olhando. Dá isso aí."]
const INTEIRO := ["Isto não dá para partir no meio. Eu tentei.", "Fica com você. Vai para a conta."]
const DESCULPA := ["Desculpa.", "Eu nem encostei. Desculpa.", "Com licença. Desculpa."]
const TOMBO := 7 ## tiques que a ronda fica no chão

static func chave(m: Mundo, c: Dictionary) -> String: return "jeito:%s:%s" % [m.e.mapa, c.id]
static func feito(m: Mundo, c: Dictionary) -> bool: return bool(m.v(chave(m, c)))
static func _vez(m: Mundo, marca: String, lista: Array) -> String:
	var n: int = m.v(marca); m.e.bandeiras[marca] = n + 1
	return lista[n % lista.size()]

static func usar(m: Mundo, c: Dictionary) -> void:
	var q: String = c.jeito
	if feito(m, c):
		await m.narrar(DEPOIS[q]); return
	if not q in m.e.grupo:
		await m.narrar(c.antes if c.has("antes") else _vez(m, "viuJeito." + q, ANTES[q])); return
	var nome: String = Gente.HEROIS[q].nome
	await m.narrar(_vez(m, "jeitos." + q, ENTRA[q]))
	if q == "treze": await m.falar(nome, "Com licença.")
	await m.ui.efeito("jeito", { "coisa": c, "quem": q })
	m.e.bandeiras[chave(m, c)] = 1
	if q == "treze": await m.falar(nome, _vez(m, "desculpas", DESCULPA))
	if c.has("texto"): await m.narrar(c.texto)
	if c.has("virgulas"):
		var n := int(c.virgulas); var meu := n
		if q == "meia":
			meu = n - n / 2
			await m.falar(nome, _vez(m, "taxas", TAXA))
			if n % 2: await m.falar(nome, "A que sobrou é sua. Não se acostuma.")
		await m.comando("virgulas", [str(meu)], {})
	if c.has("vestigio"): await m.comando("vestigio", [c.vestigio], {})
	if c.has("item"): await m.comando("item", [c.item], {})
	if q == "meia" and (c.has("vestigio") or c.has("item")): await m.falar(nome, _vez(m, "inteiros", INTEIRO))
	if c.has("abre"): await m.comando("abre", ["%s:%s" % [m.e.mapa, c.abre]], {})
	await m.ui.efeito("conferir", {})
	if c.has("cena"): await Roteiro.rodar(c.cena, m)

## A ronda `c` ia pegar você agora. Com o Treze no grupo, na primeira vez ela tropeça. Devolve se tropeçou.
static func azar(m: Mundo, c: Dictionary) -> bool:
	if not "treze" in m.e.grupo or c.has("azarou") or c.has("corre"): return false
	c.azarou = true; c.pausa = TOMBO; c.viu = false
	m.e.bandeiras.azares = m.v("azares") + 1
	m.ui.efeito("azar", { "coisa": c })
	return true
static func caido(c: Dictionary) -> bool: return c.has("azarou") and c.pausa > 0

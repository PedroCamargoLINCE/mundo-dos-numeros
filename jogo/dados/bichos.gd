class_name Bichos
## Quem se enfrenta. Nas cenas e mapas, "tipo@valor" troca só o valor.
## padrao = a sequência de intenções; LOGICA = comportamento especial de chefes.

static var TODOS := {
	"resto": { "nome": "Resto", "valor": "1", "visual": "resto", "resto": true, "xp": 2, "virgulas": 2, "padrao": ["atacar", "atacar", { "t": "operar", "sinal": "+", "com": "1" }],
		"sobre": "O que sobra quando uma conta dá merda. Não tem facção, não tem nome e não tem educação. Só fome." },
	"restao": { "nome": "Restão", "valor": "7", "visual": "resto", "resto": true, "xp": 6, "virgulas": 6, "padrao": ["atacar", { "t": "operar", "sinal": "+", "com": "1" }],
		"sobre": "Vários Restos que se juntaram. Ninguém ali dentro concorda com nada, exceto que você parece gostoso." },
	"fiscalSeis": { "nome": "Fiscal Seis", "valor": "6", "veste": "quepe", "cor": "regua", "xp": 7, "padrao": ["atacar", { "t": "fechar", "sinal": "−" }],
		"sobre": "Agente da Régua. Mede tudo. Não pergunte onde ele guarda a trena." },
	"oito": { "nome": "Fiscal Oito", "valor": "8", "veste": "quepe", "cor": "regua", "forca": 1.15, "xp": 16, "virgulas": 8, "regras": { "nao_zera": true },
		"padrao": [
			{ "t": "atacar", "fala": "Cada número no seu lugar, porra! Perdão. Cada número no seu lugar." },
			{ "t": "operar", "sinal": "+", "com": "1", "fala": "Isto não é uma operação. É um… reforço regulamentar." },
			"atacar",
			{ "t": "fechar", "sinal": "−", "fala": "Artigo primeiro: ninguém tira porcaria nenhuma de ninguém." },
		],
		"sobre": "Correto, orgulhoso, passa a própria meia. Dorme de lado e sonha que é outra coisa." },
	# Desparelha
	"fiscalTres": { "nome": "Fiscal Três", "valor": "3", "veste": "quepe", "cor": "regua", "forca": 1.4, "xp": 6, "padrao": ["atacar", { "t": "operar", "sinal": "+", "com": "1" }],
		"sobre": "Estagiário da Régua. Quando ninguém olha, soma um. Depois se arrepende e escreve para a mãe." },
	"fiscalNove": { "nome": "Fiscal Nove", "valor": "9", "veste": "quepe", "cor": "regua", "forca": 1.4, "xp": 11, "regras": { "sem_crise": true }, "padrao": [{ "t": "fechar", "sinal": "−" }, "atacar", { "t": "fechar", "sinal": "+" }, "atacar"],
		"sobre": "Fecha um sinal por vez e foi treinado para não ter crises. É dele a caligrafia dos cartazes, e ele aceita elogios." },
	"dado": { "nome": "Dado Viciado", "valor": "4", "veste": "dado", "cor": "cor1", "forca": 1.7, "xp": 9, "virgulas": 6, "regras": { "sem_crise": true },
		"sobre": "Muda de valor quando bem entende. Dizem que era um Seis casado que foi comprar cigarro." },
	"relogio": { "nome": "Hora Solta", "valor": "9", "veste": "engrenagem", "cor": "cor2", "forca": 1.5, "xp": 12, "virgulas": 8, "regras": { "sem_crise": true },
		"sobre": "Uma hora que fugiu do mostrador. Quando chega às treze, senta a mão em todo mundo." },
	"onze": { "nome": "Presidente Onze", "valor": "11", "veste": "faixa", "cor": "cor2", "forca": 0.95, "xp": 30, "virgulas": 11, "regras": { "nao_zera": true, "sem_igual": true, "sem_vestigio": true },
		"padrao": [
			{ "t": "atacar", "fala": "Distância correta!" },
			{ "t": "operar", "sinal": "+", "com": "2", "fala": "Eu cresço sem deixar de ser ímpar. É uma questão de compostura." },
			{ "t": "atacar", "todos": true, "vezes": 0.7, "fala": "ORDEM NO RECINTO!" },
			{ "t": "fechar", "sinal": "−", "fala": "Nesta casa ninguém perde nada." },
		],
		"sobre": "Dois traços retos, lado a lado, que nunca encostaram. Defende a família. Não disse de quem." },
	"umDez": { "nome": "O Um que vale dez", "valor": "10", "veste": "faixa", "cor": "cor2", "xp": 0, "virgulas": 0, "regras": { "nao_zera": true, "gemeo": true, "sem_crise": true, "sem_vestigio": true },
		"padrao": [{ "t": "atacar", "vezes": 0.8, "fala": "Eu sou o que fica na FRENTE!" }, { "t": "esperar", "aviso": "não quer olhar para o lado" }],
		"sobre": "O traço da esquerda. Por estar na frente, sempre se achou a última bolacha do pacote. Um pacote de dez." },
	"umUm": { "nome": "O Um que vale um", "valor": "1", "veste": "flor", "cor": "cor2", "xp": 0, "virgulas": 0, "regras": { "nao_zera": true, "gemeo": true, "sem_crise": true, "sem_vestigio": true },
		"padrao": [{ "t": "operar", "sinal": "+", "com": "1", "fala": "Eu também sei crescer." }, { "t": "atacar", "vezes": 0.8 }],
		"sobre": "O traço da direita. Vale um. Carrega o outro nas costas há trinta anos e está de saco cheio." },
}

static var LOGICA := {
	"oito": { "ao_mudar": _oito },
	"dado": { "pensar": _dado },
	"relogio": { "pensar": _relogio },
	"onze": { "ao_mudar": _onze },
	"umDez": { "ao_igualar": _uns },
	"umUm": { "ao_igualar": _uns },
}

static func _dado(b: Batalha, i: Dictionary):
	if i.passo % 2 == 0: return "atacar"
	var f := b.dado.randi_range(1, 6)
	return { "t": "virar", "para": str(f), "aviso": "vai rolar" }

static func _relogio(_b: Batalha, i: Dictionary):
	var h := N.real(i.valor)
	if i.memoria.get("bateu", false): i.memoria.bateu = false; return { "t": "virar", "para": "1", "aviso": "vai voltar para a uma" }
	if h >= 13: i.memoria.bateu = true; return { "t": "atacar", "todos": true, "vezes": 1.3, "fala": "TREZE HORAS! BLEM! BLEM!", "aviso": "vai BATER em todos" }
	return { "t": "operar", "sinal": "+", "com": "1" } if i.passo % 3 else "atacar"

## O presidente foge de qualquer igualdade. Depois de quatro contas não aguenta e se parte nos dois Uns que sempre foi: um vale dez, o outro vale um.
static func _onze(b: Batalha, i: Dictionary, _antes: Vector3i, ev: Array) -> void:
	i.memoria.contas = i.memoria.get("contas", 0) + 1
	var igual := b.de_pe().any(func(h): return h.valor == i.valor)
	if i.memoria.contas < 4:
		if igual: _pular(i, N.operar(i.valor, "+", "2").valor, "+", "2", "Perto demais! DISTÂNCIA CORRETA!", ev)
		elif N.real(i.valor) <= 0: _pular(i, N.de(11), "=", "11", "Eu fico sempre com onze. SEMPRE.", ev)
		return
	if not (igual or N.real(i.valor) <= 3 or i.memoria.contas >= 6): return
	ev.append({ "t": "disse", "uid": i.uid, "texto": "Igual a quem? IGUAL A QUEM, SEU FILHO DE UMA SOMA? Eu sou ONZE! Eu sou um e… e…" })
	i.vivo = false; i.saida = "partiu"
	b.conta.xp += i.xp; b.conta.virgulas += i.virgulas
	var novos := []
	for t in ["umDez", "umUm"]:
		var d: Dictionary = TODOS[t].duplicate(true); d.tipo = t; d.merge(LOGICA[t])
		var n := b.entrar(d); b.planejar(n); n.novato = true; novos.append(n.uid)
	ev.append({ "t": "partiu", "uid": i.uid, "novos": novos })
	ev.append({ "t": "disse", "uid": novos[0], "texto": "Eu sou o DEZ. Ele é só o um. Nunca vi esse sujeito na minha vida." })
	ev.append({ "t": "disse", "uid": novos[1], "texto": "Trinta anos colado na sua bunda e você nunca me viu? A gente é o MESMO RISCO, seu merda!" })

## Na primeira vez que ficam iguais, os Uns se olham e se assustam: trocam de lugar, e quem valia um passa a valer dez.
static func _uns(b: Batalha, i: Dictionary, outro: Dictionary, ev: Array) -> bool:
	if i.memoria.get("olhou", false): return false
	var esq: Dictionary = i if i.tipo == "umDez" else outro
	var dir: Dictionary = outro if i.tipo == "umDez" else i
	ev.append({ "t": "disse", "uid": esq.uid, "texto": "Ei. Espera. Você tem a minha cara. Eu sou bonito pra caralho." })
	ev.append({ "t": "disse", "uid": dir.uid, "texto": "Então agora EU fico na frente! Trinta anos! MINHA VEZ!" })
	for p in [[esq, "1"], [dir, "10"]]:
		var antes: Vector3i = p[0].valor
		p[0].valor = N.de(p[1]); p[0].memoria.olhou = true
		p[0].padrao = [{ "t": "atacar", "todos": true, "vezes": 0.8, "fala": "Olha para a FRENTE!" }, { "t": "operar", "sinal": "+", "com": "1" }] if p[1] == "10" else [{ "t": "atacar" }, { "t": "operar", "sinal": "+", "com": "2" }]
		p[0].passo = 0
		ev.append({ "t": "virou", "uid": p[0].uid, "antes": antes, "depois": p[0].valor })
		b.planejar(p[0])
	return true

static func _pular(i: Dictionary, para: Vector3i, sinal: String, com: String, fala: String, ev: Array) -> void:
	var antes: Vector3i = i.valor
	i.valor = para
	ev.append({ "t": "disse", "uid": i.uid, "texto": fala })
	ev.append({ "t": "cresceu", "uid": i.uid, "sinal": sinal, "com": N.de(com), "antes": antes, "depois": para })

static func _oito(_b: Batalha, i: Dictionary, _antes: Vector3i, ev: Array) -> void:
	if not N.zero(i.valor): return
	i.valor = N.de(8)
	ev.append({ "t": "disse", "uid": i.uid, "texto": "Zerar um fiscal? O regulamento não prevê. Então essa merda não aconteceu." })
	ev.append({ "t": "cresceu", "uid": i.uid, "sinal": "+", "com": N.de(8), "antes": N.de(0), "depois": N.de(8) })

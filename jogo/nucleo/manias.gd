class_name Manias
## Habilidades que nascem da repetição. A luta conta o que você faz; na vez em que passa do limite, a mania já entra valendo,
## e alguém repara nela em voz alta. Uma por luta, no máximo, e só depois da primeira soma.
## vezes = quantas repetições · falas = [quem, texto], vale a primeira de quem está em condições de falar ("una" só depois que ela fala).

const TODAS := {
	"respiro": { "nome": "Fôlego de fugitivo", "vezes": 8, "sobre": "Respirar devolve 3 de tinta, e não 2.", "falas": [["una", "Respirou antes da besteira. Toda vez é assim."], ["voce", "Já fiz isso tantas vezes que o ar vem sozinho."]] },
	"una": { "nome": "A mão que vai antes", "vezes": 8, "sobre": "Usar a Una numa conta não custa tinta a mais.", "falas": [["una", "Nem precisa pedir. Eu já estava com a mão levantada."], ["voce", "A mão foi antes de eu mandar."]] },
	"dueto": { "nome": "Segunda voz", "vezes": 6, "sobre": "Conluio com o Cinco custa 1 de tinta a menos.", "falas": [["cinco", "Você entrou no tempo certo! Quem te ensinou? Fui eu, não fui? Fui eu."]] },
	"olho": { "nome": "Olho no olho", "vezes": 10, "sobre": "Quem iguala alguém recupera 5 de integridade, e o grupo ganha 1 de tinta.", "falas": [["una", "Você nem ergue mais a mão para bater. Percebeu?"], ["voce", "Eu conheço a cara que eles fazem. Eu já fiz essa cara."]] },
	"mao": { "nome": "Mão pesada", "vezes": 10, "sobre": "Zerar alguém devolve 1 de tinta. Ninguém do grupo comentou.", "falas": [["voce", "Foi rápido. Eu nem vi quem era."]] },
	"gole": { "nome": "Meio gole", "vezes": 10, "sobre": "O primeiro vestígio usado em cada luta volta para o bolso.", "falas": [["meia", "Meio gole. Guarda o resto. Vício também se economiza."], ["voce", "Só um pouco. Eu guardo o resto. É o que todo mundo diz."]] },
	"ajuda": { "nome": "De pé", "vezes": 3, "sobre": "Quem é levantado volta com metade da integridade, e não um terço.", "falas": [["una", "Levanta. Aqui ninguém deita sem eu mandar."], ["voce", "Vem. Eu já sei por onde te pegar."]] },
	"escudo": { "nome": "Costas largas", "vezes": 4, "sobre": "Quando o Treze entra na frente de alguém, dói um terço a menos.", "falas": [["treze", "Pode ser em mim. Eu já estou acostumado. Desculpa."]] },
	"liso": { "nome": "Corpo mole", "vezes": 8, "sobre": "Sair ileso de uma rodada devolve 2 de tinta, e não 1.", "falas": [["una", "Eu danço. Você só vem junto."], ["voce", "Eu estava pensando em outra coisa. Acho que é assim que se faz."]] },
	"corte": { "nome": "Preço de atacado", "vezes": 8, "sobre": "Dividir custa 1 de tinta a menos para a Meia.", "falas": [["meia", "Para mim sai mais barato. Eu conheço quem corta."]] },
	"baixa": { "nome": "Carimbo próprio", "vezes": 6, "sobre": "Cada baixa do Menos Quatro devolve 1 de tinta.", "falas": [["menosQuatro", "Mandei fazer um carimbo. Economiza caneta."]] },
}

## Conta mais uma vez. Se a mania nasceu agora, põe o evento na fila e devolve true.
static func contar(b: Batalha, id: String, ev: Array) -> bool:
	if id in b.manias: return false
	b.habitos[id] = b.habitos.get(id, 0) + 1
	if not b.pode_mania or b.mania_nova != "" or b.habitos[id] < TODAS[id].vezes: return false
	var f = null
	for x in TODAS[id].falas: if f == null and (x[0] == "una" and b.una_fala and b.heroi("voce") != null or b.de_pe().any(func(h): return h.id == x[0])): f = x
	if f == null: return false # sem ninguém para reparar, fica para a próxima
	b.manias.append(id); b.mania_nova = id
	ev.append({ "t": "mania", "id": id, "nome": TODAS[id].nome, "quem": f[0], "texto": f[1] })
	return true

## O que se repete ao fazer uma conta.
static func da_conta(a: Dictionary) -> String:
	if a.has("una"): return "una"
	if a.has("vestigio"): return "gole"
	if a.has("parceiro") and "cinco" in [a.heroi, a.parceiro]: return "dueto"
	return "corte" if a.heroi == "meia" and a.sinal == "÷" else ""

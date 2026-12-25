class_name Testemunhas
## Quem conhece quem, e o que cada bando diz quando vê um colega ser zerado (medo ou raiva) ou igualado (dúvida).

const BANDO := {
	"fiscalTres": "regua", "fiscalSeis": "regua", "fiscalNove": "regua", "duplaA": "regua", "duplaB": "regua",
	"capanga": "familia", "gemeo": "familia", "testador": "familia", "seguranca": "familia", "falsoPrimo": "familia", "crupie": "familia",
	"grude": "casal", "riscado": "riscados", "juros": "juros",
}
static func bando(i: Dictionary) -> String: return BANDO.get(i.get("tipo", ""), "")

## O que diz quem larga o que estava fazendo para bater no lugar de um colega em crise.
const COBRE := {
	"regua": ["Senta. Eu termino o seu turno.", "Alguém tem de ficar no balcão.", "Respira. Eu *carimbo* por você."],
	"familia": ["Primo em crise, primo na frente.", "Olha para mim, não para eles. Deixa comigo.", "Ele está bem. *Ele está bem.* Não está vendo que ele está bem?"],
}

## Na primeira vez que dois do mesmo bando fazem uma conta juntos, um deles diz.
const JUNTOS := {
	"regua": "Em duas vias. Eu entro por um lado, ele entra pelo outro.",
	"familia": "Você fecha a esquerda, primo. A gente se encontra no meio *deles*.",
	"casal": "Vem, meu bem. *Um, dois, já.*",
	"riscados": "Sozinho eu não sou ninguém. Encosta aqui.",
	"juros": "Somos *compostos*, afinal.",
}

const FALAS := {
	"regua": {
		"medo": ["Eu sou *estagiário*. Isso não estava no edital.", "Vou ali conferir uma coisa. Em outra cidade.", "Tem formulário para isso? Eu vou buscar o formulário."],
		"raiva": ["Ele me cobria às sextas.", "Ele tinha mãe. Eu *conheço* a mãe dele.", "Sabe quem vai ter de preencher a papelada dele? Eu."],
		"duvida": ["Vocês… são iguais. Isso pode?", "Eu não vi nada. Eu vi. Eu não sei o que eu vi.", "Ele nunca sorriu assim no escritório."],
	},
	"familia": {
		"medo": ["Primo, eu lembrei que não sou tão próximo.", "A Família entende. A Família vai ter de entender.", "Eu tenho *filhos*. Quer dizer. Não tenho. Ninguém tem."],
		"raiva": ["Era meu primo. Primo de *quem* não interessa.", "Agora é pessoal. Antes era pessoal também, mas eu disfarçava.", "Você sabe quantos de nós existem? Nem a gente sabe."],
		"duvida": ["Ele deixou alguém encostar. E não caiu nada do céu.", "Primo não é igual a ninguém. Foi o que me disseram.", "Eu preciso sentar um pouco."],
	},
	"casal": {
		"medo": ["Desliga você. Desliga você. *Desliga você.*", "Eu não sei fazer nada sozinho. Eu nem sei onde fica a chave de casa."],
		"raiva": ["A gente ia fazer dez anos em março!", "O QUE VOCÊ FEZ COM O MEU BEM?"],
		"duvida": ["Ele nunca me olhou desse jeito.", "Igual a *você*? E eu era o quê?"],
	},
	"riscados": {
		"medo": ["De novo não. Riscado uma vez já chega.", "Eu já vi isso acontecer. Foi comigo."],
		"raiva": ["Ele estava quase lembrando.", "Vocês são iguaizinhos a eles lá de dentro."],
		"duvida": ["Então dá para ser alguém de novo.", "Faz comigo também. Depois. Eu espero."],
	},
	"juros": {
		"medo": ["Podemos renegociar.", "Esta dívida acaba de prescrever."],
		"raiva": ["O saldo dele passa para você.", "Isso vai para o contrato."],
		"duvida": ["Quitado? Ninguém nunca *quitou*.", "Eu não sei calcular isso."],
	},
}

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

## Como o caderno chama cada bando.
const QUEM := { "regua": "a Régua", "familia": "a Família", "casal": "a turma dos casais", "riscados": "a gente riscada", "juros": "a firma de cobrança" }

## O que um deles diz no começo da luta, quando a fama de vocês chegou antes (nucleo/boato.gd). "engano" é de quem se preparou para a conta errada.
const BOATO := {
	"regua": {
		"contou": "O colega que correu fez um relatório. Vocês gostam de *{verbo}*.", "engano": "Isso não estava no relatório.",
		"medo": "São *eles*? Ninguém me disse que eram eles.", "duvida": "O pessoal que vocês pegaram voltou cantando. O que vocês fizeram com o pessoal?",
	},
	"familia": {
		"contou": "Meu primo saiu correndo, mas chegou em casa. Disse que vocês só sabem *{verbo}*.", "engano": "Eu vou *matar* aquele primo.",
		"medo": "Primo. São os do velório. De *todos* os velórios.", "duvida": "Tem três primos meus que não atendem mais o telefone. Estão felizes. É isso que me assusta.",
	},
	"casal": {
		"contou": "Uma amiga separou por causa de vocês. Falou que o negócio de vocês é *{verbo}*.", "engano": "Ela também mentia para o marido.",
		"medo": "São os que desfazem casal. Me larga. Não, não me larga.", "duvida": "Dizem que com vocês dá para ficar sozinho e não doer.",
	},
	"riscados": {
		"contou": "Um de nós escapou de vocês. Lembrava de uma palavra só: *{verbo}*.", "engano": "Ele nunca lembrou direito de nada.",
		"medo": "Vocês apagam o que sobrou. Eu tenho pouco.", "duvida": "Dizem que vocês devolvem o nome da gente.",
	},
	"juros": {
		"contou": "Consta no seu histórico: *{verbo}*, *{verbo}*, *{verbo}*.", "engano": "Movimentação atípica.",
		"medo": "Vocês são o motivo da inadimplência.", "duvida": "Soube de colegas quitados. Eles mandam cartão no Natal.",
	},
}

## A última coisa que alguém diz antes de zerar, cortada no meio como a do Sobrante. Só depois de vocês verem a Derivada, e uma vez por tipo no jogo inteiro.
## Sem reticências: a frase não hesita, ela acaba.
const ULTIMAS := {
	"fiscalTres": "Espera. Falta um mês para a minha aposentad", "fiscalSeis": "Alguém avisa lá em casa que hoje eu vou me atras", "fiscalNove": "Eu nunca quis multar ninguém, foi o",
	"duplaA": "Dezoito? Fica com o meu carim", "duplaB": "Doze? Eu não sei preencher sozinh", "grude": "Meu bem, eu deixei a sua janta no f", "cupido": "E eu, que nunca cheguei a me apaixon", "juros": "Pode descontar do m",
	"capanga": "Primo, segura o meu chap", "gemeo": "Diz para o meu irmão que o mais bonito era", "testador": "Engraçado. Eu nunca me test", "crupie": "A casa sempre g", "seguranca": "Eu tenho medo de escuro. Ninguém nunca pergunt",
	"falsoPrimo": "Está bem! Está bem! É *sete vezes s*", "riscado": "Lembrei. Eu lembrei! O meu nome é",
	"maoLeve": "Metade eu mandava para a minha", "parenteses": "Apaga a luz do corr", "porcento": "Dez por cento de n",
	"cobrador": "Risca do caderno aquela senhora do circ", "frenteFria": "Eu só queria que alguém abrisse a p", "avaliador": "Avaliado em", "fiador": "Eu assinei porque ele era meu ami", "devedor": "Amanhã eu pag",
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

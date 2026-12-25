class_name Missoes
## passos: o que aparece no caderno em cada ponto da missão.
const TODAS := {
	"una": { "nome": "Onde está a Una?", "principal": true, "passos": {
		"falarVo": "Fale com a Vó Nove, na casa ao lado do pomar.",
		"procurar": "A Una não apareceu para a Contagem. Procure no pomar, ao norte da vila.",
		"escola": "Siga a Una até a escola velha, no fundo do pomar.",
		"voltar": "Volte à vila e conte à Vó Nove o que aconteceu.",
		"ponte": "Saia da vila pela ponte, ao sul. O portão só abre para pares.",
		"estrada": "Siga a estrada até Desparelha e procure quem saiba da Integral.",
		"portao": "O portão de Desparelha só abre para ímpares. Dê o seu jeito, que lei é para quem lê.",
		"sinais": "Encontre os Sinais em Desparelha. O violeiro da praça parece saber de alguma coisa.",
		"conta": "Vá à taverna O Sobrante, coma, e peça a conta.",
		"quinze": "Descubra o que houve com a Conselheira Quinze. A casa dela fica do outro lado da praça.",
		"porao": "Desça pelo bueiro ao sul da cidade, com o violeiro.",
		"cracha": "Pegue o crachá da Quinze na caixa dos Somados.",
		"voto": "Vote no lugar da Quinze, na Assembleia. É preciso ser ímpar.",
		"torre": "O Onze está adiantando o relógio. Suba a Torre das Treze Horas!",
		"parelha": "Saia de Desparelha pelo sul, sendo par, e vá para Parelha.",
		"disfarce": "Parelha só aceita gente em par, e o Cinco não tem o seu. Na estrada tem palha, e um espantalho com um bom chapéu.",
		"portaoPar": "O Basílio está pronto. Apresente o primo do Cinco ao porteiro de Parelha.",
		"vezes": "Ache a Vezes. Alguém em Parelha deve saber onde ela trabalha. Alguém que fale muito.",
		"cartorio": "Descubra no Cartório de Pares para onde mandaram o Dividido.",
		"avulsos": "O Dividido está nas celas de trás do Depósito de Avulsos. Mude de valor para passar pelas alas.",
		"carcereiro": "O carcereiro fica na saída de serviço, que só abre para quem vale menos de 5. Divida-se.",
		"reencontro": "Leve o Dividido até a Vezes, no Motel Parênteses.",
		"palacio": "O segundo limite está pendurado no gabinete do Prefeito, no Palácio dos Espelhos.",
		"praca": "Tem uma sirene na praça.",
		"crivo": "Siga para o sul, até o Crivo, a terra dos primos. Procure pelo Treze.",
		"baixa": "O Treze deve ser alguém da Baixa, a vila ao pé do muro.",
		"muro": "A peça está com a Sete, no cassino, do outro lado do muro. O portão fica no fim da rua.",
		"registro": "Só primo passa pelo portão. Lá dentro, tire um registro no Arquivo, no lote 41.",
		"cassino": "Com o registro no bolso, vá ao cassino, no lote 7, e fale com a Sete.",
		"patio1": "O Pátio decide. Na primeira noite, acenda as três lanternas sem cair.",
		"patio2": "Segunda noite. O chão não avisa mais. A saída fica do outro lado.",
		"patio3": "Última noite. A Madrinha vai chamar todos os crivos juntos. Esteja em cima de um primo.",
		"torre97": "A Madrinha pediu “por favor”. A torre fica no lote 97, no fim da cidade.",
		"pracaCrivo": "A Régua veio buscar os nomes que o Crivo ficou devendo.",
		"amanhecer": "O Treze quer companhia para atravessar a rua até o lote 91.",
		"dueto": "A Sete está esperando no cassino, de portas abertas.",
		"menos": "O Menos mora abaixo de zero. Desça pelo que sobrou do Pátio.",
	} },
	"fila": { "nome": "O tracinho do Seu Sete", "passos": {
		"achar": "Seu Sete perdeu o tracinho do meio no pomar, perto das pedras. Não pergunte o que ele fazia lá.",
		"entregar": "Devolva o tracinho ao Seu Sete.",
	}, "premio": { "virgulas": 12, "vestigio": "7", "xp": 6 } },
	"cartazes": { "nome": "Parede limpa", "passos": {
		"arrancar": "O Três quer ver a vila sem cartazes da Régua. Arranque os três.",
	}, "premio": { "virgulas": 9, "vestigio": "3", "xp": 6 } },
	"quarenta": { "nome": "Estatística", "passos": {
		"achar": "Quarenta e Dois precisa de um vestígio ímpar para virar o que sempre quis.",
	}, "premio": { "virgulas": 14, "vestigio": "8", "xp": 10 } },
	"meia": { "nome": "A outra meia", "passos": {
		"par": "Trinta e Três quer um par de meias iguais. No acampamento do portão alguém deve vender.",
		"entregar": "Leve o par de meias para o Trinta e Três, com discrição. Pelo amor de Deus, com discrição.",
	}, "premio": { "virgulas": 25, "vestigio": "11", "xp": 12 } },
	"alma": { "nome": "Alma gêmea com garantia", "passos": {
		"devolver": "A Trinta e Quatro pagou 34 vírgulas por uma alma gêmea e recebeu um espelho. O vendedor fica do outro lado da fonte.",
		"voltar": "Leve o dinheiro de volta para a Trinta e Quatro.",
	}, "premio": { "virgulas": 17, "vestigio": "34", "xp": 14 } },
	"porta": { "nome": "Um prego só", "passos": {
		"olhar": "O quarto da Seis e do Nove tem uma plaquinha presa por um prego só. Os dois juram que o quarto é deles.",
	}, "premio": { "virgulas": 15, "xp": 14 } },
	"naoachado": { "nome": "Não encontrado", "passos": {
		"procurar": "O hóspede do quarto 404 sumiu. Ninguém nunca encontra. Fique de olho nos cantos de Parelha.",
		"achou1": "Você encontrou o Quatrocentos e Quatro, e ele fugiu para um lugar em que ninguém procura ninguém.",
		"achou2": "Ele fugiu de novo. Deve ter ido para onde a pessoa se vê tanto que ninguém repara nela.",
	}, "premio": { "virgulas": 40, "vestigio": "404", "xp": 24 } },
	"racha": { "nome": "Dez para três", "passos": {}, "premio": { "virgulas": 10, "xp": 10 } },
	"valsa": { "nome": "Uma valsa para a tia", "passos": {
		"aprender": "A tia do Cinco quer ouvir uma valsa. Ele diz que não sabe.",
	}, "premio": { "virgulas": 20, "vestigio": "5", "xp": 16 } },
	"cartas": { "nome": "Uma por semana", "passos": {
		"entregar": "O Duzentos e Noventa e Um escreve para a mãe toda semana. O endereço é a última casa da cidade, a mais alta.",
		"entregue": "A carta está na caixa da torre. Agora é esperar, coisa em que ele é ótimo.",
	}, "premio": { "virgulas": 29, "vestigio": "3", "xp": 40 } },
	"boaIdeia": { "nome": "Uma boa ideia", "passos": {
		"atestado": "O dono do Bar 51 precisa de um atestado de primo antes que o Testador chegue. Um sujeito de óculos escuros vende num lote vazio, perto do 61.",
	}, "premio": { "virgulas": 51, "vestigio": "17", "xp": 30 } },
	"tempo": { "nome": "O tempo do menino", "passos": {
		"baqueta": "O baterista do cassino arremessou uma baqueta no segurança e acertou o lote 15.",
	}, "premio": { "virgulas": 14, "vestigio": "7", "xp": 24 } },
	"quinteto": { "nome": "O quinto do Quinteto", "passos": {
		"onze": "O Quinteto Sexy precisa de um onze por uma noite. Tem uma mesa no cassino, e uma goteira.",
	}, "premio": { "virgulas": 55, "vestigio": "11", "xp": 36 } },
	"carta": { "nome": "Carta para Um", "passos": { "levar": "Uma carta para “Um”, sem rua e sem remetente. Onze já leram, e nenhum era. Mostre a quem for Um pelo caminho." }, "premio": { "xp": 30 } },
	"duzia": { "nome": "Meia dúzia", "passos": { "casa": "O Emprestado do portão de Desparelha comprou o primeiro vestígio para entrar numa casa com horta. Talvez lá ainda lembrem que número entrava pela porta.", "gole": "Na casa da horta ele era Sete, e toda manhã tomava um gole de um para continuar sendo. No portão, ele pede um golinho de qualquer coisa. Leve o gole certo.", "recado": "Ele lembrou. Pediu para avisar na casa da horta que o portão continua fechado para ele, agora pelo motivo certo." }, "premio": { "virgulas": 18, "xp": 16 } },
	"bolo": { "nome": "Cheiro de bolo", "passos": { "ser": "Em Desparelha, numa casa com cheiro de bolo, o olho mágico só abre para a filha da dona. A filha é Dezenove." }, "premio": { "vestigio": "19", "xp": 14 } },
}

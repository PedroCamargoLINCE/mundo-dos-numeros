class_name Bolsos
## O que cada pessoa leva no bolso, para a mão esquerda (nucleo/mao.gd). Uma pessoa por linha.
## t: "virgulas" (n) · "item" (id) · "vestigio" (id) · "nada" (a mão olha e não tira: tem bolso que conta mais ficando cheio). texto: o que o narrador conta quando ela tira. devolve: quando você põe de volta.
## cena / devolve_cena: uma cena no lugar do texto. Quem não está aqui leva uns trocados (veja `de`).
## O narrador nunca xinga e a mão nunca fala: ela faz. Tom em docs/TOM.md.
const TODOS := {
	"Vó Nove": { "t": "item", "id": "cachimbo", "cena": "maoCachimboDeNovo", "devolve_cena": "maoCachimbo" },
	"Um do Correio": { "t": "virgulas", "n": 4, "cena": "maoCanhoto", "devolve": "A mão devolve as quatro vírgulas à mochila. O papelzinho ela não devolve." },
	"Seu Sete": { "t": "virgulas", "n": 7, "texto": "Sete vírgulas, contadas e amarradas com barbante. O Seu Sete guarda dinheiro do jeito que guarda lugar na fila.", "devolve": "As sete vírgulas voltam para o bolso, com barbante e tudo. O Seu Sete coça a perna, satisfeito, sem saber com quê." },
	"Um da Padaria": { "t": "virgulas", "n": 9, "texto": "A gaveta do caixa. Nove vírgulas e um bilhete: “fiado só para Um”. A mão leva as vírgulas e deixa o bilhete, porque tem princípios.", "devolve": "As nove vírgulas voltam para a gaveta. O padeiro confere o caixa no fim do dia e vai achar que acertou a conta pela primeira vez." },
	"Dona Quatro": { "t": "virgulas", "n": 4, "texto": "No bolso do avental tem um caderninho. Título: “Quem disse”. Onze nomes. O seu aparece duas vezes. Embaixo dele, quatro vírgulas. A mão leva as vírgulas. O caderninho ela folheia e põe de volta.", "devolve": "As quatro vírgulas voltam para baixo do caderninho. O seu nome continua lá, duas vezes." },
	"Seis": { "t": "virgulas", "n": 6, "texto": "Seis vírgulas e um pedaço de reboco embrulhado num guardanapo. O reboco não é para ele.", "devolve": "As seis vírgulas voltam. A mão ajeita o guardanapo do reboco, que estava abrindo." },
	"Dona Cinco": { "t": "virgulas", "n": 5, "texto": "Na bolsa da Dona Cinco: cinco vírgulas e a foto de um menino segurando uma viola maior do que ele. A mão pega as vírgulas. Na foto ela não encosta.", "devolve": "As cinco vírgulas voltam para a bolsa. A foto está no mesmo lugar, virada para cima." },
	"Dois": { "t": "virgulas", "n": 2, "texto": "Duas vírgulas e meio pão, guardado para mais tarde. A mão leva as vírgulas. Do pão ela tira só um pedaço.", "devolve": "As duas vírgulas voltam. O pedaço do pão não tem mais como." },
	"Fiscal Oito": { "t": "virgulas", "n": 8, "texto": "No bolso de trás do Fiscal Oito: oito vírgulas presas num clipe e uma meia de reserva, passada a ferro. A mão leva as vírgulas. Na meia ninguém teve coragem.", "devolve": "As oito vírgulas voltam para o clipe. Devolver dinheiro a um fiscal é crime em pelo menos dois artigos." },
	"Fiscal Quarenta e Quatro": { "t": "nada", "texto": "No bolso do fiscal, um formulário de multa preenchido a caneta. Infrator: ele mesmo. Infração: “somar”. Data: hoje. A mão lê, dobra de novo e deixa onde estava." },
	# Estrada e portão de Desparelha
	"Caixeiro Vinte": { "t": "virgulas", "n": 9, "texto": "A bolsa do Caixeiro Vinte tem dois fundos. No de cima, nove vírgulas. O de baixo a mão não quis conhecer.", "devolve": "As nove vírgulas voltam para o fundo de cima. O de baixo continua sendo assunto dele." },
	"Porteiro Vinte e Três": { "t": "virgulas", "n": 5, "texto": "Cinco vírgulas e a lista de quem entrou hoje. A lista está em branco. Ele confere todo mundo e não anota ninguém." },
	"Dona Dez": { "t": "virgulas", "n": 6, "texto": "Num bolso da Dona Dez tem um pé de meia sem par, enrolado com cuidado. A mão deixa onde está e leva as seis vírgulas do outro bolso." },
	"Quarenta e Dois": { "t": "virgulas", "n": 3, "texto": "Um maço de papeizinhos com contas, todas terminadas em par, e três vírgulas. A mão leva as vírgulas. As contas já deram trabalho demais." },
	"Quarenta e Três": { "t": "virgulas", "n": 4, "texto": "Quatro vírgulas e um papel com o título “coisas para discutir”. A lista tem um item só, e está riscado." },
	# Desparelha
	"Sobrante": { "t": "virgulas", "n": 1, "texto": "No bolso do Sobrante tem uma vírgula. Uma. A mão pesa a vírgula, pensa, e leva.", "devolve": "A vírgula volta para o bolso do Sobrante. Ele tinha uma piada pronta para o dia em que desse falta. Não vai precisar." },
	"Dona Vinte e Cinco": { "t": "virgulas", "n": 10, "texto": "A gaveta do caixa da taverna: quinze vírgulas, uma faca de pão e o retrato pequeno de um rapaz de chapéu, com a viola nas costas. A mão leva dez e deixa cinco. Ela sabe de quem é a casa.", "devolve": "As dez vírgulas voltam para a gaveta. O retrato continua de cara para cima." },
	"Presidente Onze": { "t": "virgulas", "n": 11, "texto": "No paletó do Presidente há dois lenços iguais, um de cada lado, que nunca se encostaram. As vírgulas estão divididas do mesmo jeito: cinco, cinco e uma sozinha no meio. A mão leva as onze." },
	"Alfaiate Vinte e Um": { "t": "virgulas", "n": 7, "texto": "Fita métrica, giz de costura, sete vírgulas e um alfinete espetado no forro, por dentro, num lugar em que só ele se fura." },
	"Trinta e Três": { "t": "virgulas", "n": 6, "texto": "Num bolso, uma meia. No outro bolso, outra meia. Não são da mesma cor, e ele não deixa as duas se verem. No fundo, seis vírgulas." },
	"Dona Vinte e Nove": { "t": "virgulas", "n": 12, "texto": "Na gaveta da Dona Vinte e Nove tem doze vírgulas e um porrete menor, de reserva. A mão leva as vírgulas sem tirar o olho do porrete." },
	"Emprestado": { "t": "nada", "texto": "Os bolsos do Emprestado estão cheios de jornal amassado, sem nada dentro. No fundo de um deles tem um botão com um número bordado. Deve ser o dele. A mão põe o botão de volta, mais em cima, onde ele possa achar." },
	"Conselheiro Nove": { "t": "virgulas", "n": 8, "texto": "Um apito de fiscal, antigo e amassado, com marca de dente. E oito vírgulas. A mão leva as vírgulas. O apito tem história demais para caber no seu bolso." },
	"Conselheira Dezenove": { "t": "virgulas", "n": 9, "texto": "Na bolsa, uma passagem de ida e volta, já sem a metade da ida. Onde vai o nome da cidade não tem nada. Não foi apagado. Nove vírgulas. A mão leva as vírgulas e deixa a passagem." },
	"Conselheiro Sete": { "t": "virgulas", "n": 7, "texto": "Uma multa de carroça mal estacionada. Outra. Outra. E sete vírgulas, que não pagam nem a primeira." },
	"Conselheira Três": { "t": "virgulas", "n": 3, "texto": "Um lenço preto, dobrado, pronto para usar. Ela não sai de casa sem. Embaixo dele, três vírgulas." },
	"Dezesseis": { "t": "virgulas", "n": 8, "texto": "No bolso de dentro, um par de luvas costuradas uma na outra pelo dedo mindinho. No bolso de fora, oito vírgulas. A mão fica com o bolso de fora." },
	"Doze": { "t": "virgulas", "n": 6, "texto": "No bolso do peito, duas plaquinhas de soldado na mesma corrente. Um cinco e um sete. A mão leva as seis vírgulas do outro bolso, e sai devagar." },
	"Um da Esquerda": { "t": "virgulas", "n": 1, "texto": "Um espelhinho de bolso. Serve para ver quem está do lado sem virar o rosto. Está gasto num canto só. E uma vírgula." },
	# Parelha
	"Porteiro Vinte e Dois": { "t": "virgulas", "n": 10, "texto": "Duas canetas, dois apitos, dois lenços. Um chiclete só, que ele deve achar que ninguém sabe. Dez vírgulas, em duas pilhas." },
	"Dona Oitenta e Oito": { "t": "virgulas", "n": 16, "texto": "Na bolsa, entre dois leques, um cartão de fidelidade do Motel Parênteses. Faltam dois carimbos para a noite grátis. A mão leva as dezesseis vírgulas e deixa o cartão. Falta tão pouco." },
	"Catorze": { "t": "virgulas", "n": 5, "texto": "Um bilhete dobrado: o nome dela, do que ela gosta, o que responder se perguntarem do casamento. A letra é de quem estuda para prova. Cinco vírgulas." },
	"Vinte e Oito": { "t": "virgulas", "n": 7, "texto": "Cinco saquinhos de vírgulas: um com uma, um com duas, um com quatro, um com sete, um com catorze. Ele confere toda manhã. A mão leva o de sete.", "devolve": "O saquinho de sete volta para junto dos outros. A conta dele fecha de novo, e ele respira." },
	"Avulsa Trinta e Quatro": { "t": "nada", "texto": "A bolsa da Trinta e Quatro tem um recibo de trinta e quatro vírgulas e uma aliança que não é do tamanho do dedo dela. Mais nada. A mão fecha a bolsa." },
	"Cento e Setenta e Um": { "t": "virgulas", "n": 34, "texto": "Três espelhos de mão, iguais, e um envelope com trinta e quatro vírgulas. O envelope ainda tem o perfume de outra pessoa. A mão leva o envelope inteiro." },
	"Oitocentos": { "t": "virgulas", "n": 8, "texto": "Um bloco de recibos já assinados. Um deles tem o seu nome, com data de antes de você entrar na loja. A mão leva oito vírgulas e, por via das dúvidas, o recibo." },
	"Vinte e Quatro": { "t": "nada", "texto": "No bolso do Vinte e Quatro tem meio sanduíche embrulhado num guardanapo, guardado há dias. Ele não vai comer. A mão não encosta, e sai do bolso sem levar nada." },
	"Vezes": { "t": "virgulas", "n": 12, "texto": "Um leque, as chaves de quarenta e oito quartos e um bilhete antigo, dobrado pequeno: “pela louça, desculpa”. Nunca foi entregue. A mão leva doze vírgulas e põe o bilhete mais para cima." },
	"Dividido": { "t": "virgulas", "n": 3, "texto": "Meio pente, meio lápis, meio maço de vírgulas. A outra metade de tudo ele já deu. A mão leva três, com a impressão de que ele ia dar de qualquer jeito.", "devolve": "As três vírgulas voltam. Ele vai dar para outra pessoa até o fim do dia." },
	"Doutor Meia-Meia-Meia": { "t": "virgulas", "n": 18, "texto": "Um carimbo de bolso, para emergências. E dezoito vírgulas presas num clipe, junto com um formulário de “retirada de valores do próprio bolso”, já preenchido e assinado." },
	"Avulso Dez": { "t": "nada", "texto": "Uma escova de dentes e a metade de uma fotografia, rasgada ao meio com cuidado, pela linha entre duas pessoas. A mão deixa tudo." },
	"Avulsa Quarenta": { "t": "nada", "texto": "Um pente e um bilhete de cartório: “aguarde ser chamada”. O papel já está mole de tanto ser lido. A mão deixa tudo." },
	"Avulso Vinte e Seis": { "t": "nada", "texto": "Dois ingressos para uma peça que já saiu de cartaz. A mão olha, e põe de volta do jeito que estavam, um em cima do outro." },
	"Avulsa Dois": { "t": "nada", "texto": "No bolso da Avulsa Dois não tem nada, e está muito bem arrumado." },
	"Carcereiro Cento e Vinte": { "t": "virgulas", "n": 20, "texto": "Um molho de chaves com etiqueta: “dois”, “três”, “quatro”, “cinco”, “seis”, “oito”. E vinte vírgulas. A mão leva as vírgulas e pesa as chaves, mas deixa. Tem porta que é para abrir de frente." },
	"Prefeito Sessenta e Quatro": { "t": "virgulas", "n": 16, "texto": "Dois pentes, um em cada bolso. O segundo não tem um fio de cabelo dele. E dezesseis vírgulas." },
	"Inspetora Cem": { "t": "virgulas", "n": 25, "texto": "Uma prancheta de bolso. Na folha de cima, “perdas aceitáveis”, e uma coluna em branco, esperando. A mão leva vinte e cinco vírgulas. É um quarto. Ela vai dar falta na casa decimal." },
	"Quatrocentos e Quatro": { "t": "nada", "texto": "A mão entra no bolso do Quatrocentos e Quatro e não encontra." },
	# O Crivo
	"Treze": { "t": "nada", "texto": "No bolso do Treze: um par de agulhas de tricô, um novelo branco começado e treze vírgulas. A mão pega as treze. No caminho de volta elas caem, uma por uma, dentro do mesmo bolso. Ele pede desculpa." },
	"Riscado": { "t": "nada", "texto": "No casaco tem um documento. O nome foi riscado com régua, numa linha só, bem reta. A mão não tira nada de quem já levaram." },
	"Noventa e Um": { "t": "virgulas", "n": 20, "texto": "A lista dos primos, dobrada em quatro, mole de tanto abrir. Entre o 89 e o 97 alguém acrescentou um número a lápis, com letra de criança. Do outro lado do paletó, vinte vírgulas num prendedor de prata." },
	"Madrinha Noventa e Sete": { "t": "nada", "texto": "A mão esquerda chega perto do xale e para. A Madrinha não levantou os olhos do crochê. A mão volta sozinha, devagar, e fica dentro do seu bolso até vocês saírem." },
	"Sete Vidas": { "t": "virgulas", "n": 14, "texto": "Dois baralhos. Um tem cinquenta e duas cartas. O outro tem as que faltam no primeiro, quando convém. Catorze vírgulas." },
	"Dezessete do Baile": { "t": "virgulas", "n": 6, "texto": "Uma palheta, um pente e a letra de uma música para cinco vozes. A quinta está sublinhada. Seis vírgulas." },
	"Cinquenta e Um": { "t": "virgulas", "n": 17, "texto": "Um papel dobrado muitas vezes. Aberto, é uma conta de dividir, começada e largada no meio. As dobras têm dezoito anos. A mão leva dezessete vírgulas, sem escolher o número." },
	"Cinquenta e Sete": { "t": "virgulas", "n": 9, "texto": "Um recorte de jornal, amarelado e plastificado: um gênio dizendo o nome dele numa palestra. E nove vírgulas." },
	"Quinhentos e Sessenta e Um": { "t": "virgulas", "n": 22, "texto": "Sete carteiras. Em cada uma ele é outra pessoa, e em todas é primo. A mão leva a mais gorda: vinte e duas vírgulas." },
	"Setenta e Três": { "t": "virgulas", "n": 10, "texto": "Fichas de apresentador. A primeira diz “boa noite”. A segunda diz “sorrir”. A terceira diz “eu sou o melhor número que existe”, com os argumentos numerados. Dez vírgulas." },
	"Quarenta e Um": { "t": "virgulas", "n": 11, "texto": "Um toco de lápis e uma borracha gasta de um lado só. Neste arquivo se apaga mais do que se escreve. Onze vírgulas." },
	"Duzentos e Noventa e Um": { "t": "nada", "texto": "Selos. Uma cartela inteira, comprada adiantado. A mão não mexe em selo de quem ainda espera resposta." },
	"Dezenove da Porta": { "t": "virgulas", "n": 8, "texto": "Um caderninho de quem passou pelo portão. Na coluna “primo de quem”, todas as linhas dizem “de ninguém”, todas com a letra dele. Oito vírgulas." },
	"Noventa e Nove": { "t": "nada", "texto": "No bolso, um botão solto. Ele guarda para o dia em que achar a camisa. A mão deixa." },
	"Setenta e Sete": { "t": "nada", "texto": "Uma chave de casa, sem casa. A mão deixa onde está." },
	"Sessenta e Três": { "t": "nada", "texto": "Um carretel de linha e três agulhas. Na Baixa todo mundo remenda. A mão deixa tudo." },
	"Testador Vinte e Três": { "t": "virgulas", "n": 12, "texto": "Um carimbo que diz RISCADO e uma almofada de tinta quase seca. Esta semana trabalhou muito. Doze vírgulas." },
	"Crupiê Trinta e Um": { "t": "virgulas", "n": 13, "texto": "Fichas do cassino, das que a casa jura que não existem. A mão troca por vírgulas ali mesmo, dentro do bolso dele, num câmbio que ela inventou." },
	"Dona Oitenta e Três": { "t": "virgulas", "n": 8, "texto": "Um binóculo de teatro, bem gasto, para quem diz que fica na janela sem ver nada. E oito vírgulas." },
}

## Quando alguém está vendo. {quem} é quem viu.
const OLHO := [
	"{quem} está olhando. A mão esquerda sobe, coça a sua orelha e desce de novo.",
	"A mão começa a ir. {quem} vira o rosto para cá. A mão vira um aceno.",
	"Com {quem} olhando, não. A mão sabe esperar. É das poucas coisas que ela sabe.",
]
const NAO := [
	"A mão esquerda não vai. Tem coisa que nem ela.",
	"A mão fica onde está. De criança ela só tira o nariz, e devolve.",
]
const DEIXA := "A mão esquerda entra no bolso e sai vazia. Deixou uma vírgula lá dentro. É para a volta."
const DEVOLVE := [
	"A mão põe tudo de volta, mais devagar do que tirou.",
	"Devolvido. A mão esquerda fica um tempo fechada no ar, de mau humor.",
]
const TROCADOS := [
	"%s e um botão. A mão fica com as vírgulas e, depois de pensar, com o botão também.",
	"%s, soltas no bolso. Quem anda com dinheiro solto está pedindo. É o que ela diria, se falasse.",
	"A mão volta com %s e um palito de dente. O palito ela joga fora.",
	"%s. Estavam no fundo, embaixo de um lenço. A mão deixou o lenço dobrado do jeito que achou.",
	"%s e um bilhete de loteria vencido. O bilhete fica. Azar ela não carrega.",
]
## Depois que a Una fala, ela comenta o próprio serviço de vez em quando.
const UNA := [
	"Não faz essa cara. Eu sinto a cara que você faz. Ela puxa aqui.",
	"Eu tiro de quem tem. Quase sempre.",
	"Quer devolver, devolve. A mão é minha, mas o braço é seu.",
	"Na vila eu levava o cachimbo da Vó todo dia. Ela deixava no mesmo bolso. *Todo dia.*",
	"Você conta as vírgulas depois, escondido. Eu vejo. Eu estou do lado de dentro da conta.",
]

## O bolso de alguém do mapa. Quem não foi escrito leva trocados, conforme os algarismos que tem.
static func de(c: Dictionary) -> Dictionary:
	if TODOS.has(c.nome): return TODOS[c.nome]
	var x := N.de(c.get("valor", "1")); var n := 0
	for ch in str(absi(x.x)): n += int(ch)
	n = clampi(n + (4 if c.tipo == "loja" else 0), 2, 14)
	var s := "%d vírgulas" % n
	var t: String = TROCADOS[hash(c.nome) % TROCADOS.size()] % s
	return { "t": "virgulas", "n": n, "texto": t.substr(0, 1).to_upper() + t.substr(1) if not t.begins_with("A mão") else t }

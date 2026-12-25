class_name Bichos
## Quem se enfrenta. Nas cenas e mapas, "tipo@valor" troca só o valor.
## padrao = a sequência de intenções; LOGICA = comportamento especial de chefes.

static var TODOS := {
	"resto": { "nome": "Resto", "valor": "1", "visual": "resto", "resto": true, "xp": 2, "virgulas": 2, "padrao": ["atacar", "atacar", { "t": "operar", "sinal": "+", "com": "1" }],
		"sobre": "O que sobra quando uma conta dá errado. Não tem facção, não tem nome e não tem educação. Só fome." },
	"restao": { "nome": "Restão", "valor": "7", "visual": "resto", "resto": true, "xp": 6, "virgulas": 6, "padrao": ["atacar", { "t": "operar", "sinal": "+", "com": "1" }],
		"sobre": "Vários Restos que se juntaram. Ninguém ali dentro concorda com nada, exceto que você parece gostoso." },
	"maoLeve": { "nome": "Mão Leve", "valor": "5", "veste": "boina luva", "cor": "cor3", "forca": 1.2, "xp": 9, "virgulas": 6, "regras": { "sem_crise": true }, "apresenta": "Boa tarde. Que bolso *bonito*.",
		"sobre": "Não bate em ninguém por mal. Bate porque a pessoa se vira, e o bolso vira junto. Gasta tudo em roupa." },
	"parenteses": { "nome": "Dona Parênteses", "valor": "24", "veste": "parenteses coque", "cor": "cor2", "forca": 0.8, "xp": 18, "virgulas": 12, "regras": { "sem_crise": true }, "apresenta": "Primeiro quem está *dentro*, meu bem. É a regra da casa.",
		"sobre": "Trabalhou trinta anos no motel e nunca precisou levantar a voz. Quem ela abraça vai primeiro. Os outros esperam no corredor." },
	"porcento": { "nome": "Dez Por Cento", "valor": "40", "veste": "monoculo gravata", "cor": "cor1", "forca": 1.15, "xp": 24, "virgulas": 40, "regras": { "sem_crise": true, "comissao": true }, "apresenta": "Eu não brigo. Eu *represento*. Dez por cento do que vocês fizerem com os outros.",
		"sobre": "Empresário de todo mundo. Cada conta que você faz com um colega dele engorda ele um pouco. Com ele mesmo não: seria antiético." },
	"fiscalSeis": { "nome": "Fiscal Seis", "valor": "6", "veste": "quepe", "cor": "regua", "xp": 7, "padrao": ["atacar", { "t": "fechar", "sinal": "−" }],
		"sobre": "Agente da Régua. Mede tudo. Não pergunte onde ele guarda a trena." },
	"oito": { "nome": "Fiscal Oito", "valor": "8", "veste": "quepe", "cor": "regua", "forca": 1.15, "xp": 16, "virgulas": 8, "regras": { "nao_zera": true },
		"padrao": [
			{ "t": "atacar", "fala": "Cada número no seu lugar! Por favor!" },
			{ "t": "operar", "sinal": "+", "com": "1", "fala": "Isto não é uma operação. É um… reforço regulamentar." },
			"atacar",
			{ "t": "fechar", "sinal": "−", "fala": "Artigo primeiro: ninguém tira porcaria nenhuma de ninguém." },
		],
		"ao_guardar": "Isso é meu. Caiu de mim. Por que é que ficou tão… à vontade com você?",
		"sobre": "Correto, orgulhoso, passa a própria meia. Dorme de lado e sonha que é outra coisa." },
	# Desparelha
	"fiscalTres": { "nome": "Fiscal Três", "valor": "3", "veste": "quepe", "cor": "regua", "forca": 1.4, "xp": 6, "padrao": ["atacar", { "t": "operar", "sinal": "+", "com": "1" }],
		"sobre": "Estagiário da Régua. Quando ninguém olha, soma um. Depois se arrepende e escreve para a mãe." },
	"fiscalNove": { "nome": "Fiscal Nove", "pressa": "Vocês estão fora do horário. O horário sou *eu*.", "valor": "9", "veste": "quepe", "cor": "regua", "forca": 1.4, "xp": 11, "regras": { "sem_crise": true }, "padrao": [{ "t": "fechar", "sinal": "−" }, "atacar", { "t": "fechar", "sinal": "+" }, "atacar"],
		"sobre": "Fecha um sinal por vez e foi treinado para não ter crises. É dele a caligrafia dos cartazes, e ele aceita elogios." },
	"dado": { "nome": "Dado Viciado", "pressa": "Eu já rolei. Faz tempo.", "valor": "4", "veste": "dado", "cor": "cor1", "forca": 1.7, "xp": 9, "virgulas": 6, "regras": { "sem_crise": true },
		"sobre": "Muda de valor quando bem entende. Dizem que era um Seis casado que foi comprar cigarro." },
	"relogio": { "nome": "Hora Solta", "pressa": "Estou adiantada. É o meu único vício.", "valor": "9", "veste": "engrenagem", "cor": "cor2", "forca": 1.5, "xp": 12, "virgulas": 8, "regras": { "sem_crise": true },
		"sobre": "Uma hora que fugiu do mostrador. Quando chega às treze, senta a mão em todo mundo." },
	"onze": { "nome": "Presidente Onze", "valor": "11", "veste": "faixa", "cor": "cor2", "forca": 0.95, "xp": 30, "virgulas": 11, "regras": { "nao_zera": true, "sem_igual": true, "sem_vestigio": true },
		"padrao": [
			{ "t": "atacar", "fala": "Distância correta!" },
			{ "t": "operar", "sinal": "+", "com": "2", "fala": "Eu cresço sem deixar de ser ímpar. É uma questão de compostura." },
			{ "t": "atacar", "todos": true, "vezes": 0.7, "moldura": "corredor", "fala": "ORDEM NO RECINTO!" },
			{ "t": "fechar", "sinal": "−", "fala": "Nesta casa ninguém perde nada." },
		],
		"sobre": "Dois traços retos, lado a lado, que nunca encostaram. Defende a família. Não disse de quem." },
	"umDez": { "nome": "O Um que vale dez", "valor": "10", "veste": "faixa", "cor": "cor2", "xp": 0, "virgulas": 0, "regras": { "nao_zera": true, "gemeo": true, "sem_crise": true, "sem_vestigio": true },
		"padrao": [{ "t": "atacar", "vezes": 0.8, "fala": "Eu sou o que fica na FRENTE!" }, { "t": "esperar", "aviso": "não quer olhar para o lado" }],
		"sobre": "O traço da esquerda. Por estar na frente, sempre se achou a última bolacha do pacote. Um pacote de dez." },
	"umUm": { "nome": "O Um que vale um", "valor": "1", "veste": "flor", "cor": "cor2", "xp": 0, "virgulas": 0, "regras": { "nao_zera": true, "gemeo": true, "sem_crise": true, "sem_vestigio": true },
		"padrao": [{ "t": "operar", "sinal": "+", "com": "1", "fala": "Eu também sei crescer." }, { "t": "atacar", "vezes": 0.8 }],
		"sobre": "O traço da direita. Vale um. Carrega o outro nas costas há trinta anos e está de saco cheio." },
	# Parelha
	"grude": { "nome": "Casal Grudento", "valor": "14", "veste": "flor", "cor": "cor1", "forca": 1.35, "xp": 12, "virgulas": 7, "regras": { "elo": "grude", "sem_crise": true },
		"padrao": ["atacar", { "t": "esperar", "aviso": "“não, desliga você”" }],
		"sobre": "Não se soltam para nada. O que você faz a um acontece ao outro, e os dois acham isso lindo." },
	"duplaA": { "nome": "Fiscal Doze", "pressa": "Flagrante. Em *duas* vias.", "valor": "12", "veste": "quepe", "cor": "regua", "forca": 1.7, "xp": 14, "regras": { "elo": "dupla" }, "padrao": ["atacar", { "t": "fechar", "sinal": "−" }],
		"sobre": "Metade de uma dupla. Assina o relatório em dois lugares." },
	"duplaB": { "nome": "Fiscal Dezoito", "valor": "18", "veste": "quepe", "cor": "regua", "forca": 1.6, "xp": 14, "regras": { "elo": "dupla" }, "padrao": [{ "t": "fechar", "sinal": "÷" }, "atacar"],
		"sobre": "A outra metade. Nunca teve uma ideia que o Doze não tivesse tido junto." },
	"juros": { "nome": "Juros Compostos", "pressa": "A sua conta começou a correr *antes* de você chegar.", "valor": "6", "veste": "gravata", "cor": "cor2", "forca": 1.5, "xp": 16, "virgulas": 14, "ao_receber": "Recebemos a sua parcela. Doeu mais em você.", "regras": { "sem_crise": true, "amortiza": true }, "padrao": [{ "t": "operar", "sinal": "×", "com": "2", "fala": "Só um minutinho da sua atenção." }, "atacar"],
		"sobre": "Dobra a cada visita. Muito simpático. Sabe onde você mora." },
	"intimacao": { "nome": "Intimação", "valor": "10", "veste": "papelada", "cor": "#fffdf2", "forca": 1.7, "xp": 13, "virgulas": 8, "regras": { "sem_crise": true }, "padrao": [{ "t": "fechar", "sinal": "×" }, "atacar", { "t": "fechar", "sinal": "÷" }, "atacar"],
		"sobre": "Papel timbrado, em três vias. Uma via morde." },
	"cupido": { "nome": "Cupido de Repartição", "valor": "36", "veste": "asas", "cor": "cor1", "forca": 1.35, "xp": 20, "virgulas": 12, "regras": { "sem_crise": true },
		"sobre": "Funcionário público. Tem cota de casamentos para bater até o fim do mês." },
	"reflexo": { "nome": "Reflexo", "pressa": "Você se mexeu. *Eu também.*", "valor": "8", "veste": "moldura", "cor": "cor3", "forca": 2.0, "xp": 18, "virgulas": 0, "regras": { "sem_crise": true, "nao_zera": true, "sem_vestigio": true, "vidro": true }, "padrao": [{ "t": "copiar" }, "atacar"],
		"sobre": "Conta nenhuma passa pelo vidro. Ele copia o último número que vocês jogaram, e só sossega quando se vê em alguém." },
	"carcereiro": { "nome": "Carcereiro Cento e Vinte", "valor": "120", "veste": "quepe chaveiro", "cor": "regua", "forca": 0.95, "xp": 48, "virgulas": 24, "regras": { "sem_crise": true, "atras": "cadeado", "motivo": "Ele está atrás das grades. Abram os cadeados." },
		"padrao": [
			{ "t": "atacar", "fala": "Eu me dou com todo mundo. Não me obrigue a provar." },
			{ "t": "fechar", "sinal": "÷", "fala": "Hoje não tem visita." },
			{ "t": "atacar", "todos": true, "vezes": 0.75, "moldura": "cela", "jeito": "chaveiros", "fala": "RECOLHER! Cada um para a sua cela! Sozinho!" },
			{ "t": "operar", "sinal": "+", "com": "12" },
		],
		"sobre": "Divide por quase tudo e por isso se acha compreensivo. Carrega trezentas chaves e a mágoa de não ter porta em casa." },
	"cadeado": { "nome": "Cadeado", "valor": "24", "veste": "cadeado", "cor": "cor2", "forca": 0.8, "xp": 6, "virgulas": 2, "regras": { "sem_crise": true, "sem_vestigio": true, "sem_resto": true }, "padrao": ["atacar", { "t": "esperar", "aviso": "trancado" }],
		"sobre": "Só abre zerado, ou para quem for igual a ele." },
	"prefeito": { "nome": "Prefeito Sessenta e Quatro", "valor": "64", "veste": "cartola faixa", "cor": "cor1", "forca": 0.95, "xp": 60, "virgulas": 32, "regras": { "nao_zera": true, "sem_igual": true, "sem_crise": true, "sem_vestigio": true, "espelho": "palacio" },
		"padrao": [
			{ "t": "atacar", "fala": "Nós não gostamos de visita." },
			{ "t": "fechar", "sinal": "÷", "fala": "Nós não nos dividimos." },
			{ "t": "atacar", "todos": true, "vezes": 0.7, "fala": "Nós. NÓS. Está me ouvindo? NÓS!" },
			{ "t": "fechar", "sinal": "−" },
		],
		"sobre": "Governa Parelha com o irmão gêmeo. O irmão concorda com tudo." },
	"prefeitoVidro": { "nome": "O outro Prefeito", "valor": "64", "veste": "cartola faixa moldura", "cor": "cor3", "forca": 0.7, "xp": 0, "virgulas": 0, "regras": { "nao_zera": true, "sem_igual": true, "sem_crise": true, "sem_vestigio": true, "espelho": "palacio" },
		"padrao": [{ "t": "esperar", "aviso": "concorda com tudo" }, "atacar"],
		"sobre": "Sempre do lado de lá, com a mão erguida ao contrário." },
	# O Crivo
	"capanga": { "pressa": "A Família manda lembranças.", "nome": "Capanga da Família", "valor": "17", "veste": "feltro lapela", "cor": "cor1", "forca": 2.0, "xp": 20, "virgulas": 12, "regras": { "pureza": true }, "padrao": ["atacar", "atacar", { "t": "operar", "sinal": "+", "com": "2", "fala": "Fica quieto que eu cresço." }],
		"sobre": "Chama todo mundo de primo. Não responde de quem. Se deixar de ser um, passa uma rodada inteira procurando o chapéu." },
	"gemeo": { "nome": "Primo Gêmeo", "pressa": "No três, a gente vai. *Três.*", "valor": "29", "veste": "feltro gravata", "cor": "cor2", "forca": 1.75, "xp": 20, "virgulas": 12, "regras": { "elo": "gemeos", "pureza": true }, "padrao": ["atacar", { "t": "fechar", "sinal": "−" }, "atacar"],
		"sobre": "Dois de diferença entre um e outro, sempre. Ninguém sabe se pares assim acabam um dia. Eles também não, e não gostam que perguntem." },
	"testador": { "nome": "Testador", "valor": "23", "veste": "jaleco oculos", "cor": "cor3", "forca": 2.1, "xp": 24, "virgulas": 10, "regras": { "pureza": true }, "padrao": [{ "t": "esperar", "crivo": 3, "aviso": "está ajustando a peneira" }, { "t": "atacar", "crivo": 2 }, { "t": "atacar", "crivo": 5 }],
		"sobre": "Chama um primo em voz alta, e no fim da rodada cai todo múltiplo dele. De qualquer lado. Ele não tem lado, tem prancheta." },
	"riscado": { "nome": "Riscado", "valor": "21", "veste": "cicatriz", "cor": "#bfb0cc", "forca": 1.45, "xp": 18, "virgulas": 6, "regras": { "confessa": true, "sem_crise": true },
		"falas": ["Três. O meu pai é um Três. Como é que eu fui esquecer a cara dele?", "Era isso. Era só isso que eu queria que alguém dissesse.", "Então eu vim de algum lugar.", "Você achou. Dezesseis anos, e você achou numa conta."],
		"sobre": "Passaram um traço por cima e ele acreditou. Dividir por quem ele tem dentro não machuca: lembra." },
	"crupie": { "nome": "Crupiê Trinta e Um", "valor": "31", "veste": "viseira gravata", "cor": "cor3", "forca": 1.3, "xp": 24, "virgulas": 31, "regras": { "pureza": true },
		"sobre": "Troca as próprias cartas e chama de sorte. A casa sempre ganha. Ele é a casa." },
	"seguranca": { "nome": "Segurança Sessenta e Um", "valor": "61", "veste": "oculosEscuros lapela", "cor": "cor1", "forca": 1.6, "xp": 28, "virgulas": 15, "regras": { "pureza": true }, "padrao": ["atacar", { "t": "esperar", "aviso": "está estalando os dedos, um por um" }, { "t": "atacar", "vezes": 1.35, "fala": "Vou contar até um." }],
		"sobre": "Pergunta o seu nome, não encontra na lista e fica triste por você. Depois bate." },
	"falsoPrimo": { "nome": "Primo Quarenta e Nove", "valor": "49", "veste": "feltro nariz", "cor": "cor2", "forca": 1.35, "xp": 22, "virgulas": 20, "regras": { "jura": true, "confessa": true, "sem_crise": true }, "padrao": ["atacar", { "t": "fechar", "sinal": "÷", "fala": "Dividir para quê? Eu sou primo. Todo mundo sabe." }, "atacar"],
		"falas": ["Tá bom! Tá bom! Fala baixo, caralho!", "Vinte e dois anos de disfarce. O nariz nem era meu.", "Não conta para a minha mulher. Ela acha que casou com a nobreza."],
		"sobre": "Jura que é primo. Ninguém nunca pediu para ele jurar, e isso já devia ter levantado suspeita." },
	"noventaUm": { "nome": "Noventa e Um", "valor": "91", "veste": "terno cravo", "cor": "#fffaf0", "forca": 0.95, "xp": 70, "virgulas": 35, "regras": { "jura": true, "nao_zera": true, "sem_igual": true, "sem_crise": true, "sem_vestigio": true, "sem_azar": true, "recusa": { "treze": "Treze: Nele, não. Desculpa." } },
		"padrao": [
			{ "t": "atacar", "fala": "Dois. Três. Cinco. Sete." },
			{ "t": "atacar", "jeito": "soco", "crivo": 3, "fala": "Primo não corre. Primo não sua. Primo não se divide." },
			{ "t": "operar", "sinal": "+", "com": "6", "fala": "Onze. Treze." },
			{ "t": "atacar", "todos": true, "vezes": 0.75, "crivo": 5, "fala": "DEZESSETE! DEZENOVE! VINTE E TRÊS!" },
		],
		"sobre": "O braço direito da Madrinha. Terno branco, sem uma mancha. Recita a lista para dormir e nunca reparou que não está nela." },
	"madrinha": { "nome": "Madrinha Noventa e Sete", "valor": "97", "veste": "coque xale agulhas", "cor": "cor1", "forca": 0.9, "xp": 110, "virgulas": 97, "regras": { "nao_zera": true, "sem_igual": true, "sem_crise": true, "sem_vestigio": true, "sem_azar": true },
		"sobre": "Faz crochê e nunca levantou a voz. Não adianta dividir, não adianta tirar: ela puxa o fio e volta a ser quem era. Só uma lei pega a Madrinha, e é a dela." },
	# Abaixo de Zero
	"cobrador": { "nome": "Cobrador", "valor": "-12", "veste": "coco gravata", "cor": "cor1", "forca": 1.5, "xp": 26, "virgulas": 14, "regras": { "divida": true }, "padrao": ["atacar", "atacar", { "t": "operar", "sinal": "−", "com": "3", "fala": "Multa por atraso." }],
		"sobre": "Bate na porta às seis da manhã. Diz que não é pessoal, e é verdade: ele não guardou o seu nome." },
	"boleto": { "nome": "Boleto", "valor": "-30", "veste": "papelada", "cor": "#fffdf2", "forca": 1.15, "xp": 28, "virgulas": 10, "regras": { "divida": true },
		"sobre": "Vence em três rodadas. Vencido, bate em todo mundo e tira a segunda via de si mesmo." },
	"bolaNeve": { "nome": "Bola de Neve", "valor": "-6", "veste": "gorro", "cor": "#e9f1ff", "forca": 1.3, "xp": 24, "virgulas": 8, "regras": { "divida": true },
		"sobre": "Começou como um favorzinho. Dobra toda rodada. Quem deixa para depois descobre de onde vem o nome." },
	"frenteFria": { "nome": "Frente Fria", "valor": "-20", "veste": "gorro cachecol", "cor": "cor3", "forca": 1.4, "xp": 28, "virgulas": 12, "regras": { "divida": true }, "padrao": [{ "t": "fechar", "sinal": "+", "fala": "Hoje não entra nada." }, "atacar", "atacar"],
		"sobre": "Chega sem avisar e fecha o mais. Para quem está devendo, é a pior porta para fechar." },
	"avaliador": { "nome": "Avaliador", "valor": "-25", "veste": "monoculo gravata", "cor": "cor2", "forca": 1.35, "xp": 30, "virgulas": 25, "regras": { "divida": true },
		"sobre": "Olha o seu bolso, acha tudo uma porcaria e fica com a melhor peça de garantia. Devolve se perder. Só se perder." },
	"fiador": { "nome": "Fiador", "valor": "-40", "veste": "barba oculos", "cor": "cor3", "forca": 0.9, "xp": 30, "virgulas": 4, "regras": { "divida": true }, "padrao": [{ "t": "esperar", "aviso": "assinou sem ler" }, "atacar"],
		"sobre": "Assinou para ajudar um amigo. O amigo mudou de cidade, de nome e de sinal." },
	"devedor": { "nome": "Devedor", "valor": "-18", "veste": "chapeu", "cor": "cor2", "forca": 1.5, "xp": 20, "virgulas": 2, "regras": { "divida": true, "atras": "fiador", "motivo": "Ele tem fiador. A cobrança vai para o fiador." },
		"sobre": "Deve, não nega, e tem um fiador. Enquanto o fiador estiver de pé, ele assobia." },
	"avesso": { "nome": "Avesso", "valor": "-5", "veste": "capuz", "cor": "#8f86b8", "forca": 1.45, "xp": 26, "virgulas": 9, "regras": { "sem_crise": true, "sem_vestigio": true },
		"sobre": "Escolhe alguém e vira o contrário dele. Somar com o próprio avesso não deixa ninguém. É rápido, e depois não tem conserto." },
	"conta": { "nome": "A Conta", "valor": "-48", "veste": "papelada coco", "cor": "#fffdf2", "forca": 1.7, "xp": 100, "virgulas": 0, "regras": { "nao_zera": true, "com_baixa": true, "sem_igual": true, "sem_crise": true, "sem_azar": true, "sem_vestigio": true },
		"padrao": [
			{ "t": "atacar", "fala": "Eu sou só o que você fez. Somado. Com a sua letra." },
			{ "t": "sugar", "quanto": 2, "fala": "Taxa de emissão." },
			{ "t": "atacar", "todos": true, "vezes": 0.7, "fala": "Cada conta sua deixou um papel em algum lugar. Eu sou a pilha." },
			{ "t": "atacar", "fala": "Pode dividir. Todo mundo divide. *Parcelado eu rendo mais.*" },
		],
		"sobre": "Tudo que você fez até hoje, somado, com a sua letra. Dividir não paga: parcela. Zerar foi como ela ficou desse tamanho. Ela só vai embora perdoada." },
	"parcela": { "nome": "Parcela", "valor": "-12", "veste": "papelada", "cor": "#fffdf2", "forca": 1.3, "xp": 6, "virgulas": 0, "resto": true, "regras": { "nao_zera": true, "com_baixa": true, "sem_crise": true, "sem_vestigio": true }, "padrao": ["atacar", { "t": "esperar", "aviso": "vence no dia dez" }],
		"sobre": "Um pedaço da Conta. Parece menor. Corre juros igual." },
	"menosCem": { "nome": "Menos Cem", "valor": "-100", "veste": "pele perolas", "cor": "cor1", "forca": 0.8, "xp": 150, "virgulas": 0, "regras": { "nao_zera": true, "sem_igual": true, "sem_crise": true, "sem_vestigio": true, "sem_azar": true, "sem_juros": true, "sem_baixa": true, "imune": ["+", "−", "×", "÷", "^", "√"], "motivo": "Nela ninguém encosta. Quem segura a Casa é quem deve." },
		"sobre": "Chama todo mundo de meu amor e nunca deixou ninguém acabar de pagar. Ela não é o problema de ninguém: ela é a soma. Perdoe o que devem a ela e veja o que sobra." },
	"caderneta": { "nome": "Dívida do Sorveteiro", "valor": "-24", "veste": "papelada toucaSorvete", "cor": "#fffdf2", "forca": 0.7, "xp": 10, "virgulas": 0, "regras": { "nao_zera": true, "com_baixa": true, "sem_crise": true, "sem_vestigio": true, "sem_igual": true }, "padrao": [{ "t": "esperar", "aviso": "não queria estar aqui" }, { "t": "atacar", "vezes": 0.8 }],
		"sobre": "Uma página da caderneta dela. Não se quita: sempre sobra uma taxa. Mas dívida pequena tem quem perdoe." },
}

## Quem persegue a cama na fuga de Parelha, na ordem (nucleo/corrida.gd).
const FUGA := [
	{ "nome": "Fiscais Doze e Dezoito", "valor": "30", "quem": ["Fiscal Doze", "Fiscal Dezoito"] },
	{ "nome": "Inspetora Cem", "valor": "100", "quem": ["Inspetora Cem"] },
	{ "nome": "Fiscal Oito", "valor": "8", "quem": ["Fiscal Oito"], "tempo": 14.0 },
]

static var LOGICA := {
	"maoLeve": { "pensar": _maoLeve },
	"parenteses": { "pensar": _parenteses },
	"boleto": { "pensar": _boleto },
	"bolaNeve": { "pensar": _bolaNeve },
	"avaliador": { "pensar": _avaliador },
	"avesso": { "pensar": _avesso },
	"conta": { "ao_mudar": _parcelar },
	"parcela": { "ao_mudar": _parcelar },
	"menosCem": { "pensar": _menosCem, "ao_ver_sair": _caderneta },
	"caderneta": { "ao_mudar": _taxa },
	"crupie": { "pensar": _crupie },
	"noventaUm": { "ao_mudar": _noventaUm, "ao_riscar": func(b, i, _k, ev): _noventaUm(b, i, i.valor, ev) },
	"madrinha": { "pensar": _madrinha, "ao_mudar": _novelo, "ao_riscar": _desmancha },
	"cupido": { "pensar": _cupido },
	"juros": { "pensar": func(_b, i): return "atacar" if N.real(i.valor) >= 48 or i.memoria.has("recebeu") else null },
	"prefeito": { "ao_mudar": _prefeito },
	"prefeitoVidro": { "ao_mudar": _prefeito },
	"oito": { "ao_mudar": _oito },
	"dado": { "pensar": _dado },
	"relogio": { "pensar": _relogio },
	"onze": { "ao_mudar": _onze },
	"umDez": { "ao_igualar": _uns },
	"umUm": { "ao_igualar": _uns },
}

## Bate uma vez, na segunda mete a mão no bolso, na terceira vai embora. O que ele leva se acerta em nucleo/mao_leve.gd.
static func _maoLeve(b: Batalha, i: Dictionary):
	if i.memoria.has("tem"): return { "t": "fugir" }
	if i.passo == 0 or b.bolso <= 0: return "atacar"
	return { "t": "fazer", "f": MaoLeve.roubar, "aviso": "está de olho no seu bolso" }

## Abraça um dos outros por rodada, e só dá para mexer em quem está no abraço. Sozinha, não abraça ninguém.
static func _parenteses(b: Batalha, i: Dictionary):
	var outros := b.vivos().filter(func(o): return o.uid != i.uid and o.get("tipo", "") != "parenteses")
	i.memoria.dentro = outros[i.passo % outros.size()].uid if outros.size() else 0
	return "atacar"

## ---------- Abaixo de Zero ----------
## Vence em três rodadas: duas de aviso, e na terceira cobra de todo mundo e tira a segunda via (dobra).
static func _boleto(_b: Batalha, i: Dictionary):
	var falta: int = 2 - i.passo % 3
	if falta > 0: return { "t": "esperar", "aviso": "vence em %d rodadas" % falta if falta > 1 else "vence na próxima" }
	return { "t": "atacar", "todos": true, "vezes": 1.5, "fala": "VENCIDO.", "depois": ["×", "2"] }
## Dobra toda rodada, até virar avalanche.
static func _bolaNeve(_b: Batalha, i: Dictionary):
	if absf(N.real(i.valor)) >= 90: return { "t": "atacar", "todos": true, "vezes": 0.8, "aviso": "virou avalanche" }
	return { "t": "atacar", "depois": ["×", "2"] }
## Leva a peça de que você mais tem. Só devolve vencido (ela entra nos vestígios da vitória).
static func _avaliador(b: Batalha, i: Dictionary):
	if i.passo % 3 != 0 or b.vestigios.values().all(func(q): return q <= 0): return "atacar"
	return { "t": "fazer", "f": _penhorar, "aviso": "está de olho no seu bolso" }
static func _penhorar(b: Batalha, i: Dictionary, ev: Array) -> void:
	var k := ""
	for v in b.vestigios: if b.vestigios[v] > 0 and (k == "" or b.vestigios[v] > b.vestigios[k]): k = v
	if k == "": ev.append({ "t": "esperou", "uid": i.uid }); return
	b.vestigios[k] -= 1; b.conta.vestigios.append(N.de(k))
	ev.append({ "t": "aviso", "uid": i.uid, "texto": "Penhorou um vestígio de %s" % N.texto(k) }); ev.append({ "t": "disse", "uid": i.uid, "texto": "Isto fica de garantia. Não vale nada, mas fica." })
## Vira o contrário do maior do grupo. Mexeu nele? Daqui a pouco ele vira de novo.
static func _avesso(b: Batalha, i: Dictionary):
	var hs := b.de_pe()
	if i.passo % 2 == 0 or hs.is_empty(): return "atacar"
	var h: Dictionary = hs[0]
	for o in hs: if absf(N.real(o.valor)) > absf(N.real(h.valor)): h = o
	var o: Vector3i = N.operar(0, "−", h.valor, true).valor
	return "atacar" if o == i.valor else { "t": "virar", "para": N.chave(o), "aviso": "vai virar o avesso de %s" % h.nome }
## A Conta não zera nem vira crédito, e dividir só parcela: cada pedaço é uma Parcela nova, e o que não couber na sala fica com ela.
static func _parcelar(b: Batalha, i: Dictionary, antes: Vector3i, ev: Array) -> void:
	if N.zero(i.valor):
		i.valor = antes; ev.append({ "t": "virou", "uid": i.uid, "antes": N.de(0), "depois": antes })
		if not b.inimigos[0].memoria.has("zerar"): b.inimigos[0].memoria.zerar = true; ev.append({ "t": "disse", "uid": i.uid, "texto": "Zerar? Foi zerando que eu fiquei deste tamanho." })
		return
	if N.real(i.valor) > 0:
		var era: Vector3i = i.valor; i.valor = N.operar(0, "−", era, true).valor; ev.append({ "t": "virou", "uid": i.uid, "antes": era, "depois": i.valor })
		if not b.inimigos[0].memoria.has("credito"): b.inimigos[0].memoria.credito = true; ev.append({ "t": "disse", "uid": i.uid, "texto": "Crédito? Aqui não se trabalha com crédito." })
	var op = null
	for k in range(ev.size() - 1, -1, -1): if ev[k].t == "operou": op = ev[k]; break
	if op == null or op.alvo != i.uid or op.sinal != "÷" or not N.inteiro(op.operando) or absi(op.operando.x) < 2 or not N.inteiro(i.valor): return
	var partes: int = absi(op.operando.x) - 1; var cabem: int = mini(partes, Batalha.MAX_INIMIGOS - b.vivos().size())
	if not b.inimigos[0].memoria.has("parcelou"): b.inimigos[0].memoria.parcelou = true; ev.append({ "t": "disse", "uid": i.uid, "texto": "Parcelou? Parcelado também corre juro." })
	for k in cabem:
		var d: Dictionary = TODOS.parcela.duplicate(true); d.tipo = "parcela"; d.valor = i.valor; d.merge(LOGICA.parcela)
		var n := b.entrar(d); b.planejar(n); n.novato = true
		ev.append({ "t": "chamou", "uid": i.uid, "novo": n.uid })
	if partes > cabem:
		var era: Vector3i = i.valor; i.valor = N.fazer(i.valor.x * (partes - cabem + 1)); ev.append({ "t": "cresceu", "uid": i.uid, "sinal": "×", "com": N.de(partes - cabem + 1), "antes": era, "depois": i.valor })

## A Menos Cem não apanha: ela é o que devem a ela. Cada dívida perdoada sai do livro. No azul, ela não tem mais o que fazer aqui.
const CADERNETA := [
	{ "nome": "Dívida da Viúva", "valor": "-36", "veste": "papelada veu", "fala": "Trinta e seis, duas parcelas, nove anos. Essa aqui eu adoro. Ela *nunca* vai pagar." },
	{ "nome": "Onze anos", "valor": "-44", "veste": "papelada coco", "fala": "E a sua, Quatro. Onze anos. Você mesmo nunca deu baixa nela, que eu sei. Não pode. É a regra mais velha da casa." },
]
static func _menosCem(b: Batalha, i: Dictionary):
	var n: int = i.memoria.get("chamadas", 0)
	if b.vivos().all(func(o): return o.get("tipo", "") != "caderneta") and n < CADERNETA.size():
		i.memoria.chamadas = n + 1
		var d: Dictionary = TODOS.caderneta.duplicate(true); d.merge(CADERNETA[n], true); d.tipo = "caderneta"; d.merge(LOGICA.caderneta); d.erase("fala")
		if n == CADERNETA.size() - 1: d.regras.erase("com_baixa"); d.regras.erase("sem_igual"); d.regras.sem_juros = true; d.regras.sem_baixa = true
		return { "t": "chamar", "quem": d, "fala": CADERNETA[n].fala }
	var vez: int = i.memoria.get("vez", 0); i.memoria.vez = vez + 1
	match vez % 3:
		0: return { "t": "atacar", "jeito": "perolas", "fala": "Senta, meu amor. Toma um chá. É por conta da casa, e a casa anota." } if vez == 0 else { "t": "atacar", "jeito": "perolas" }
		1: return { "t": "fazer", "f": _renegociar, "aviso": "vai renegociar", "fala": "Renegociei. Ficou ótimo para todo mundo." }
	return { "t": "atacar", "todos": true, "vezes": 0.7, "jeito": "bracos", "fala": "Vem cá. Vem, que a tia não morde." }
static func _renegociar(b: Batalha, _i: Dictionary, ev: Array) -> void:
	var quem := []
	for o in b.vivos():
		if o.get("tipo", "") != "caderneta" or o.regras.get("sem_juros", false): continue
		var antes: Vector3i = o.valor; o.valor = N.operar(o.valor, "−", 4, true).valor; quem.append({ "uid": o.uid, "antes": antes, "depois": o.valor })
	if quem.size(): ev.append({ "t": "juros", "k": 4, "quem": quem })
static func _caderneta(b: Batalha, ela: Dictionary, i: Dictionary, como: String, ev: Array) -> void:
	if i.get("tipo", "") != "caderneta" or not como in ["baixa", "igualado"]: return
	var antes: Vector3i = ela.valor; var d := absi(i.original.x)
	ela.valor = N.operar(ela.valor, "+", d, true).valor
	ev.append({ "t": "cresceu", "uid": ela.uid, "sinal": "+", "com": N.de(d), "antes": antes, "depois": ela.valor })
	if N.real(ela.valor) < 0:
		ev.append({ "t": "disse", "uid": ela.uid, "texto": ["Perdoou? Com que autoridade? …Ah. Com a dele.", "Menos uma página. Tudo bem. O livro é grosso."][mini(ela.memoria.get("perdoadas", 0), 1)] }); ela.memoria.perdoadas = ela.memoria.get("perdoadas", 0) + 1
		return
	ev.append({ "t": "disse", "uid": ela.uid, "texto": "Quatro. *Positivo.* Eu estou no azul." }); ev.append({ "t": "disse", "uid": ela.uid, "texto": "Ninguém me deve nada. Então quem é que vai bater na minha porta?" })
	ela.vivo = false; ela.saida = "parou"; b.conta.xp += ela.xp
	for o in b.vivos(): o.vivo = false; o.saida = "parou"
	ev.append({ "t": "parou", "uid": ela.uid })
## Dívida dela não se quita: sempre sobra uma taxa.
static func _taxa(b: Batalha, i: Dictionary, _antes: Vector3i, ev: Array) -> void:
	if N.real(i.valor) < 0 and N.inteiro(i.valor): return
	var ela = null
	for o in b.vivos(): if o.get("tipo", "") == "menosCem": ela = o
	var antes: Vector3i = i.valor; i.valor = N.de(-1) if N.real(i.valor) >= 0 else N.de(roundi(N.real(i.valor)))
	if ela != null and not ela.memoria.has("taxa") and N.real(antes) >= 0: ela.memoria.taxa = true; ev.append({ "t": "disse", "uid": ela.uid, "texto": "Quitar? Aqui ninguém quita, meu amor. Sempre sobra uma taxa." })
	ev.append({ "t": "virou", "uid": i.uid, "antes": antes, "depois": i.valor })

static func _crupie(b: Batalha, i: Dictionary):
	match i.passo % 3:
		0: var c: String = ["21", "7", "13", "31", "11", "27"][b.dado.randi() % 6]; return { "t": "virar", "para": c, "aviso": "vai trocar as cartas: %s" % c } if N.de(c) != i.valor else "atacar"
		1: return "atacar"
	return { "t": "sugar", "quanto": 2, "fala": "A casa sempre ganha." } if b.tinta > 3 else "atacar"

## O Noventa e Um aguenta sete contas no terno branco. Quem dividir por sete vê o que tem dentro, e ele também vê.
static func _noventaUm(b: Batalha, i: Dictionary, antes: Vector3i, ev: Array) -> void:
	i.memoria.contas = i.memoria.get("contas", 0) + 1
	var abriu: bool = antes == N.de(91) and i.valor in [N.de(13), N.de(7)]
	if abriu and b.rodada < 3: # acharam cedo demais: ele segura a mão no ar, e é aí que vocês sabem que acharam
		var ja: bool = i.memoria.has("quase"); i.memoria.quase = true; i.memoria.animo = "raiva"
		if not ja: i.forca *= 1.3
		_virar(i, 91, "Eu disse *não*. Dois. Três. Cinco. Eu disse NÃO." if ja else "Tira. A mão. Daí.", ev)
		return
	if abriu:
		i.memoria.abriu = true; b.conta.abriu = 1
		ev.append({ "t": "disse", "uid": i.uid, "texto": "…" }); ev.append({ "t": "disse", "uid": i.uid, "texto": "Isso é um truque. Isso é um truque. Põe de volta. PÕE DE VOLTA." })
	if abriu or i.memoria.contas >= 13:
		if not abriu: ev.append({ "t": "disse", "uid": i.uid, "texto": "O terno. Vocês sujaram o terno. Chega." })
		i.valor = N.de(91); i.vivo = false; i.saida = "parou"
		b.conta.xp += i.xp; b.conta.virgulas += i.virgulas
		for o in b.vivos(): o.vivo = false; o.saida = "parou"
		ev.append({ "t": "parou", "uid": i.uid })
		return
	if not N.inteiro(i.valor) or N.real(i.valor) <= 0 or N.real(i.valor) > 300: _virar(i, 91, "Noventa e um. NOVENTA E UM. Está bordado na camisa.", ev)
	elif i.memoria.contas == 4: ev.append({ "t": "disse", "uid": i.uid, "texto": "Vocês pegam no meu nome com essa mão suja." })
	elif i.memoria.contas == 9: ev.append({ "t": "disse", "uid": i.uid, "texto": "Eu sou o mais puro daqui. Pergunta para ela. PERGUNTA PARA ELA." })

## A Madrinha chama o crivo todo fim de rodada. A cada ponto perdido, recomeça num primo menor e fica mais difícil de prever.
const PONTOS := [
	{ "v": 97, "ks": [2, 3], "fala": "Dois. Senta, que isso é rápido." },
	{ "v": 89, "ks": [3, 5], "fala": "Caiu um ponto. Na minha idade acontece." },
	{ "v": 83, "ks": [5, 3], "depois": "2", "fala": "Agora eu faço dois pontos antes de puxar a linha. Preste atenção na mão." },
	{ "v": 79, "ks": [7, 5], "depois": "3", "fala": "Eu criei aquele menino desde que ele era deste tamanho." },
	{ "v": 73, "ks": [3, 7], "depois": "5", "fala": "Vocês não viram nada. É só dizer. *Vocês não viram nada.*" },
]
static func _madrinha(b: Batalha, i: Dictionary):
	var f: Dictionary = PONTOS[i.memoria.get("pontos", 0)]; var n: int = i.memoria.get("vez", 0); i.memoria.vez = n + 1
	var p := { "t": "atacar", "crivo": f.ks[n % f.ks.size()], "jeito": "agulhas" if n % 2 == 0 else "crivo" }
	if n % 3 == 2: p.todos = true; p.vezes = 0.7; p.moldura = "laco"; p.jeito = "agulhas"
	if f.has("depois"): p.depois = ["+", f.depois]
	# o fio puxado: o que sobrou da rodada passada se desfaz
	if i.valor != N.de(f.v): i.valor = N.de(f.v); i.memoria.voltou = true
	if not i.memoria.has("disse%d" % f.v): i.memoria["disse%d" % f.v] = true; p.fala = f.fala
	return p
static func _novelo(_b: Batalha, i: Dictionary, _antes: Vector3i, ev: Array) -> void:
	if not N.inteiro(i.valor) or N.real(i.valor) <= 1 or N.real(i.valor) > 400: _virar(i, PONTOS[i.memoria.get("pontos", 0)].v, "Desmancho e faço de novo.", ev)
static func _desmancha(b: Batalha, i: Dictionary, k: int, ev: Array) -> void:
	i.memoria.pontos = i.memoria.get("pontos", 0) + 1; i.memoria.vez = 0
	ev.append({ "t": "desmanchou", "uid": i.uid, "k": k, "faltam": PONTOS.size() - i.memoria.pontos })
	if i.memoria.pontos >= PONTOS.size():
		i.vivo = false; i.saida = "parou"; b.conta.xp += i.xp; b.conta.virgulas += i.virgulas
		ev.append({ "t": "parou", "uid": i.uid }); return
	var antes: Vector3i = i.valor
	i.valor = N.de(PONTOS[i.memoria.pontos].v)
	ev.append({ "t": "virou", "uid": i.uid, "antes": antes, "depois": i.valor })

static func _cupido(b: Batalha, i: Dictionary):
	if b.vivos().size() >= 3: return { "t": "casar", "fala": "Vocês dois têm TUDO a ver. Assinem aqui." }
	return "atacar" if i.passo % 2 else { "t": "operar", "sinal": "+", "com": "4" }

## O Prefeito e o reflexo fazem as contas ao contrário um do outro. Quando ficam diferentes demais, o espelho racha e ele fica sozinho.
static func _prefeito(b: Batalha, i: Dictionary, _antes: Vector3i, ev: Array) -> void:
	var par := b.vivos().filter(func(o): return o.regras.get("espelho") == "palacio")
	if par.size() < 2:
		if N.real(i.valor) <= 0: _virar(i, 32, "Sem ele eu sou metade. Metade ainda manda.", ev)
		return
	if N.real(i.valor) <= 0: _virar(i, 1, "Nós não acabamos.", ev)
	var p: Dictionary = par[0] if par[0].tipo == "prefeito" else par[1]
	var v: Dictionary = par[1] if par[0].tipo == "prefeito" else par[0]
	if i.uid == p.uid: p.memoria.contas = p.memoria.get("contas", 0) + 1
	var longe := absf(N.real(p.valor) - N.real(v.valor))
	# a conta chega primeiro em um e depois no outro: só olha a diferença quando os dois já sentiram
	if i.uid != (v.uid if ev.any(func(x): return x.t == "operou" and x.alvo == p.uid) else p.uid): return
	if p.memoria.get("contas", 0) < 4 or longe < 40 and p.memoria.contas < 7:
		if not p.memoria.has("estalo") and p.memoria.get("contas", 0) >= 2: p.memoria.estalo = true; ev.append({ "t": "estalou", "uid": v.uid, "texto": "O vidro estala. O Prefeito do espelho levantou a mão um pouco depois." })
		return
	v.vivo = false; v.saida = "partiu"
	ev.append({ "t": "disse", "uid": p.uid, "texto": "Levanta a mão. Levanta a mão quando eu levanto! Por que você não está LEVANTANDO?" })
	ev.append({ "t": "quebrou", "uid": v.uid })
	p.regras.erase("sem_igual"); p.regras.erase("espelho"); p.passo = 0; p.forca = 1.25
	if not N.inteiro(p.valor) or N.real(p.valor) < 1 or N.real(p.valor) > 99:
		_virar(p, clampi(roundi(N.real(p.valor)), 12, 64), "Endireita. Endireita essa faixa.", ev)
	p.padrao = [{ "t": "atacar", "fala": "Ele só está cansado! Ele vai voltar!" }, { "t": "operar", "sinal": "+", "com": "4", "fala": "Nós. Eu disse nós." }, { "t": "atacar", "todos": true, "vezes": 0.7, "fala": "NÃO OLHEM PARA ELE!" }]
	b.planejar(p); p.novato = true

static func _virar(i: Dictionary, para: int, fala: String, ev: Array) -> void:
	var antes: Vector3i = i.valor
	i.valor = N.de(para)
	ev.append({ "t": "disse", "uid": i.uid, "texto": fala }); ev.append({ "t": "virou", "uid": i.uid, "antes": antes, "depois": i.valor })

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
	ev.append({ "t": "disse", "uid": novos[1], "texto": "Trinta anos do seu lado e você nunca me viu? A gente é o MESMO RISCO!" })

## Na primeira vez que ficam iguais, os Uns se olham e se assustam: trocam de lugar, e quem valia um passa a valer dez.
static func _uns(b: Batalha, i: Dictionary, outro: Dictionary, ev: Array) -> bool:
	if i.memoria.get("olhou", false): return false
	var esq: Dictionary = i if i.tipo == "umDez" else outro
	var dir: Dictionary = outro if i.tipo == "umDez" else i
	ev.append({ "t": "disse", "uid": esq.uid, "texto": "Ei. Espera. Você tem a minha cara. Eu sou bonito." })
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
	ev.append({ "t": "disse", "uid": i.uid, "texto": "Zerar um fiscal? O regulamento não prevê. Então não aconteceu." })
	ev.append({ "t": "cresceu", "uid": i.uid, "sinal": "+", "com": N.de(8), "antes": N.de(0), "depois": N.de(8) })

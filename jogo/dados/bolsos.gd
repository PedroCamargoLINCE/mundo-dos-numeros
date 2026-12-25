class_name Bolsos
## O que cada pessoa leva no bolso, para a mão esquerda (nucleo/mao.gd). Uma pessoa por linha.
## t: "virgulas" (n) · "item" (id) · "vestigio" (id). texto: o que o narrador conta quando ela tira. devolve: quando você põe de volta.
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

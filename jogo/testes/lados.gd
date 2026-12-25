extends SceneTree
## As histórias de lado (dados/cenas/lado_*.txt), jogadas pelo robô sobre o caminho da história.
## Uso: gd lados [semente] [diario]. Fica fora do tj para não alongar a bateria principal.
var ok := 0
var erros: Array[String] = []
var atual := ""
func teste(nome: String) -> void: atual = nome
func e(cond: bool, texto: String) -> void:
	if cond: ok += 1
	else: erros.append("%s: %s" % [atual, texto])
func ig(a, b, texto := "") -> void: e(a == b, "%s esperava %s, veio %s" % [texto, b, a])

func _init() -> void: _tudo.call_deferred()

## Um robô novo, no mesmo ponto da história que r, posto num mapa.
func copia(r: Robo, mapa: String, marca: String) -> Robo:
	var c := Robo.new(1, Estado.de_dados(JSON.parse_string(JSON.stringify(r.m.e.para_dados()))))
	c.m.montar()
	await vai(c, mapa, marca)
	return c
func vai(r: Robo, mapa: String, marca: String) -> void: await r.m.rodar(func(): await r.m.ir(mapa, marca))
func disse(r: Robo, trecho: String) -> bool: return r.diario.any(func(l): return l.contains(trecho))
func fecha(r: Robo) -> void:
	for f in r.falhas: e(false, f)
	if "diario" in OS.get_cmdline_user_args(): print("\n== %s ==\n%s" % [atual, "\n".join(r.diario)])

func _tudo() -> void:
	Roteiro.carregar(); Mapas.carregar()
	var sem := 1
	for x in OS.get_cmdline_user_args(): if x.is_valid_int(): sem = int(x)
	var r := Robo.new(sem)
	await Percurso.prologo(r)
	await carta_na_vila(r)
	await Percurso.desparelha(r)
	await carta_em_desparelha(r)
	await meia_duzia(r)
	await cheiro_de_bolo(r)
	await Percurso.porao(r)
	await Percurso.torre(r)
	await depois_da_derivada(r)
	await amigos_em_cima(r)
	await madame(r)
	await capela(r)
	await Percurso.parelha(r)
	await amigos_embaixo(r)
	await Percurso.avulsos(r)
	await parelha_solta(r)
	await crivo_de_manha(r)
	await deposito(r)
	await colador(r)
	await achados(r)
	for f in r.falhas: erros.append("caminho da história: " + f)
	for x in erros: printerr("FALHOU  ", x)
	print("%d conferências certas, %d erradas" % [ok, erros.size()])
	quit(1 if erros.size() else 0)

func carta_na_vila(r0: Robo) -> void:
	teste("carta: vila")
	ig(r0.m.e.itens.get("cartaUm", 0), 1, "o Um do Correio entregou a carta")
	ig(r0.m.e.missoes.get("carta"), "levar", "missão")
	e(disse(r0, "marca redonda de um copo"), "a carta foi lida na entrega")
	var r := await copia(r0, "padaria", "s:c")
	r.m.e.bandeiras.erase("cartaPadeiro") # o caminho da história pode já ter passado por aqui com a carta
	await r.ir("p")
	e(bool(r.m.v("cartaPadeiro")) and disse(r, "Eu nunca fui a lugar nenhum"), "o padeiro leu")
	var n := r.diario.size()
	await r.ir("p")
	ig(r.diario.slice(n).filter(func(l): return l.contains("carta")).size(), 0, "o padeiro só lê uma vez")
	fecha(r)

func carta_em_desparelha(r0: Robo) -> void:
	teste("carta: Desparelha")
	var r := await copia(r0, "desparelha", "h:b")
	for b in ["cartaUnzinho", "cartaSobrante"]: r.m.e.bandeiras.erase(b)
	await r.ir("k")
	e(bool(r.m.v("cartaUnzinho")) and disse(r, "Tem o meu nome"), "Unzinho ouviu a carta")
	r.m.e.bandeiras.erase("jogouZerinho"); r.respostas["Zerinho… ou… um"] = 1
	await r.ir("l w")
	ig(r.m.v("jogouZerinho"), 2, "as crianças chamam para o zerinho ou um, e quem põe zero sai")
	var onde := "desparelha" if r.m.coisa("i") != null and r.m.ativa(r.m.coisa("i")) else "taverna"
	if onde == "taverna": await vai(r, "taverna", "s:c")
	await r.ir("i" if onde == "desparelha" else "1")
	e(bool(r.m.v("cartaSobrante")) and disse(r, "É o meu ramo"), "o Sobrante leu, em %s" % onde)
	ig(r.m.e.itens.get("cartaUm", 0), 1, "a carta continua no bolso")
	fecha(r)

func meia_duzia(r0: Robo) -> void:
	teste("meia dúzia")
	var r := await copia(r0, "portaoDesparelha", "e:d")
	for i in 3: if r.m.e.missoes.get("duzia", "") == "": await r.ir("e")
	ig(r.m.e.missoes.get("duzia"), "casa", "o Emprestado pediu")
	await vai(r, "desparelha", "h:b")
	await r.ir("h")
	ig(r.m.e.mapa, "hortaCasa", "a porta da horta abre depois do pedido")
	await r.ir("K m C n d t")
	ig(r.m.e.missoes.get("duzia"), "gole", "Trinta e Sete contou")
	await r.ir("s")
	ig(r.m.e.mapa, "desparelha", "saiu da casa")
	await vai(r, "portaoDesparelha", "e:d")
	r.m.e.vestigios["7"] = r.m.e.vestigios.get("7", 0) + 1; r.m.e.vestigios["1"] = r.m.e.vestigios.get("1", 0) + 1; r.m.e.vestigios.erase("6")
	r.respostas["Ele estende a mão sem olhar"] = 0
	await r.ir("e e")
	e(bool(r.m.v("goleSete")) and bool(r.m.v("goleUm")) and not bool(r.m.v("virouSeis")), "o 7 e o 1 não são ele")
	r.m.e.vestigios["6"] = 1
	await r.ir("e")
	e(bool(r.m.v("virouSeis")) and r.m.e.vestigios.get("6", 0) == 0, "o 6 é")
	ig(r.m.e.missoes.get("duzia"), "recado", "missão")
	e(not r.m.ativa(r.m.coisa("e")) and r.m.ativa(r.m.coisa("+seis")), "o Emprestado deu lugar ao Seis")
	await r.ir("+seis")
	e(disse(r, "Seis: Seis. Hoje eu sou Seis"), "o Seis fala com o nome curto")
	await r.ir("B")
	e(bool(r.m.v("vinteSoubeSeis")) and disse(r, "comprou um pão"), "o Caixeiro Vinte sente a falta do freguês")
	await vai(r, "desparelha", "h:b")
	await r.ir("h t")
	ig(r.m.e.missoes.get("duzia"), "feita", "recado dado")
	ig(r.m.e.itens.get("ervilha", 0), 2, "sopa")
	e(not r.m.ativa(r.m.coisa("t")) and not r.m.ativa(r.m.coisa("d")), "ela saiu com o cachorro")
	await r.ir("m s")
	await vai(r, "portaoDesparelha", "e:d")
	await r.ir("+trintaSete +sobra +seis")
	e(disse(r, "Não é visita. Eu trouxe ervilha"), "ela está no acampamento")
	fecha(r)

func cheiro_de_bolo(r0: Robo) -> void:
	teste("cheiro de bolo")
	var r := await copia(r0, "desparelha", "j:b")
	await r.ir("j j")
	ig(r.m.e.mapa, "desparelha", "sem ser Dezenove não entra")
	ig(r.m.e.missoes.get("bolo"), "ser", "o olho mágico falou da filha")
	r.m.mudar_valor(N.de(19))
	await r.ir("j")
	ig(r.m.e.mapa, "casaBolo", "Dezenove entra")
	await r.ir("q t m")
	ig(r.m.e.missoes.get("bolo"), "feita", "comeu o bolo")
	ig(r.m.e.itens.get("bolo", 0), 2, "levou bolo")
	await r.ir("m t s j")
	ig(r.m.e.mapa, "casaBolo", "a filha entra de novo")
	await r.ir("s")
	r.m.mudar_valor(N.de(2))
	await r.ir("j")
	ig(r.m.e.mapa, "desparelha", "quem não é a filha fica de fora")
	await r.m.rodar(func(): await Roteiro.rodar("ladoDezenove", r.m))
	e(bool(r.m.v("dezenoveSoube")) and disse(r, "Então eu passei lá"), "a Dezenove ficou sabendo")
	fecha(r)

func depois_da_derivada(r0: Robo) -> void:
	teste("depois da derivada")
	var r := await copia(r0, "desparelha", "h:b")
	r.m.e.bandeiras["cartaSobrante"] = 1
	for b in ["cartaNaMao", "cartaDezesseis"]: r.m.e.bandeiras.erase(b)
	r.respostas["Ele estende a mão fechada"] = 1
	await r.ir("+unzinho")
	e(bool(r.m.v("zerinho")) and disse(r, "É justo. Eu acho"), "zerinho ou um")
	await r.ir("+unzinho z z")
	e(bool(r.m.v("cartaNaMao")) and disse(r, "A mão não fecha"), "a carta e a mão do Sobrante")
	await r.ir("+umE +umD +umE +umD")
	e(bool(r.m.v("cartaUns")) and bool(r.m.v("unsCulpa")), "os dois Uns leram, e depois falaram do alto-falante")
	await vai(r, "somados", "s:c")
	for i in 3: if not bool(r.m.v("cartaDezesseis")): await r.ir("6")
	e(bool(r.m.v("cartaDezesseis")) and disse(r, "passo* no corredor"), "o Um de dentro da Dezesseis ouviu")
	ig(r.m.e.itens.get("cartaUm", 0), 1, "a carta continua no bolso")
	fecha(r)

func amigos_em_cima(r0: Robo) -> void:
	teste("onze parcelas: em cima")
	var r := await copia(r0, "parelha", "j:b")
	await r.ir("j j")
	ig(r.m.e.mapa, "parelha", "as duas primeiras vezes a casa não abre")
	await r.ir("j")
	ig(r.m.e.mapa, "casaAmigo", "na terceira, abre")
	await r.ir("m b k v")
	ig(r.m.e.missoes.get("amigos"), "descer", "ele pediu")
	ig(r.m.e.itens.get("contaAmigo", 0), 1, "guardanapo")
	await r.ir("v s j")
	ig(r.m.e.mapa, "casaAmigo", "depois de aberta, a porta abre direto")
	fecha(r)

func amigos_embaixo(r0: Robo) -> void:
	teste("onze parcelas: embaixo")
	var r := await copia(r0, "avulsos2", "D:b")
	await r.ir("+amiga")
	e(disse(r, "puseram “outros”"), "sem guardanapo, ela só conversa")
	r.m.e.itens["contaAmigo"] = 1; r.m.e.missoes["amigos"] = "descer"
	await r.ir("+amiga +amiga")
	ig(r.m.e.missoes.get("amigos"), "subir", "ela respondeu")
	ig([r.m.e.itens.get("contaAmigo", 0), r.m.e.itens.get("contaAmiga", 0)], [0, 1], "o guardanapo virou")
	fecha(r)

func parelha_solta(r0: Robo) -> void:
	teste("carta: Parelha")
	e(bool(r0.m.v("cartaUmDeNovo")) and disse(r0, "um dos onze chorou"), "sendo Um de novo, a carta serve")
	e(bool(r0.m.v("avulsosLivres")), "os avulsos estão soltos")
	var r := await copia(r0, "parelha", "j:b")
	r.m.e.bandeiras.erase("cartaBasilio")
	await r.ir("b")
	e(bool(r.m.v("cartaBasilio")) and disse(r, "fio de palha"), "o Basílio segurou a carta")
	teste("onze parcelas: juntos")
	var v0: int = r.m.e.virgulas
	r.m.e.missoes["amigos"] = "subir"; r.m.e.itens["contaAmiga"] = 1; r.m.e.bandeiras["amigosAbriu"] = 1
	await r.ir("j a")
	ig(r.m.e.missoes.get("amigos"), "feita", "ela mesma entregou")
	ig(r.m.e.itens.get("contaAmiga", 0), 0, "o guardanapo ficou com eles")
	ig(r.m.e.virgulas, v0 + 22, "prêmio")
	await r.ir("v a m s 3")
	e(bool(r.m.v("perfeitoSoube")) and disse(r, "Eu dou eu mesmo"), "o Vinte e Oito fica sabendo dos amigos")
	fecha(r)
	var q := await copia(r0, "parelha", "j:b")
	q.m.e.missoes["amigos"] = "descer"; q.m.e.itens["contaAmigo"] = 1; q.m.e.bandeiras["amigosAbriu"] = 1
	await q.ir("j v")
	ig(q.m.e.missoes.get("amigos"), "feita", "quem não achou lá embaixo entrega em cima")
	fecha(q)
	var z := await copia(r0, "parelha", "j:b")
	for i in 3: if z.m.e.mapa != "casaAmigo": await z.ir("j")
	await z.ir("v a")
	e(z.m.e.mapa == "casaAmigo" and not z.m.e.missoes.has("amigos"), "quem nunca pegou o guardanapo só vê os dois jantando")
	fecha(z)

## O Crivo depois do amanhecer, sem jogar o ato inteiro: a manhã só depende da marca.
func crivo_de_manha(r0: Robo) -> void:
	teste("a cortina amarela")
	var r := await copia(r0, "baixa", "N:b")
	await r.ir("+c166")
	e(disse(r, "vão do portão"), "antes do amanhecer ele olha da Baixa")
	r.m.e.bandeiras["passouPeneirada"] = 1; r.m.e.vestigios["1"] = 1; r.respostas["exatamente o que ele diz que falta"] = 0
	await r.ir("9 9")
	e(bool(r.m.v("ofereceuUm")) and r.m.e.vestigios.get("1", 0) == 1 and disse(r, "fico sem assunto"), "o Noventa e Nove recusa o um que falta, e devolve")
	teste("o Crivo de noite")
	var n := await copia(r0, "crivo", "N:b")
	for b in n.m.coisas: if b.tipo == "bicho": b.sumiu = true # a ronda fica com o caminho da história
	await n.ir("+sonambulo +sonambulo +varal6 +poltrona12 +abajur22 +caixote21 +lousa32")
	e(disse(n, "Vinte e cinco") and disse(n, "a gente também") and disse(n, "apagado com a manga"), "o que sobrou nos lotes, no caminho do Arquivo")
	n.m.e.bandeiras["casouCapela"] = 1
	await n.ir("+o89 +o89 ω")
	e(disse(n, "faz a porta") and disse(n, "achando graça de novo") and disse(n, "não responder por ele"), "quem casou na capela chega ao Crivo e acha a casa 89 ocupada")
	fecha(n)
	teste("a cortina amarela")
	r.m.e.bandeiras["amanheceu"] = 1
	await vai(r, "crivo", "N:b")
	await r.ir("d")
	e(not r.m.e.missoes.has("cortina"), "sem falar com ele, ela só fala da cortina")
	await r.ir("+c166")
	ig(r.m.e.missoes.get("cortina"), "janela", "ele não bate")
	await r.ir("+c166 d")
	ig(r.m.e.missoes.get("cortina"), "cor", "ela pergunta da cor")
	await r.ir("d +c166")
	ig(r.m.e.missoes.get("cortina"), "feita", "a janela abre")
	await r.ir("d d +c166")
	e(bool(r.m.v("cortinaDisse")) and disse(r, "Eu disse que não lembrava"), "ela admite, sem pedir desculpa")
	for k in ["duzia", "bolo", "amigos", "capela"]: r.m.e.missoes[k] = "feita"
	await r.ir("+recados +recados +recados +recados +recados +recados")
	e(bool(r.m.v("postalSeis")) and bool(r.m.v("postalBolo")) and bool(r.m.v("postalAmigos")) and bool(r.m.v("postalCapela")) and disse(r, "Estamos bem") and disse(r, "cai arroz") and disse(r, "Já serve"), "o caixote traz notícia de cada história fechada, uma por vez")
	await r.ir("ω")
	e(disse(r, "“Primo de quem?”") or disse(r, "tentando fazer café") or disse(r, "cadeira na calçada"), "sem casamento, a casa 89 é uma casa qualquer")
	r.m.e.bandeiras["casouCapela"] = 1
	await r.ir("ω ω")
	e(disse(r, "posta para três") and not r.m.coisas.any(func(x): return x.id == "+o89" and r.m.ativa(x)), "de manhã os dois Oitenta e Nove tomam café")
	teste("gente de volta aos lotes")
	await r.ir("+c52 +c4 +c9 +c81 +c81 +cadeira81 +c18 +c38 +lousa32")
	e(disse(r, "Emagreceu") and disse(r, "presente") and (disse(r, "despensa") or disse(r, "açúcar")) and disse(r, "ouço diferente") and disse(r, "feijão") and disse(r, "oito, nove, dez"), "os seis falam, e a lousa ganhou lição nova")
	fecha(r)

func madame(r0: Robo) -> void:
	teste("a cartomante")
	var r := await copia(r0, "portaoParelha", "O:d")
	var v0: int = r.m.e.virgulas
	for par in [[2, "leuDois"], [3, "leuPrimo"], [3, ""], [4, "leuQuadrado"]]:
		r.m.mudar_valor(N.de(par[0])); await r.ir("+madame")
		if par[1] != "": e(bool(r.m.v(par[1])), "leitura de %d" % par[0])
	e(disse(r, "debaixo da lona"), "número repetido manda para a mesa")
	e(bool(r.m.v("madameTres")) and r.m.e.virgulas == v0 + 12, "na terceira leitura diferente, ela paga")
	for par in [[6, "leuPar"], [9, "leuQuadrado"], [15, "leuImpar"]]:
		r.m.mudar_valor(N.de(par[0])); await r.ir("+madame")
		e(bool(r.m.v(par[1])), "leitura de %d" % par[0])
	e(bool(r.m.v("madameCinco")) and r.m.e.vestigios.get("36", 0) == 1, "na quinta, a carta dela")
	r.m.mudar_valor(N.de(1)); await r.ir("+madame +madame")
	e(bool(r.m.v("leuUm")) and disse(r, "fico só olhando"), "depois da quinta ela ainda lê número novo, e só olha o repetido")
	fecha(r)

func capela(r0: Robo) -> void:
	teste("a capela da soma")
	var r := await copia(r0, "estradaPares", "N:b")
	for x in r.m.coisas: if x.tipo == "bicho": x.sumiu = true
	await r.ir("+arroz1 +arroz2 +arroz3 +capela")
	ig(r.m.e.mapa, "capelaFora", "a trilha de arroz leva à capela")
	await r.ir("T F p l")
	ig(r.m.e.mapa, "capelaFora", "a sacristia não abre antes de a juíza pedir")
	await r.ir("m n f! f j n")
	e(disse(r, "formulário de multa"), "o bolso do fiscal conta quem ele é")
	e(bool(r.m.v("noivoContou")) and disse(r, "Ele falou do muro"), "o fiscal da porta é o noivo, e a noiva sabe")
	ig(r.m.e.missoes.get("capela"), "ver", "a juíza pede para ver a capela por dentro")
	await r.ir("l")
	ig(r.m.e.mapa, "capelaNave", "a sacristia abre depois do pedido")
	await r.ir("x L q A")
	ig(r.m.e.missoes.get("capela"), "sino", "o casal do altar manda atrás do sino")
	await r.ir("t X[base] P p")
	ig(r.m.e.mapa, "capelaSino", "quem é par sobe pela escada dos pares")
	await r.ir("4 R p I 3 X[+3,+4] i")
	e(disse(r, "CAMAROTE DOS QUADRADOS") and disse(r, "ESCADA DOS ÍMPARES"), "os portões se apresentam")
	ig([r.m.e.valor, r.m.e.mapa], ["9", "capelaSino"], "nove sobe pela escada dos ímpares")
	await r.ir("S c")
	e(bool(r.m.v("cordaSolta")), "o nó desfeito e o que morava no sino vencido")
	ig(r.m.e.missoes.get("capela"), "tocar", "a corda caiu até a nave")
	await r.ir("c S i X[base] s c")
	e(bool(r.m.v("sinoTocou")) and not r.m.coisas.any(func(x): return x.tipo == "bicho" and r.m.ativa(x)), "o sino toca e os casais vão embora")
	await r.ir("c x s j")
	e(bool(r.m.v("juizaEntrou")) and r.m.e.missoes.get("capela") == "casar", "a juíza entra depois de trinta anos")
	e(not r.m.coisas.any(func(x): return x.tipo == "npc" and r.m.ativa(x)), "e o terreiro esvazia")
	await r.ir("l")
	e(bool(r.m.v("altarFeito")) and disse(r, "não tinha outro compromisso"), "ela termina o casamento que deixou no meio")
	await r.ir("o M G B K")
	e(bool(r.m.v("casouCapela")) and disse(r, "Puta que me somou") and disse(r, "A mão esquerda pega"), "o casamento novo, com testemunha")
	ig(r.m.e.missoes.get("capela"), "feita", "missão")
	e(r.m.e.itens.get("buque", 0) > 0 or str(r.m.e.para_dados()).contains("buque"), "o buquê ficou com alguém do grupo")
	await r.ir("N N N o M K A c")
	e(disse(r, "Ninguém divide"), "o número novo já tem planos")
	var pp := await copia(r, "portaoParelha", "O:d")
	await pp.ir("p")
	e(disse(pp, "faltou à ronda") and disse(pp, "Boa tarde") , "o porteiro de Parelha deu pela falta do fiscal, e segue a conversa dele")
	fecha(pp)
	await vai(r, "estradaPares", "N:b")
	for x in r.m.coisas: if x.tipo == "bicho": x.sumiu = true
	await r.ir("+arroz1")
	e(disse(r, "passarinhos"), "o arroz da estrada muda depois")
	fecha(r)

func deposito(r0: Robo) -> void:
	teste("o depósito dos riscados")
	var r := await copia(r0, "baixa", "N:b")
	for x in r.m.coisas: if x.tipo == "bicho": x.sumiu = true
	await r.ir("d")
	e(r.m.e.mapa == "baixa" and not r.m.e.missoes.has("deposito") and disse(r, "SOMENTE VOLUME PRIMO"), "na primeira vez a porta só mostra a placa")
	await r.ir("d")
	ig([r.m.e.mapa, r.m.e.missoes.get("deposito")], ["deposito1", "entrar"], "na segunda, entra")
	await r.passos(TesteCaixote.SAIDAS.deposito1[1]); await r.ir("P g")
	e(disse(r, "então nunca") and disse(r, "*Treze.*"), "quatro e nove num caixote só")
	ig(r.m.e.mapa, "deposito2", "a primeira grade")
	await r.passos(TesteCaixote.SAIDAS.deposito2[1]); await r.ir("h")
	ig(r.m.e.mapa, "deposito3", "a segunda, com três caixotes num só")
	await r.ir("Z")
	e(r.m.aqui().x < 8 and disse(r, "SÓ INTEIROS"), "a grade do meio espera a primeira balança")
	await vai(r, "deposito3", "s:c")
	await r.passos(TesteCaixote.SAIDAS.deposito3[1]); await r.ir("g")
	ig(r.m.e.mapa, "deposito4", "as duas balanças do fundo")
	await r.ir("L n n n")
	e(bool(r.m.v("depositoLivre")) and disse(r, "não é do meu setor") and disse(r, "riscado com diploma"), "o conferente carimba e não pergunta")
	ig(r.m.e.missoes.get("deposito"), "feita", "missão")
	e(str(r.m.e.para_dados()).contains("viseiraConferente"), "a viseira de reserva ficou com alguém")
	r.m.e.bandeiras["amanheceu"] = 1
	await vai(r, "crivo", "N:b")
	await r.ir("+c4 +c9 +c38 +c4")
	e(disse(r, "treze na tampa") and disse(r, "A bolha fica no meio") and disse(r, "chegou com terra") and disse(r, "Parede eu sei fazer") or disse(r, "nascente"), "de manhã os caixotes chegaram aos lotes")
	fecha(r)
	var q := await copia(r0, "crivo", "N:b")
	q.m.e.bandeiras["amanheceu"] = 1; await vai(q, "crivo", "N:b")
	await q.ir("+c4")
	e(disse(q, "eu sou quatro"), "sem o depósito, o Quatro conta onde ficou o que era dele")
	fecha(q)

func colador(r0: Robo) -> void:
	teste("o colador")
	var a := await copia(r0, "estrada", "i:b")
	await a.ir("+colador +colador")
	e(disse(a, "Cola no cotovelo") and disse(a, "Cinco gerações"), "na estrada ele reconhece quem arrancou")
	fecha(a)
	var b := await copia(r0, "portaoParelha", "O:d")
	b.m.e.bandeiras["visto.coladorEstrada"] = 1
	await b.ir("+colador +colador")
	e(bool(b.m.v("coladorDeNovo")) and disse(b, "Me pagam um"), "em Parelha ele lembra de você")
	fecha(b)
	var c := await copia(r0, "crivoEstrada", "i:b")
	for x in c.m.coisas: if x.tipo == "bicho": x.sumiu = true
	await c.ir("+colador +colador")
	e(bool(c.m.v("coladorParou")) and disse(c, "voltar a ler") and disse(c, "encostada num muro"), "na beira do Crivo ele parou de colar")
	await vai(c, "baixa", "N:b")
	await c.ir("+colador")
	e(disse(c, "Colei do lado"), "na Baixa ele cola do lado")
	c.m.e.bandeiras["amanheceu"] = 1
	var v0: int = c.m.e.virgulas
	await vai(c, "crivo", "N:b")
	await c.ir("+colador")
	e(disse(c, "Descolar não paga") and c.m.e.virgulas == v0, "quem não cruzou com ele três vezes só vê a mão limpa")
	fecha(c)
	var d := await copia(r0, "crivo", "N:b")
	d.m.e.bandeiras["amanheceu"] = 1
	for k in ["coladorEstrada", "coladorParelha", "coladorBaixa"]: d.m.e.bandeiras["visto." + k] = 1
	await vai(d, "crivo", "N:b")
	v0 = d.m.e.virgulas
	await d.ir("+colador +colador +colador")
	e(bool(d.m.v("cartazBranco")) and d.m.e.virgulas == v0 + 27, "quem cruzou com ele em toda cidade vê o cartaz em branco")
	fecha(d)

func achados(r0: Robo) -> void:
	teste("achados nos cantos")
	for x in [["estrada", "i:b", "+ninho"], ["desparelha", "h:b", "+ioio"], ["estradaPares", "N:b", "+arvoreSo"], ["portaoParelha", "O:d", "+sapato"], ["parelha", "j:b", "+montinhos"], ["crivo", "N:b", "+morno"]]:
		var r := await copia(r0, x[0], x[1])
		r.m.e.bandeiras["amanheceu"] = 1
		if x[0] == "crivo": await vai(r, "crivo", "N:b")
		var antes := [r.m.e.virgulas, r.m.e.vestigios.duplicate()]
		await r.ir(x[2])
		e(antes != [r.m.e.virgulas, r.m.e.vestigios] and not r.m.ativa(r.m.coisa(x[2])), "%s em %s: pegou e sumiu" % [x[2], x[0]])
		fecha(r)

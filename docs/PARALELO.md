# O que existe fora do caminho

O mundo de lado: gente, portas e histórias que não são da trama principal. Tudo aqui é opcional para quem joga e nada aparece como marcador ou aviso. Quem escreve a história não precisa ler este arquivo para trabalhar, só para não pisar em cima.

Arquivos: `jogo/dados/cenas/lado_*.txt`, `jogo/dados/mapas/lado_*.txt`, teste em `jogo/testes/lados.gd` (`gd lados`, com `diario` para ler tudo que foi dito).

## Como uma história de lado começa
Nunca por menu. Começa por uma destas três portas, todas já usadas pelo jogo:
- **a segunda conversa**: a pessoa diz as falas de sempre e, na vez seguinte, pede (o Emprestado);
- **uma coisa do cenário que responde** de um jeito novo quando você volta (o olho mágico da casa do bolo);
- **um objeto que passa de mão** (a carta).

O prêmio principal é uma cena. Vírgula e vestígio vêm junto, pequenos.

## Carta para “Um” (missão `carta`, item-chave `cartaUm`)
O Um do Correio entrega na primeira conversa (ele já falava da carta). Sem rua, sem remetente, só a marca redonda de um copo. Cada Um do caminho lê uma vez, diz que não é dele e fica mexido. Quem já lê: Um da Padaria, Sobrante, Unzinho, o Um de dentro da Dezesseis, os dois Uns que eram o Onze, o Basílio (que segura e não diz que não é dele). No depósito de avulsos, quando você volta a ser Um, o nome do envelope serve em você por um instante (`cartaUmDeNovo`).

Combinado com a frente da história, que fecha a carta no ato 8:
- **o item `cartaUm` fica no bolso** até lá; nenhuma cena de lado tira;
- ninguém, em fala nenhuma, diz de quem é nem para quem;
- o texto não fala de divisão, de Rasgo nem de zero;
- não ligar os pontos com a história do Arquivo do Crivo;
- **Vó Nove e Fiscal Oito não leem a carta.**

Para dar a carta a mais alguém: uma cena `ladoFulano` que chama a original, confere `item.cartaUm` e uma marca `cartaFulano`, e uma linha de troca no bloco `em mapa`.

## Desparelha
| História | Onde começa | Marcas | Notas |
|---|---|---|---|
| **Meia dúzia** (`duzia`) | segunda conversa com o Emprestado, no portão | `virouSeis`, `duziaFora`, `goleSete`, `goleUm` | Ele era Seis e tomava um gole de um para morar como Sete na casa da horta. Vira “Seis do Acampamento”, não curado. Trinta e Sete e o cachorro Sobra saem da casa para o acampamento |
| **Cheiro de bolo** (`bolo`) | segunda batida na casa trancada do sul | `dezenoveSoube` | Só abre para quem vale 19. Dona Noventa e Cinco toma você pela filha. O retrato na parede é de alguém que ninguém lembra, e fica assim |
| **Zerinho ou um** | na terceira conversa com as crianças da praça elas chamam você para jogar; depois da derivada, o Unzinho fica ao lado do Sobrante com a mão estendida | `jogouZerinho` (1 pôs um, 2 pôs zero), `zerinho` | A brincadeira de antes existe para a pergunta de depois pesar. Sem prêmio |
| Os dois Uns na praça | depois da torre | `cartaUns`, `unsCulpa` | Ficam na praça aprendendo a se olhar |

## Parelha
| História | Onde começa | Marcas | Notas |
|---|---|---|---|
| **Onze parcelas** (`amigos`) | terceira vez que você toca na casa FAMÍLIA | `amigosAbriu` | 220 e 284 são números amigos: a soma do que divide um dá o outro. Ninguém diz isso; está nos dois lados do guardanapo (`contaAmigo`, `contaAmiga`). Ela está na ala dos maiores que 100 do depósito e volta sozinha quando os avulsos saem. Fecha de três jeitos: recado completo, guardanapo que não chegou, ou quem nunca pegou e só vê os dois jantando |

## O Crivo
O Lote 1, a Madrinha, o 291 e a contagem da praça são da história. Aqui ninguém toca neles.

| História | Onde começa | Marcas | Notas |
|---|---|---|---|
| **A cortina amarela** (`cortina`) | depois do amanhecer, o Cento e Sessenta e Seis parado no lote ao lado do 83 | `cortinaDisse` | Ele é o filho que a Dona Oitenta e Três riscou (166 é duas vezes 83). Ela não pede desculpa e ele não bate: a janela abre, e só. Antes do amanhecer ele aparece na Baixa, olhando o portão |
| Gente de volta aos lotes | depois do amanhecer | `sombraVista` | Cinquenta e Dois (o do açúcar), Quatro, Novinha, Oitenta e Um, Dezoito e Trinta e Oito. Só conversa, para a cidade não amanhecer vazia. Lote n começa em x = 4 + 5·coluna, y = 5 + 4·linha |

## A Capela da Soma (`lado_capela.txt`, missão `capela`)
O primeiro lugar opcional inteiro: quatro mapas, inimigos, um quebra-cabeça de portões, dois segredos para voltar depois e um prêmio de vestir. Fica fora da Estrada das Duas Mãos, a meio caminho entre Desparelha e Parelha, e usa o que `docs/MUNDO.md` diz do tempo da Tabuada: havia casamento por soma.

**Como se acha.** Três punhados de arroz na beira da estrada, do caminho até uma falha entre as árvores (`+capela`, mapa `estradaPares`). Quem jogou o arroz foi a mãe da noiva, de nervoso. Ninguém manda ir.

**O que acontece.** Atrás da capela interditada há um casamento escondido: a noiva (Quarenta e Cinco, de Desparelha), a mãe dela e a juíza, Dona Noventa e Três, que fez quatrocentos e doze casamentos ali e não entra desde o dia da Lei. Na porta da frente tem um fiscal sentado há quarenta e cinco minutos. É o noivo (Fiscal Quarenta e Quatro, de Parelha: vizinho dela na Reta, com um muro no meio), tomando coragem. O bolso dele, para a mão esquerda, conta isso antes de ele contar.

| Passo | O que se faz | Marca |
|---|---|---|
| `ver` | a juíza aceita você de testemunha e pede para ver a mesa do altar e a corda do sino; a sacristia abre | |
| `sino` | na nave, dois números estão de mãos dadas em cima da mesa desde o dia da Lei: a juíza disse “um instante” e fugiu. Entre os bancos andam Casais Grudentos, os que estavam na fila | `viuAltar` |
| `tocar` | a torre tem duas escadas, uma só para ímpares e uma só para pares (cada cidade pagou a sua), e no meio o camarote dos quadrados, onde a corda está amarrada. Goteira de 3 embaixo, goteira de 4 no coro dos pares, uma mesa: 2 + 3 + 4 = 9 sobe pela escada dos ímpares e entra no camarote. Desfazer o nó solta o que morava no sino (`restao@24` e dois Restos) | `cordaSolta` |
| `chamar` | puxar a corda na nave: os casais ouvem o sino, acham que é para eles e vão embora sem luta | `sinoTocou` |
| `casar` | a juíza ouve o sino, escuta o que há em cima da mesa e entra. Termina primeiro o casamento de trinta anos atrás (Trinta e Dois e Cinquenta e Cinco viram Oitenta e Sete) | `juizaEntrou`, `altarFeito` |
| feita | o casamento novo. A mãe descobre no altar quem é o noivo. Quarenta e Quatro e Quarenta e Cinco viram Oitenta e Nove, de quepe e de véu. A mão esquerda pega o buquê (adereço `buque`, na mão, +16 de vida) | `casouCapela` |

**Para voltar depois.** No coro, uma fresta para a Meia (a caixa de esmolas) e uma pilha de bancos para o Treze (um presente “aos noivos” que nunca foi entregue). A mesa do pé da torre e as duas goteiras continuam servindo a quem passa pela estrada.

**Depois.** O porteiro de Parelha dá pela falta do fiscal (`porteiroSoube44`, e segue a conversa normal dele). Quando você chega à beira do Crivo, o Oitenta e Nove já saiu da capela: de noite está no lote 90, olhando a janela acesa da casa 89, onde mora outro Oitenta e Nove (`oitentaNoveChegou`). De manhã a porta do 89 está aberta e a mesa posta para três (`casa89Aberta`). O caixote do correio traz um envelope com arroz (`postalCapela`).

**Cuidados.** Ninguém ali explica por que 89 serve: ela diz “eu fiz a conta, não digo qual”, e depois “primo, ninguém divide”. O que se diz sobre os dois continuarem dentro do resultado não passa do que a Dezesseis já conta no ato 1. O livro de assentos não tem nenhum “Um e Um”. Os Casais Grudentos da estrada ganham uma origem possível (“os da fila”), sem que ninguém afirme.

## O Depósito dos Riscados (`lado_deposito.txt`, missão `deposito`)
O segundo lugar opcional inteiro, na Baixa. Usa os caixotes de empurrar da frente de mecânicas (`docs/MECANICAS.md`) no passo que ela deixou em aberto: balança que quer primo. Quem nunca desceu ao fundo falso do Vinte aprende aqui do mesmo jeito: a primeira sala tem dois caixotes, uma balança, a regra pregada na parede e nenhum perigo.

**Como se acha.** É o barraco do canto de cima, à direita (porta `d` do mapa `baixa`). Na primeira vez a porta só mostra a placa do Crivo; na segunda, entra. De manhã, o Quatro conta no lote dele onde ficou o que ele tinha (`quatroSemCaixote`).

**A ideia.** Quem é riscado deixa o que tem num caixote com o próprio número, e a balança só libera caixote primo. Como nenhum riscado é primo, ninguém nunca retirou nada (“então nunca”, a lápis, embaixo da regra). Só que caixote encostado em caixote soma, e os números da Baixa, juntos, dão primo. Ninguém diz isso.

| Sala | Caixotes | O que pesa | Para quem é |
|---|---|---|---|
| `deposito1` | 4, 9 | 13 | o Quatro e a Novinha |
| `deposito2` | 18, 38, 81 | 137 (qualquer par falha) | o Dezoito, a Trinta e Oito, o Oitenta e Um |
| `deposito3` | 63 e 20 de um lado, 99 e 52 do outro | 83 solta a grade do meio (`depositoMeio`), 151 abre o fundo | a Sessenta e Três, o Noventa e Nove, o Cinquenta e Dois |
| `deposito4` | o balcão | o Conferente (121) carimba e não pergunta (`depositoLivre`); prêmio: a viseira de reserva (adereço `viseiraConferente`, cabeça, +1 de tinta no começo) | |

**Depois.** De manhã, nos lotes do Crivo, o Quatro, a Novinha e a Trinta e Oito contam que o caixote chegou misturado com o do vizinho (`quatroCaixote`, `novinhaCaixote`, `trintaOitoCaixote`). O livro do balcão já dizia o que havia em cada um: a cadeira do Oitenta e Um, o feijão da Trinta e Oito.

**Para mexer.** Sala nova com balança pede a solução escrita em `SAIDAS`, em `testes/caixote.gd`. O robô da história esbarra em todas as portas de barraco da Baixa, e por isso a primeira batida não pode levar para dentro.

## Gente que atravessa os atos (`lado_caminho.txt`)
| Quem | Onde | Marcas | Notas |
|---|---|---|---|
| **Madame Trinta e Seis** | portão de Parelha, ao lado da mesa da lona | `leuUm`, `leuDois`, `leuPrimo`, `leuQuadrado`, `leuPar`, `leuImpar`, `leuPartido`, `leuNegativo`, `madameTres`, `madameCinco` | Lê o seu número, uma leitura por tipo. Para ouvir outra é preciso ser outro, e a mesa está ao lado: é o jeito de convidar a mexer no próprio valor sem tutorial. Na terceira leitura diferente ela paga 12 vírgulas; na quinta dá a própria carta (um vestígio de 36). Para dar leitura a um tipo novo: uma cena `madameTipo`, uma marca `leuTipo` e uma linha em `madame` e nas duas somas de `madameConta` |
| **O Colador** (243, cinco gerações de fiscal) | estrada, portão de Parelha, beira do Crivo (onde ele para e decide voltar a ler), Baixa e, de manhã, o muro do Crivo | `coladorOi`, `coladorDeNovo`, `coladorFim`, `cartazBranco` | Cola os cartazes da Régua e para de ler. No Crivo amanhecido ele descola. Quem falou com ele nas três paradas vê o cartaz em branco. Para pôr em outra cidade: uma cena `coladorLugar` e uma linha `+colador` |

## Achados nos cantos (`lado_achados.txt`)
Seis coisas pequenas fora da trilha, uma por mapa grande (estrada, Desparelha, Estrada das Duas Mãos, portão de Parelha, Parelha, o Crivo de manhã). Cada uma tem uma frase que só faz sentido naquele lugar. Para pôr mais: uma linha `+nome x y item vestigio vestigio=N texto="…"`; o teste acusa se o canto for inalcançável.

No Crivo há ainda, sem missão:
- **De noite, no caminho do portão ao Arquivo** (era o trecho em que mais se andava sem nada acontecer, medido pela frente de jogabilidade): o que sobrou em cinco lotes vazios (varal, poltrona, abajur aceso sem fio, caixote, lousa) e o Sessenta e Sete, que faz a ronda dormindo e confere lote por lote.
- **De manhã, o caixote do correio** perto do portão: um recado de cada história de lado que você fechou (`postalSeis`, `postalBolo`, `postalAmigos`). É o jeito de o fim do jogo lembrar do que você fez no começo. História nova que queira mandar notícia: mais um `se` em `recados`.

## O mundo repara no que você fez
Falas curtas, uma vez só, em gente que já existia. Servem para uma história de lado não acabar em quem a deu.
| Quem repara | Em quê | Marca |
|---|---|---|
| Caixeiro Vinte, no portão de Desparelha | o Emprestado virou Seis e parou de comprar | `vinteSoubeSeis` |
| Vinte e Oito, o perfeito, em Parelha | os amigos 220 e 284 se reencontraram | `perfeitoSoube` |
| Conselheira Dezenove | você comeu o bolo da mãe dela | `dezenoveSoube` |
| Noventa e Nove, na Baixa | você oferece o vestígio de 1 que “falta” para ele ser cem. Ele recusa e devolve | `ofereceuUm` |

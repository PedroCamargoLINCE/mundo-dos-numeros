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

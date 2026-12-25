# A interface

**Pedido do Pedro (25/12/2026):** o jogo vai encher de mecânicas, e a interface não pode ficar carregada por causa disso. E coisa nova entra pela experiência, como nos jogos bons, não por aviso na tela.

Tudo abaixo é [Claude], para cumprir isso. Vale para todas as frentes. Quem cuida destas regras é a frente de design e interface.

## As cinco regras
1. **Nada novo fica fixo na tela.** No mapa, só o cartão de quem você é fica sempre à vista. Na luta, só a mesa. Qualquer outra coisa aparece quando muda, fica alguns segundos e some.
2. **A tela só mostra o que a história já apresentou.** Um mostrador, botão ou página nova não existe para o jogador antes da cena que o ensina. Guarde isso numa marca do `Estado.bandeiras` e teste a marca antes de desenhar.
3. **O mundo ensina, a tela confirma.** A primeira vez de uma mecânica é uma cena segura, em que só existe aquilo para fazer e errar não custa nada. Texto de instrução na tela é o último recurso, e nunca mais de duas linhas.
4. **Uma coisa de cada vez pede atenção.** No máximo dois avisos de canto à vista. Um só letreiro grande. Se duas coisas mudam juntas, a menos importante espera.
5. **Detalhe mora no caderno.** A tela de jogo responde "o que faço agora?". O caderno responde "o que eu tenho, quem eu sou, o que já aconteceu?". Número que não muda decisão nesta rodada não vai para a tela de jogo.

Quem prefere tudo à vista liga "Painel do mapa: sempre à vista" nos Ajustes (`Painel.sempre`). O padrão continua quieto, e é para o padrão que se desenha.

## O que cada tela pode ter
| Tela | Sempre | Aparece e some | Nunca |
|---|---|---|---|
| Mapa | cartão com nome e facção | vírgulas, olho da vigilância, o que fazer, nome do lugar, tecla da vez (`painel.dicas`) | barras, minimapa, lista de missões, teclas fixas |
| Luta | mesa: quem joga, com quanto, sinais, tinta, ações | previsão em cima do inimigo, selo de intenção, dica de primeira vez, letreiro da conta | segunda barra de recurso, texto de regra, mais de uma linha de botões por tipo |
| Caixa de esquiva | a caixa, você, a vida de quem apanha | uma linha de ensino na primeira vez de cada ataque | qualquer botão |
| Fala | caixa, nome, facção | escolhas | números de sistema dentro da fala |
| Caderno | abas, página | | página que o jogador ainda não tem motivo para abrir |

O painel do mapa volta inteiro quando o jogador fica três segundos parado, e ao fechar o caderno. Vigilância de 50 para cima não se esconde: perigo fica à vista.

## Como pôr uma coisa nova na tela
1. Pergunte se precisa. Se cabe num balão em cima de alguém, no próprio cenário ou no caderno, não vai para o painel.
2. **Recurso novo** (algo que sobe e desce): um selo em `Painel.selos`, igual ao das vírgulas, que aparece quando o valor muda. Use `Painel.selo(id, peças, le, pinta, fixo)` depois da cena que apresenta o recurso, e avise a frente de design para o desenho.
3. **Ação nova na luta**: entra na fila de ações da direita (`Luta._mais`). Passou de quatro botões, o grupo vira gaveta, como o bolso. Operando novo entra em `linha_op`, que vira gaveta sozinha com mais de quatro opções. A gaveta aberta tem uma linha só dela (`linha_gav`), e a mesa nunca passa de duas linhas de contas: se uma gaveta tem mais do que cabe numa linha, ela ganha abas e mostra um grupo por vez, como o conluio faz com os colegas.
4. **Estado novo de inimigo**: muda a cor do selo de intenção (`dados.memoria.animo`: `raiva`, `medo`) e ele diz em voz alta na hora. Não ganha ícone próprio.
5. **Ganhou, perdeu, aprendeu**: `Principal.aviso(titulo, cor, detalhe, barra)`. Não crie outro sistema de aviso. `barra = [de, para, voltas]` põe no aviso uma barra que enche à vista (é assim que a experiência aparece no fim da luta); subir de nível é um segundo aviso, amarelo, com o que mudou.
6. **Momento grande** (sinal novo, mudança de valor, memória): um cartão de tela cheia em `ui/cartoes.gd`. Um por cena, no máximo.
7. **Página nova no caderno**: escreva a função com `_tit`, `_txt` e `_linha`, e só a liste quando a marca da mecânica existir. A página Grupo é só de gente. Vantagem que o grupo ganha pelo caminho e não é coisa de bolso (dupla, receita, mania, o que vier) entra como um bloco na página Costumes, com `_sec` e uma `_linha` por coisa.
8. **Ajuste novo**: uma linha em `Pausa.rotulo` no formato "nome: valor" e a chave na lista de `Caderno._ajustes`. A página mostra o nome à esquerda e o valor num botão à direita, todos na mesma coluna.
9. **Não diga duas vezes na mesma tela.** Se o canto de baixo já mostra o passo da missão, o aviso leva só o nome dela. Antes de pôr um texto num aviso, veja se ele já não está aparecendo em outro lugar.

## Peças prontas (`jogo/ui/estilo.gd`)
- Cores: `TINTA` (contorno e texto), `TINTA_FRACA` (texto de apoio), `PAPEL` (fundo de caixa), `AVISO` (papel amarelado: dica, intenção, o que fazer), `FOCO` (o que está escolhido), `SOL` (foco do teclado), `CORAL` (ação, custo), `VERDE` (vida, ganho), `PERIGO` (risco). As cores do cenário vêm da paleta da região, nunca daqui.
- `Estilo.caixa(cor, raio, sombra, borda, margem)`: toda caixa do jogo. Sombra dura, contorno de tinta. Sem degradê, sem transparência em caixa de texto.
- `Estilo.rotulo`, `Estilo.rico` (com `*realce*`), `Estilo.botao`.
- Letras: Bowlby One (`Estilo.titulo()`) para nome, letreiro e número grande. Shantell Sans (`Estilo.texto(peso)`) para todo o resto.
- Tamanhos: letreiro 58, título de página 32, fala 27, botão 22 a 25, apoio 19 a 20. Nada abaixo de 17.

## O traço (vale para arte, cenário, efeito e ilustração)
O jogo parece uma impressão barata em poucas cores, recortada e colada.
- **Contorno de tinta em tudo.** A tinta é a cor `tinta` da paleta da região (quase preta, puxada para o azul ou o roxo), nunca preto puro. Traço de 4 numa figura de 100 de altura, pontas e cantos redondos. Caixa de interface: borda de 3 a 5.
- **Cor chapada.** Papel, tinta e as três cores da vez (`cor1`, `cor2`, `cor3`). Sem degradê, sem brilho suave, sem transparência para dar volume. Sombra é uma forma chapada deslocada, da cor da tinta.
- **Fora de registro.** O preenchimento sai uns 3 para a direita e para baixo do contorno (`Arte.fora`). É o que dá cara de impressão; não corrija.
- **Onde a cor some, some em retícula.** Luz, névoa, nevasca e borda de visão são um corte seco com fio de tinta e bolinhas que vão diminuindo, nunca um esfumado (`cena/clarao.gdshader` é o modelo).
- **O grão é um só.** `cena/papel.gdshader` passa por cima da tela inteira. Desenho novo não leva textura própria.
- **Movimento de recorte.** Estica e achata, pula, treme, gira inteiro. Entrada com mola (`TRANS_BACK`, `TRANS_ELASTIC`), saída seca. Nada de borrão de movimento.
- **Um efeito grande por vez.** Tremor de tela, clarão e letreiro não se somam no mesmo instante. Efeito de golpe dura menos de um segundo e não cobre a previsão nem o selo dos inimigos.
- **Ilustração de tela cheia** segue tudo acima, usa a paleta da região da cena e deixa uma área calma para o texto, se houver. Uma por cena.

## Antes de entregar uma tela
Fotografe com `testes/telas.gd` no pior caso, não no caso bonito: `-- cheia` monta quatro contra quatro com o bolso cheio, `-- menus 9` abre o caderno com tinta 12 e todos os sinais, `-- mao`, `-- viola` e `-- gelo clarao lanterna` mostram o que aparece no mapa, `-- acordar` mostra o primeiro quadro de um jogo novo, `-- olho` mostra o olho da Régua com número no cartaz (aberto e vermelho se é você, fechado se você virou outro). Se dois textos se encostam, ou a mesa passa de duas linhas, ainda não está pronto. Tudo tem de funcionar só com teclado, só com mouse e só com controle.

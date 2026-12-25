# Arte e animação

**Pedido do Pedro (25/12/2026):** "quero um jogo divertido pra carai e bom", cheio, com rodadas seguidas de trabalho. A frente de arte e animação foi aberta para o jogo ficar mais bonito, mais vivo e maior em conteúdo de verdade.

Tudo abaixo é [Claude]. O traço é o da seção "O traço" de [`docs/INTERFACE.md`](INTERFACE.md): contorno com a `tinta` da paleta, cor chapada, preenchimento fora de registro, um grão só (o do papel, por cima de tudo).

## Pedir um desenho
Escreva o nome no mapa ou nos dados e siga em frente: desenho que falta aparece como um quadrado rosa e não quebra nada. Mande a lista para a thread de arte, com uma frase sobre o que cada coisa é no mundo.

## Ver um desenho sem abrir o jogo
```
tela vitrine vermelho objetos guiche,senha,cofre            # objetos, na paleta dada
tela vitrine vermelho pessoas "-4:coco+carne:cor2,oito"     # gente que existe, ou valor:roupa+roupa:cor
tela vitrine abaixo fundo abaixo [dentro]                   # fundo de luta de uma região
```
A foto sai em `/tmp/f_vitrine.png`.

## Abaixo de Zero (ato 4)
- **Paletas:** `abaixo` e `abaixo_dentro` (gelo claro, e a `cor2`, que nos outros lugares é a luz, aqui é escura), `vermelho` e `vermelho_dentro`, `penhor_dentro`, `avesso` e `avesso_dentro` (a vila com cada cor trocada pela oposta), `nevasca`.
- **Roupas:** `coco`, `carne`, `perolas`, `pele` (escreva `pele perolas`, nesta ordem, para o colar ficar por cima), `toucaSorvete`, `veu`, `martelinho`, `descalco`, `bandoleira` (de giz).
- **Objetos:** `lanternaEscura`, `posteEscuro` (o halo é sombra), `zeradoGelo` (`v=0..2` muda o bloco), `guiche`, `senha`, `prego`, `carrinhoSorvete`, `cofre` (`aberto`), `pulpito`, `cartasColadas`, `riscoGiz` (em pé; `deitado` atravessa a casa), `cinza`, `buracoGelo`.
- **Fundos de luta:** `abaixo`, `vermelho`, `penhor`, `nevasca`, `avesso`. Em interior, `vermelho`, `avesso` e `abaixo` ganham a sala com janelas.

## Quadros: ilustrações de tela cheia
Para os momentos fortes. A cena escreve `quadro nome`, e a ilustração fica atrás da caixa de fala enquanto as falas seguintes passam; `quadro fim` fecha. É uma ilustração viva: as camadas pintadas andam em velocidades diferentes com uma câmera lenta, a gente em cima é gente do jogo (pisca, respira, usa a roupa e o valor do momento), e pode ter clima (pó, cinza, chuva, folhas, brasa, neve).

- **Regras de uso:** um quadro por cena, no máximo. Sem botão e sem texto próprio: quem fala é a caixa de fala. Não substitui cena jogada: é para o instante em que o jogo para e olha.
- **Composição:** a caixa de fala cobre a tela de y 520 para baixo. Chão em y 350 a 400, pés de gente até y 480, e nada que importe abaixo disso.
- **Dados:** uma linha em `jogo/arte/quadros.gd` (camadas, gente, clima, luzes, câmera). O cabeçalho do arquivo explica cada campo. `luzes` põe um brilho que respira em cima de lampião, abajur ou sol, e treme em cima de fogo. Gente com `"danca": true` balança no compasso.
- **Peso:** cada camada é uma imagem de 3840×2160, e um quadro de quatro camadas ocupa uns 350 MB enquanto está aberto (medido no notebook do Pedro). Por isso o roteiro começa a carregar as camadas em segundo plano até três comandos antes do `quadro` (`Quadros.adiante`), e um quadro sai da memória antes de o seguinte abrir. Deixe pelo menos uma fala entre a cena começar e o `quadro`, e não passe de seis camadas.
- **Pintura:** `ferramentas/quadros.py nome` roda a função `nome()` de `ferramentas/quadros/quadros_*.py` e grava as camadas em `jogo/arte/quadros/nome_N.png`, com 3840×2160. As peças que se repetem (casa, árvore, lousa, mesa de conta, piso, janela) moram em `ferramentas/quadros/pecas.py`. Precisa de `pip install resvg-py pillow`. `-p` junta as camadas numa prévia em `/tmp/q_nome.png`.
- **Ver no jogo:** `tela telas quadro nome [valor] [segundos]` fotografa em `/tmp/f_quadro_nome.png`, com uma fala por cima.
- **Não se ilustra:** o rosto do Infinito e o da Zero. Nos cartazes continua o oito deitado de olhos fechados.

| Quadro | Onde aparece |
|---|---|
| `vilaManha` | prólogo, ao acordar: a primeira casa à direita do nada |
| `mesaSoma` | prólogo, depois da soma: do outro lado da mesa não tem ninguém |
| `abracoVo` | prólogo, o abraço da Vó, nos dois |
| `lagoZero` | ato 4, a primeira vista do lago: o Sobrante, o Dividido e a Madrinha dentro do gelo |
| `cartaLeilao` | ato 4, o último lote: a carta, com o + que virou gatinho no canto |
| `tresBatidas` · `dezoito` | ato 4, o Menos Nove embaixo do assoalho da Vó, de dia e na noite em que ninguém bate |
| `abracoOito` | ato 4, o Oito e o Menos Oito em cima da linha de giz |

## Vida de cenário (`jogo/cena/vida.gd`)
O que se mexe sozinho no mapa, sem ser jogo: não bloqueia, não informa e não pede atenção.
- **Vento:** uma onda lenta atravessa o mapa e as árvores cedem uma depois da outra.
- **Fumaça** nas chaminés das casas que não são velhas nem tortas.
- **Passarinho de papel** em lugar aberto e de dia: cisca, e voa quando você chega perto. Não se pega e não vale nada.
- **O ar da região**, na tabela `Vida.AR`: pólen na vila, folha no pomar, pó na estrada, confete em Desparelha, pétala em Parelha, vaga-lume de noite, cinza abaixo de zero, neve deitada na nevasca, boleto voando no Vermelho, e no avesso o pó sobe. Dentro de casa, só um pó leve.

Região nova ganha ar com uma linha em `Vida.AR`. Árvore plantada por código entra no vento com `set_meta("arvore", true)`.

## Efeitos de golpe (`jogo/luta/efeitos.gd`)
Cada conta que acerta ganha um recorte de papel com a cara do sinal: `+` solta cruzinhas, `−` é um corte que atravessa e derruba lascas, `×` é um xis com dois ecos, `÷` é a barra com os dois pontos se afastando, `√` é o risco do radical e `=` são duas barras que se fecham. Quem do grupo apanha leva a estrela de papel, inimigo que cresce ganha três divisas subindo, e quem zera ganha um anel que fecha.

- Chamar: `Efeitos.golpe(arena, lugar, sinal, cor, tinta)`, `Efeitos.dano(arena, lugar, tinta)`, `Efeitos.cresceu(...)`, `Efeitos.zerou(...)`. A luta já chama nos eventos `operou`, `feriu`, `cresceu` e `zerou`.
- Tudo dura menos de um segundo, entra com mola e sai seco, e se mede por `lugar.alto_()`, para não subir até as etiquetas em cima dos inimigos.
- Efeito novo é um caso a mais no `match` de `Recorte._draw`, feito com `_traco` (linha com contorno) e `_forma` (recorte com a cor fora de registro).
- Para ver todos: `tela telas efeitos` fotografa um por um em `/tmp/f_efeito_N.png`.
- Luta de chefe (`chefe=1`) abre com `Efeitos.chefe`: uma tira de papel rasgado com o nome de quem chegou atravessa o chão, atrás de quem luta, e some em menos de um segundo. `tela telas chefe` fotografa.

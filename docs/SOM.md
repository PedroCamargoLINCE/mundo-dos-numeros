# Música e som

Ninguém que fez esta trilha tem ouvido. Ela foi escrita como partitura, tocada por instrumentos gravados e conferida por medida. O que a medida não alcança está no fim, e é do Pedro.

## Pedir e usar
- Numa cena: `musica lago`, `musica silencio`, `som martelo`. Numa luta: `luta conta chefe=1 musica=conta`. No mapa: `musica vila`.
- Nome que não existe reprova no `tj`. Peça à frente de som e siga sem ele.
- O lugar que muda depois de um acontecimento entra em `Som.MUDA`. A música de luta comum de cada região entra em `Som.BRIGAS`.
- `musica silencio` é o recurso mais forte daqui. Use antes da pior frase, não depois.

## O que o jogo faz sozinho (`jogo/som/maestro.gd`)
| Camada | Quando soa |
|---|---|
| `base` | sempre |
| `melodia` | recua quando alguém fala. Andando muito tempo no mesmo lugar, descansa uma volta em cada três |
| `ritmo` | recua quando você para de andar e, na luta comum, enquanto você pensa. Volta inteiro na esquiva |
| `una` | o assobio, só depois que ela está dentro de você. A marca `unaCalada` apaga |
| `cinco`, `treze`, `quatro` | na luta, cada companheiro de pé toca o dele: viola, tuba, fagote. Caiu, parou |
| `virada` | em chefe, quando o número dele cai pela metade ou a luta passa da quinta rodada |
| `aperto` | na luta, alguém com menos de um terço da vida |
| `perigo` | andando, conforme a vigilância sobe ou alguém corre atrás de você |

E mais: a música volta do compasso onde parou, o caderno aberto a abafa, os efeitos que são notas caem no acorde da hora, a voz de cada número cai na escala da música, e cada lugar tem o seu eco e o seu ar de fundo.

## A vez do inimigo toca junto (`jogo/som/golpes_som.gd`)
Cada coisa jogada na caixa é uma nota do acorde da hora, encaixada no pedacinho de compasso seguinte, então um ataque cheio vira arpejo. Forma nova de bala: diga em `TIMBRE` se é corda, madeira, metal ou boca. O que avisa antes se ouve riscar, e depois descer. Cada sinal também tem som próprio quando a conta acerta (`Som.CONTAS`).

## O som das coisas (`jogo/som/fontes.gd`)
Fogueira, fogão, goteira, poço, abajur, balanço, a Derivada, água e copa de árvore se ouvem de perto, do lado em que estão. Coisa nova que faz barulho: um laço `F_nome` em `ferramentas/musica/efeitos.py` e uma linha em `Fontes.COISAS`. O passo muda com o chão (`Som.CHAO` e `Som.PISO`).

## De quem é cada instrumento e cada tema
Una: assobio, 1 1 2 3 5 8. Vó Nove: nove tempos, de três em três. Fiscal Oito: marcha de fagote. Basílio: trompa com pausas de estadista. Treze: tuba, treze tempos, e o último tropeça. Sete Vidas: canção de cabaré em sete. Dona Vinte e Cinco: cinco vozes que entram uma por vez. Doutor Meia-Meia-Meia: frases de seis compassos. Dividido: a metade dele do bolero do motel, com as pausas do tamanho dela. Inspetora Cem: cem por minuto. Cinco: viola. Treze: tuba. Menos Quatro (camada `quatro`): fagote. Desparelha anda em cinco tempos e sobe pelos ímpares. Parelha anda pelos pares, em espelho. O Crivo usa os primos 2 3 5 7. A cantiga do 91 tem sete notas em treze tempos. O dueto do Cinco com o Trinta e Cinco é cinco contra sete.

A Derivada: cada frase é a diferença entre as notas da anterior, até sobrar uma nota só e depois nenhuma. O irmão do Prefeito: a música dele com os lugares da resposta vazios. A rua do Crivo se juntando (`faltaUm`): nove compassos de onze, noventa e nove tempos, e a melodia nunca chega na última nota. Duzentos e Vinte e Duzentos e Oitenta e Quatro: um começa a frase, o outro termina. Oitenta e Três e Cento e Sessenta e Seis: ele é o dobro dela, e o dobro é a mesma nota uma oitava acima.

As pegadas que aparecem para quem se perde assobiam o tema da Una, uma nota por pé.

O vidro de botões chacoalha a cada passo de quem o carrega, mais alto quanto mais cheio. Com o Treze, não. Menos Quatro: fagote, quatro notas que descem e um relógio. O circo do Menos Oito: a marcha do Fiscal Oito, solta. As três cartas: a terceira frase é quase toda buraco, e o assobio só volta quando a Una volta. O carrinho de sorvete: uma caixinha que escorrega.

Corrida com música própria: `Som.CORRIDAS`. A da queda vira aos 18 segundos, junto com a passagem do zero.

## Fazer
```
python3 ferramentas/musica/tocar.py -e a2_parelha   # confere a partitura de um ato: um segundo
python3 ferramentas/musica/tocar.py -m motel        # toca e mede, sem gravar
python3 ferramentas/musica/tocar.py motel           # grava no jogo
python3 ferramentas/musica/tocar.py -o /tmp motel   # a mistura inteira, para ouvir
python3 ferramentas/musica/efeitos.py porta vila    # um efeito, ou o ar de um lugar
python3 ferramentas/som.py                          # os efeitos de ruído e pancada
```
As peças ficam em `ferramentas/musica/pecas/`, um arquivo por ato. A escrita é por grau da escala, explicada no começo de `partitura.py`. O que é preciso instalar está em `ferramentas/preparar.sh`. Depois de gravar: `godot --headless --path jogo --import`.

## Licença
Som de fora só entra se der para distribuir numa página pública: MIT, CC0 ou domínio público, com origem e arquivo anotados em `docs/CREDITOS-SOM.txt`. Sem licença escrita, não entra: refaça por síntese.

Para ouvir ou medir o jogo de verdade, com fala, passo e música juntos: `grava torre 40` deixa o som em `/tmp/som_torre.wav`. O conjunto deve ficar perto de -20 LUFS, com pico abaixo de -1.

## O que a medida confere
Choque de notas entre vozes, nota fora do alcance do instrumento, repetição, volume (andando perto de -19 LUFS, luta perto de -15), pico, quanto a melodia fica acima do resto, equilíbrio entre grave e agudo, soma em mono, emenda do laço e quanto do som está na escala.

## O que só o ouvido confere
Se a melodia gruda. Se é engraçada na hora certa. Se enjoa na décima volta. Se um instrumento gravado soa falso. Se a tristeza é tristeza ou é só lento.

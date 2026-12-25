# Como escrever o jogo

O conteúdo mora em `jogo/dados/`. Mapas e cenas são texto simples. Erros de escrita aparecem em `godot --headless --path . -s testes/rodar.gd` com arquivo e linha.

## Cenas (`dados/cenas/*.txt`)
```
# comentário
cena seuSete
  Seu Sete: Bom dia, {valor}. Dormiu *torto*?
  > Uma linha de narração começa com >.
  se missao.fila e nao somou
    Seu Sete: A fila andou.
  senao se virgulas >= 10
    Seu Sete: Pagou, passou.
  senao
    Seu Sete: Volta amanhã.
  escolha Seu Sete: Quer ajudar?
    - Quero
      missao fila comeco
    - [se vestigio.3 > 0] Já trouxe
      vestigio 3 -1
      missao fila feita
  rodizio
    - Seu Sete: Na primeira conversa.
    - Seu Sete: Na segunda. Depois volta à primeira.
```
O recuo diz o que está dentro do quê. `*palavra*` sai colorida. `{valor}` vira o seu nome atual, e `{qualquer coisa}` das condições também funciona. `eu:` fala como o protagonista. `escolha : texto` pergunta sem ninguém falando. Depois da primeira soma, `Una:` aparece na caixa escura, como voz de dentro. Leia `docs/TOM.md` antes de escrever: o teste reprova narrador que xinga e cena com mais de duas falas com palavrão. Quem fala precisa existir em `dados/gente.gd`.

### Condições
`e`, `ou`, `nao`, `=`, `!=`, `<`, `>`, contas e parênteses. Palavras: `valor par impar primo quadrado negativo partido virgulas vigilancia nivel zerados igualados contas memorias venceu igualou`, `missao.x` (texto do passo), `item.x`, `vestigio.7`, `tem.cinco`, `memoria.x`, `sinal.mais/menos/vezes/dividir/potencia/raiz`, `visto.cena` (quantas vezes rodou) e qualquer marca criada com `marca`. Da mão esquerda: `afanados`, `devolvidos`, `deixados`, `maoSolta` e `afanou.SeuSete` (o nome da pessoa sem espaços; 1 se a mão tirou, 2 se você devolveu). Da viola do Cinco: `violaSolta`, `violas` (estalos), `chapeu` (vírgulas ganhas tocando) e `ouviu.SeuSete`. Do ato 4: `nogrupo.cinco` (está entre os quatro que andam, e não só no caderno), `devendo`, `unaMente` (você negativo em Abaixo de Zero: a Una diz tudo ao contrário), e nos textos e argumentos `{lanceTudo}`, `{aConta}`, `{devendo}`.

### Comandos
| Comando | Faz |
|---|---|
| `marca nome [n]` | guarda uma lembrança do jogo, 1 se não disser quanto |
| `missao id passo` | põe a missão nesse passo; `feita` paga o prêmio |
| `vestigio 7 [n]` · `item id [n]` · `virgulas n` · `xp n` | dá, ou tira se for negativo |
| `aprende ×` · `podeigualar` · `podeconluio` | libera um sinal |
| `entra id` · `sai id` · `descansa id` · `frente id` | mexe no grupo. `descansa` manda para a reserva, `frente` traz de volta (se já são quatro, o último descansa) |
| `valor 5 [base]` | muda quem você é |
| `luta bicho bicho@valor [chefe=1] [musica=x] [fuga=nao] [perder=pode] [juros=2]` | luta; depois use `venceu` e `igualou`. Quem perde sai da cena. O valor aceita `{palavra}`: `luta conta@{aConta}` |
| `memoria id` | mostra uma memória da Una |
| `vai mapa marca:lado` | leva a outro mapa |
| `anda Nome dx dy` · `anda Nome some` · `olha Nome c/b/e/d` | mexe com quem está no mapa |
| `anda eu dx dy` · `camera dx dy [segundos]` · `danca sim/nao` | leva você, desvia a câmera (0 0 volta), põe todo mundo para dançar |
| `abre mapa:símbolo` | abre porta trancada ou portão |
| `musica x` (`musica lugar` volta para a do mapa) · `som x` · `espera 0.5` · `efeito tremor` | clima. Efeitos: tremor, soma, derivar; `conferir` atualiza quem aparece no mapa |
| `quadro nome` · `quadro fim` | abre uma ilustração de tela cheia atrás da caixa de fala, e fecha. As falas seguintes passam por cima dela. Fecha sozinha no fim da cena, e antes de luta, viagem ou mesa. Os nomes estão em `arte/quadros.gd` (veja `docs/ARTE.md`) |
| `corrida fuga` · `corrida queda` · `corrida lago` | a cena de ação (`nucleo/corrida.gd`). `fuga` é a cama em Parelha (ondas em `Bichos.FUGA`). `queda` é o buraco do Pátio, visto de cima, sem ninguém atrás (`cena/queda.gd`). `lago` é o carrinho de sorvete no gelo, que escorrega ao trocar de faixa (ondas em `Bichos.LAGO`) |
| `espelho` | põe o reflexo de volta onde começou |
| `viola [raio] [tiques]` | o Cinco toca na casa da sua frente (ou atrás, se a da frente estiver ocupada); quem está até `raio` casas vira para ouvir. A música segue depois da cena e acaba sozinha (`docs/MECANICAS.md`) |
| `jeito símbolo` | quem sabe mexe agora na coisa do mapa que tem `jeito=` (a Meia na fresta, o Treze na pilha) |
| `risca id` · `batente "no poste"` | risca alguém no batente na hora (mesmo sem nível sobrando) · faz a noite de medir, se houver risco para gastar (veja `docs/PROGRESSAO.md`) |
| `vale` | a caixa de correio que manda dinheiro para a Vó. Marcas: `receitas` (quantas cartas chegaram), `vale` (envelope a caminho), `semCorreio` (a história põe onde carta não chega) |
| `vigia n` · `cura` · `mesa` · `salva` · `cena outra` · `fim` | o que o nome diz |

## Mapas (`dados/mapas/*.txt`)
```
mapa vila
nome Vila da Unidade
regiao vila          cores, em cena/paletas.gd
musica vila
dentro               só para interiores
abrigo               quem cair em luta volta para a entrada deste mapa
base .               chão debaixo das coisas
entrar acordar       cena que roda sempre ao entrar
chapas chapas1       cena que roda quando você e o reflexo pisam nas duas chapas
noite noiteParelha   com essa condição, usa a paleta `<regiao>_noite`
clarao               nevasca: tudo branco, menos em volta de quem tem escuro=<raio> e de você com a lanternaEscura
tapete 3 3 5 2 cor1  x y largura altura cor, em casas
lotes 1 2 10 10      x y largura altura: a placa de cada lote vazio mostra o número dele
juros 2              toda luta deste mapa cobra juros a cada rodada (a linha `luta` pode dizer outro)
clima tique          o lugar também briga: tique, vento, lampada, holofote, fio ou gelo (nucleo/clima.gd)
refugio s:c          onde quem cai em luta volta
patio 6 6 2 3 2+3    canto x y da casa 1 e a ordem das chamadas (veja O Pátio)
grade
^^^^^
^.a.^
^^s^^
coisas
a npc "Seu Sete" cena=seuSete se="!somou"
s porta casa b:c trilha
```
### Chão
`.` papel · `,` mato · `*` flor · `"` plantação · `:` trilha · `;` calçada · `=` tábuas · `_` piso · `^` árvore · `%` pedra · `#` muro · `~` água · `|` cerca · `!` parede · `@` armário · `&` balcão (dá para conversar por cima) · `/` poste · `)` banco · `(` vaso · `>` caixote · `$` vidro de espelho · `-` gelo (quem pisa escorrega até bater ou sair; veja `docs/MECANICAS.md`) · espaço é vazio. Letras e algarismos são as coisas, listadas embaixo.

### O Pátio (`nucleo/patio.gd`)
Um chão de 10×10 com números de 1 a 100. `patio x y chamadas…` diz onde fica a casa 1 e que primos são chamados, em ordem: `2 3 2+5` chama o 2, depois o 3, depois o 2 e o 5 juntos. Quando um primo é chamado, os múltiplos dele acendem e caem (o próprio primo fica). `passo 3.3` são os segundos entre chamadas, `mudo` tira a luz e deixa só a voz, `segura 1` é uma casa que nunca cai, `patioFim cena` faz a lista acabar e chama a cena. `crivo 2+3` põe a mesma regra nas lutas do mapa: no fim de cada rodada, quem for múltiplo do primo chamado perde vida, dos dois lados. A marca `patioParado` pausa tudo.

### Coisas
| Tipo | Escreve assim |
|---|---|
| `casa 5x4 cor1 placa=PÃO [velha=1] [torta=7]` | `torta` inclina a casa; o símbolo marca o canto de cima; ponha a porta na última linha |
| `porta mapa marca:lado [trilha/saida] [trancada=cena]` | `s:c` quer dizer "uma casa acima do s de lá" |
| `npc Nome cena=x [dir=e] [parado=1]` | |
| `loja Nome vende=pao,cafe [fiado=cena]` · `mesa` · `cama [preco=5] [batente="no poste"] [cena=x]` | Com `cena=`, a cena roda antes de dormir; se ela puser a marca `naoDorme`, ninguém dorme desta vez (a cena pode cobrar, recusar ou contar a noite ela mesma) |
| `objeto desenho cena=x [ligado="cond"]` · `placa cena=x` · `cartaz texto="…"` | desenhos em `cena/arte.gd`; `ligado` acende (lanterna) |
| `item desenho vestigio=3` ou `item=pao` ou `virgulas=5` ou `memoria=x` | some depois de pego |
| `portao par [solto="cond"] [fechado="cond"]` | `impar primo quadrado inteiro negativo partido m3 =7 >5 <5`; `solto` deixa todo mundo passar, `fechado` não deixa ninguém |
| `goteira 2` | dá um vestígio de 2 a quem não tem nenhum; ocupa a casa, não ponha na frente de porta |
| `reflexo` · `chapa` | onde começa a Una do outro lado do vidro · chapa de pisar (duas por sala) |
| `gatilho cena=x` · `marca` | roda ao pisar · ponto de chegada |
| `bicho resto@2 resto@1 [manso=1] [raio=3]` | passeia e persegue; todos os nomes entram na mesma luta. `corre=1` acha o caminho até você e corre (perseguição) |

Qualquer coisa aceita `se="condição"` e `chao=:`. `jeito=meia` ou `jeito=treze` faz da coisa algo em que só essa pessoa mexe (visuais `fresta` e `pilhaBamba`; o que ela guarda vai em `virgulas=`, `vestigio=`, `item=`, `texto=`, `abre=`, `cena=`; `some=1` tira do caminho; `antes=` troca a frase de quem ainda não tem a pessoa). `toca=1` numa pessoa faz dela um músico de rua: sobem números dela, e quem está até oito casas já aparece virado para ouvir. Num mapa com `clarao`, `escuro=3` faz a coisa abrir uma sombra de três casas em volta dela, parada ou andando. `caixote=<número>` faz da coisa um caixote de empurrar, `balanca=<regra de portão>` com `abre=<porta>` uma balança que destranca a porta com o caixote certo em cima, e `arruma=1` o que põe os caixotes da sala de volta (docs/MECANICAS.md). `procurado=1` (visual `procurado`) é o cartaz que mostra o número que a Régua procura agora; nas falas, `{procurado}` diz quem é.

### Emendas: mexer num mapa a partir de outro arquivo
Uma frente que só quer pôr gente num mapa da história não precisa tocar na grade dele. Em qualquer arquivo de mapa, depois dos mapas, escreva blocos `em`:
```
em desparelha
+unzinho 25 26 npc Unzinho cena=ladoZerinho dir=e se=derivou   # coisa a mais: +nome x y tipo …
k cena=ladoUnzinho                                              # troca um detalhe de quem já está lá
```
`+nome` vale só naquele mapa e a casa tem de estar vazia; não serve para `casa`, `reflexo` nem `chapa`. Com `chao=,` a coisa nova troca o chão da casa onde fica, e é assim que se abre uma passagem na beira de um mapa (`+capela 2 20 porta capelaFora N:b trilha chao=,`); a porta de volta aponta para um símbolo que já existe na grade de lá. A troca aceita qualquer `chave=valor` (cena, `trancada`, `se`…). Para acrescentar conversa a alguém, troque a cena por uma que chama a original e continua: `cena original` na primeira linha, e o `fim` de dentro dela só encerra a de dentro. Os testes (`tj`) conferem mapa, símbolo, casa livre e alcance. O robô vai até uma coisa dessas pelo nome inteiro: `r.ir("+unzinho")`.

## O resto
O que cada pessoa leva no bolso, para a mão esquerda, fica em `bolsos.gd`, quem tem o que dizer depois de ouvir a viola do Cinco fica em `plateia.gd` (nome → cena), e as regras das duas em `docs/MECANICAS.md`. Gente e heróis em `gente.gd` (`chama` é o nome que aparece quando a mesma pessoa tem duas roupas), inimigos em `bichos.gd`, missões em `missoes.gd`, itens em `itens.gd`, memórias da Una em `memorias.gd`. Músicas em `ferramentas/musicas.py`; depois de mexer, `python3 ferramentas/som.py nome`.

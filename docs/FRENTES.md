# Frentes de trabalho

**Pedido do Pedro (25/12/2026):** "separe frentes de ataque: um para o design e interface, um para mecanicas de jogo, um para jogabilidade, um para progressao, um para combate, vamos lateralizar tudo para deixar o jogo mais 'cheio'. uma parte bem importante eh nao deixar a interface carregada demais pelo jogo estar cheio, alem de implementar novas mecanicas cuidadosamente, com um storytelling. um jogo, acao, interação nova deve vir introduzida pela experiência de um jeito que nem outros jogos de videogame muito bons fazem!"

Este arquivo é o mapa para quem trabalha em paralelo. Todas as frentes, a história também, trabalham em ramos próprios e trazem as mudanças por pull request. **Cada frente põe o próprio pull request na fila, e a fila junta quando os testes passam** (veja "A fila"; o Pedro autorizou juntar sozinho em 25/12/2026). Vale só para este repositório. Ele vê o resultado nas versões jogáveis.

## As frentes
| Frente | Cuida de | Mexe principalmente em |
|---|---|---|
| História e atos | Os atos novos, do desenho à versão; o livro do mundo | `docs/`, `jogo/dados/cenas/N_*.txt`, `jogo/dados/mapas/N_*.txt` |
| Design e interface | Como o jogo se parece e como a tela fala com quem joga | `jogo/ui/`, `jogo/cena/arte.gd`, `paletas.gd`, `pessoa.gd`, o desenho da tela de luta |
| Mecânicas de jogo | Sistemas novos do mundo, fora da luta | `jogo/nucleo/` (um arquivo novo por mecânica), ganchos em `mundo.gd` e `cena/palco.gd` |
| Jogabilidade | Como é andar, mexer, aprender, errar e tentar de novo | `cena/palco.gd` (andar, câmera), entradas, primeiros minutos de cada coisa |
| Progressão | Níveis, itens, lojas, recompensas, o que muda em você ao longo do jogo | `nucleo/estado.gd`, `dados/itens.gd`, o caderno |
| Combate | Regras da luta, inimigos, ataques em tempo real, equilíbrio | `nucleo/batalha.gd`, `nucleo/golpes.gd`, `jogo/luta/`, `dados/bichos.gd` |
| Conteúdo paralelo | Missões paralelas, segredos, gente e lugares fora do caminho | `dados/cenas/lado_*.txt`, `dados/mapas/lado_*.txt` (com blocos `em mapa`), `dados/missoes.gd`, `dados/gente.gd`, `testes/lados.gd`; o que existe está em `docs/PARALELO.md` |
| Arte e animação | Personagens, inimigos, cenários, fundos de luta, vida de cenário, efeitos de golpe e as ilustrações de tela cheia (quadros). Segue o traço que o design dita em `docs/INTERFACE.md` | `jogo/arte/`, `cena/vida.gd`, `luta/efeitos.gd`, e o fim de cada bloco de `cena/arte.gd`, `cena/paletas.gd` e `luta/cenario.gd`. Guia em `docs/ARTE.md` |
| Música e som | Trilha de cada lugar e momento, temas de gente e chefe, música que reage, o ar de cada lugar, efeitos. Guia em `docs/SOM.md`. Precisa de música ou som novo? Ponha o nome na cena e avise a frente | `ferramentas/musica/`, `ferramentas/som.py`, `jogo/som/` |
| Testes e estabilidade | A `main` jogável do começo ao fim, checagens nos pull requests, o programa de Windows | `jogo/testes/`, `.github/`, `ferramentas/exportar.sh` |

Quando duas frentes precisam do mesmo arquivo, quem não é o dono faz a mudança menor possível e avisa a outra.

## Para começar numa máquina limpa
```
ferramentas/preparar.sh                      # baixa a Godot 4.7.2 e importa o projeto
export PATH="$PWD/ferramentas/bin:$HOME/.local/bin:$PATH"
tj                                           # regras, mapas, cenas e a história inteira, sem tela (três partidas)
N=_1 tj -- semente=1                         # uma partida só; rode as três ao mesmo tempo com N diferente
jg patio /tmp/t_patio                        # o robô joga um trecho pela interface de verdade e guarda os estados
jgtudo                                       # todos os trechos, quatro por vez (uns três minutos: em segundo plano)
ms                                           # a trilha: arquivos, camadas e a música reagindo ao jogo
eq -- "4 torre"                              # dificuldade das lutas de um trecho
FPS=60 gd memoria                           # todos os lugares duas vezes: quanto fica na memória
gd esquiva                                   # cada ataque em tempo real, medido
tela telas mapa vila 8:b                     # fotografa em /tmp/f_*.png (casos em jogo/testes/telas.gd)
tela telas estados /tmp/t_patio/*.json       # fotografa os estados que o jg guardou
folha /tmp/folha.png 3 640 mapa_vila …       # junta fotos numa folha só
```
Os trechos do robô estão em `jogo/testes/percurso.gd`. `ferramentas/preparar.sh exportar` baixa também os modelos para gerar o programa de Windows.

## Antes de abrir um pull request
1. `tj` sem nenhuma conferência errada. Ele confere mapas, cenas, tom das falas e joga a história inteira três vezes.
2. Se mexeu em algo que se vê ou se toca, `jg` nos trechos que passam por ali e uma foto (`tela`) olhada de verdade.
3. Se mexeu em luta, `eq` no trecho: jogador distraído perde de 5% a 30% da vida nas lutas comuns e de 15% a 40% nos chefes.
4. Jogo salvo antigo continua abrindo. Campo novo em `nucleo/estado.gd` precisa ter valor padrão e entrar em `CAMPOS`. Não mude o nome de mapa, marca, missão ou cena que já saiu numa versão; se for inevitável, trate em `Mundo.acertar()`.
5. Uma linha em `docs/DECISIONS.md` para cada decisão que outra frente precisaria saber, e `docs/ROTEIRO.md` em dia se você criou comando, campo de mapa ou tipo de coisa.
6. Traga a `main` para o seu ramo com `git merge` e rode o `tj` de novo antes de juntar. Os dicionários de `jogo/dados/*.gd` juntam sozinhos as linhas dos dois lados (veja `.gitattributes`).

## O que roda sozinho em cada pull request
O GitHub confere tudo em uns cinco minutos (`.github/workflows/testes.yml`): as regras e a história inteira em três partidas, os jogos salvos de todas as versões lançadas (`antigos`), o robô jogando todos os trechos pela tela, e o programa de Windows gerado e aberto num Windows de verdade, numa tela de 1366x768. Erro de script no registro reprova, mesmo que o robô tenha chegado ao fim. O programa de cada pull request fica sete dias para baixar na página da checagem, em "Artifacts". Trecho novo em `percurso.gd` entra na conferência sozinho.

## A fila: como entrar na main
**Ninguém junta à mão nem envia direto para a `main`.** Quando o pull request estiver pronto, ponha a etiqueta `fila` nele e siga para a próxima coisa:
```
gh api -X POST repos/PedroCamargoLINCE/mundo-dos-numeros/issues/NUMERO/labels -f 'labels[]=fila'
```
A fila (`.github/workflows/fila.yml`) pega todos os que estão esperando, põe um sobre o outro em cima da `main` de agora, confere o conjunto uma vez e envia. Você não precisa esperar a sua checagem terminar, nem trazer a `main` de novo porque outra frente entrou antes: a fila faz a junção com as regras do `.gitattributes`, que o botão do GitHub ignora.

- **Entrou:** o pull request aparece como juntado.
- **Saiu da fila:** a etiqueta some e um comentário diz o motivo. Se for conflito, ele lista os arquivos: rode `ferramentas/bin/junta`, resolva, envie e ponha a etiqueta de novo. Se forem os testes, o comentário traz o endereço da falha.
- **O conjunto falhou:** a fila vai tentando pela metade. Quem está bom entra, e só sai quem falha sozinho. Etiqueta em pull request com checagem vermelha faz os outros esperarem mais uma volta.
- **Um depende do outro:** ponha a etiqueta no segundo depois que o primeiro entrar.
- **Enviou mais depois da etiqueta:** a fila leva o que viu quando montou o conjunto. O pull request continua aberto com o resto e entra na vez seguinte.
- **Mudou `.github/workflows`:** a fila não tem permissão para isso. Peça à frente de testes.
- **Não aconteceu nada:** pull request em conflito com a `main` não chama a fila. Rode `ferramentas/bin/junta` e ponha a etiqueta de novo.

Conserto urgente de `main` quebrada também vai pela fila: fale com a frente de testes, que segura os outros.

## Lançar uma versão
Quando o número em `jogo/project.godot` muda na `main` e tudo passa, a versão sai sozinha em Releases, que é uma página aberta (o Pedro autorizou em 25/12/2026). Junto com o número vão a nota em `docs/VERSOES.md` e, depois de sair, o jogo salvo dela: `godot --headless --path jogo -s testes/guardar_salvos.gd -- "$PWD/jogo/testes/salvos/X.Y.Z.jsonl"`.

## Como não pisar no pé dos outros
- **Arquivo novo ganha de arquivo dividido.** Mapas e cenas são lidos de todos os `.txt` das pastas: crie `dados/cenas/x_suafrente_assunto.txt` em vez de acrescentar no fim do arquivo de um ato. Mecânica nova vai num arquivo próprio em `nucleo/` (como `patio.gd` e `corrida.gd`), e `mundo.gd` e `palco.gd` ganham só o gancho.
- **Uma entrada por linha** nos dicionários de `dados/`. É isso que deixa a junção automática funcionar.
- **Nomes únicos.** Cena, mapa, missão, passo da missão `una`, item, bicho e pessoa não podem repetir nome no jogo inteiro. O `tj` acusa.
- **A história manda no texto dos atos.** Fala nova em personagem que já existe segue a voz dele em `docs/TOM.md`. Quem é do Pedro e quem foi inventado está em `docs/MUNDO.md`, e os segredos marcados "não contar antes" não aparecem antes da hora.
- **Commits pequenos, pull requests pequenos.** Um pull request por assunto entra mais rápido e briga menos.

## Coisa nova entra pela experiência
Vale para toda frente. Uma mecânica, ação ou interação nova:
1. **Aparece primeiro num lugar seguro**, onde não dá para perder, e de preferência o mundo mostra antes de você fazer: alguém faz na sua frente, ou o único caminho obriga.
2. **Vem com um motivo do mundo.** Quem usa isso aqui, por que é proibido, perigoso ou ridículo. Se não tem história para contar, ainda não está pronta.
3. **Cresce em quatro tempos:** sozinha e fácil; sozinha e exigindo; com uma virada que quebra o que você achava; misturada com algo que você já sabia.
4. **Ninguém explica.** No máximo uma fala, na voz de quem fala, e nunca uma regra de aritmética (regra 1 do `docs/TOM.md`). Caixa de tutorial é o último recurso.
5. **Tem prova.** Um teste mostra que dá para resolver, e o robô passa por ela.

Exemplos que já estão no jogo: o Pátio (a primeira noite só pede três lanternas e mostra que a casa 91 cai com o 7; a segunda tira a luz; a terceira junta tudo com alguém correndo atrás) e o `=` (a Vó ensina, o fiscal da ponte é a primeira vez, e é uma cena).

## Tela cheia de jogo, não de botão
As regras completas, o que cada tela pode ter e as peças prontas estão em [`docs/INTERFACE.md`](INTERFACE.md). O resumo:
- Andando: o cartão de quem você é, o recado da missão e mais nada fixo. Aviso novo aparece, diz e some.
- Sistema novo não ganha medidor permanente. Mostra só quando importa, de preferência no mundo (na cara de alguém, no chão, numa placa) e não no canto da tela.
- Na luta: uma linha de "com quanto", uma de sinais, uma de "o resto" com no máximo quatro botões. Lista que não cabe vira gaveta (conluio, vestígios e bolso já são).
- O que a tela pode dizer com forma e cor não precisa de palavra. O que precisa de palavra cabe numa linha.

## O que a história vai mexer agora
O ato 4, Abaixo de Zero, está desenhado em `docs/atos/4_abaixo.md`. Ele vai acrescentar, sempre em arquivos novos mais um gancho:
- no mundo: gelo que escorrega, nevasca que só se atravessa com lanterna escura, uma queda e um lago que quebra (cenas de ação), dívida no lugar da vigilância enquanto se está lá embaixo;
- na luta: juros no fim da rodada, a baixa do Menos Quatro, uns dez inimigos e ataques;
- nos dados: entradas do ato em `gente.gd`, `bichos.gd`, `itens.gd`, `missoes.gd`, `memorias.gd`, paletas, objetos e fundos de luta.
`docs/STATUS.md` diz em que ponto isso está, e a seção "Pedidos às frentes" de `docs/atos/4_abaixo.md` diz o que foi combinado com cada uma.

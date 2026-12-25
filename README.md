# O Crime de Somar

Um RPG num mundo habitado por números, divididos em facções, onde toda operação é crime. É um programa de Windows, feito na [Godot](https://godotengine.org/) 4.7.2.

Nasceu da ideia [REP-0025, Mundo fantástico dos números](https://github.com/PedroCamargoLINCE/maGbRAIN/blob/main/ideas/REP-0025-mundo-numeros/IDEA.md), de Pedro ([@PedroCamargoLINCE](https://github.com/PedroCamargoLINCE)), registrada no maGbRAIN. O jogo é construído em etapas com Claude Code.

## Jogar
Baixe o `.zip` da versão mais nova em [Releases](https://github.com/PedroCamargoLINCE/mundo-dos-numeros/releases), extraia e abra `O Crime de Somar.exe`. Não instala nada e não usa internet. O Windows pode avisar que não conhece o programa: clique em "Mais informações" e em "Executar assim mesmo".

Setas ou WASD andam, Z ou Enter confirma, X volta, C abre o caderno, Shift corre, F11 põe em tela cheia. Mouse e controle também funcionam.

## Abrir o projeto
Abra a pasta `jogo/` na Godot 4.7.2 e aperte F5. Mapas, falas e cenas são arquivos de texto em `jogo/dados/`, e o jeito de escrever está em [`docs/ROTEIRO.md`](docs/ROTEIRO.md).

## Onde está cada coisa
| Pasta | O que tem |
|---|---|
| [`docs/MUNDO.md`](docs/MUNDO.md) | O livro do mundo, dizendo o que é do Pedro e o que foi inventado para o jogo |
| [`docs/PLANO.md`](docs/PLANO.md) | Regras, etapas e como retomar |
| [`docs/STATUS.md`](docs/STATUS.md) | Onde o trabalho está agora |
| [`docs/DECISIONS.md`](docs/DECISIONS.md) | Decisões e motivos |
| [`docs/ROTEIRO.md`](docs/ROTEIRO.md) | Como escrever mapas, cenas, missões e inimigos |
| [`jogo/dados/`](jogo/dados/) | O conteúdo: mapas, cenas, gente, bichos, itens |
| [`jogo/nucleo/`](jogo/nucleo/) | As regras, sem tela: números, luta, mundo, cenas |
| [`jogo/cena/`](jogo/cena/), [`ui/`](jogo/ui/), [`luta/`](jogo/luta/), [`som/`](jogo/som/) | O que se vê e se ouve |
| [`jogo/testes/`](jogo/testes/) | Testes e o robô que joga a história inteira |
| [`ferramentas/`](ferramentas/) | Gera a música, os efeitos e o programa |

## Licenças
Código sob [Apache 2.0](LICENSE). Fontes Bowlby One e Shantell Sans sob a SIL Open Font License, com as licenças em `jogo/fontes/`. A Godot é distribuída sob a licença MIT.

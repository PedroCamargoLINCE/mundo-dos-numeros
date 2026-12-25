# O Crime de Somar

Um RPG de navegador num mundo habitado por números, divididos em facções, onde toda operação é crime.

Nasceu da ideia [REP-0025, Mundo fantástico dos números](https://github.com/PedroCamargoLINCE/maGbRAIN/blob/main/ideas/REP-0025-mundo-numeros/IDEA.md), de Pedro ([@PedroCamargoLINCE](https://github.com/PedroCamargoLINCE)), registrada no maGbRAIN. O jogo é construído em etapas com Claude Code.

## Jogar aqui
```
python3 -m http.server -d app 8000
```
e abra http://localhost:8000. Não tem instalação, servidor, conta nem biblioteca externa. O jogo salva no próprio navegador.

## Onde está cada coisa
| Pasta | O que tem |
|---|---|
| [`docs/MUNDO.md`](docs/MUNDO.md) | O livro do mundo, dizendo o que é do Pedro e o que foi inventado para o jogo |
| [`docs/PLANO.md`](docs/PLANO.md) | Regras, etapas e como retomar |
| [`docs/STATUS.md`](docs/STATUS.md) | Onde o trabalho está agora |
| [`docs/DECISIONS.md`](docs/DECISIONS.md) | Decisões e motivos |
| [`app/`](app/) | O jogo |
| [`testes/`](testes/) | Testes (`node --test testes/*.test.mjs`) |

## Licenças
Código sob [Apache 2.0](LICENSE). Fontes Bowlby One e Shantell Sans sob a SIL Open Font License, com as licenças em `app/fontes/`.

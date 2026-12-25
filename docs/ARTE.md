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

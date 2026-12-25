# Mecânicas do mundo

O que se faz fora da luta, além de andar e conversar. Tudo aqui é [Claude], da frente de mecânicas, e segue as regras de `docs/FRENTES.md`: cada coisa nova entra pela experiência, com motivo do mundo, sem caixa de tutorial e sem medidor fixo na tela. Cada mecânica mora num arquivo próprio de `jogo/nucleo/` e tem prova em `jogo/testes/`.

## A mão esquerda (`nucleo/mao.gd`, `dados/bolsos.gd`, `cena/mao_no.gd`)
**A ideia.** Depois da soma, a mão esquerda é da Una. O prólogo já dizia isso ("a esquerda, que era dela, está segurando a direita"). Então são dois botões e duas pessoas: **Z é você**, que fala e pede licença; **X é ela**, que faz o que você não mandou. No mapa o X não servia para nada. Agora serve para o crime.

**O que ela faz.** Afana o bolso de quem não está olhando. O que ela tirou, você pode devolver, com o mesmo X. De criança ela não tira. No bolso de um zerado ela deixa uma vírgula, para a volta.

**A regra, que ninguém explica.** Cada pessoa enxerga um leque de três casas para o lado em que está virada. Se a vítima ou qualquer outra pessoa (ou um fiscal de ronda, a quatro casas) estiver vendo você, a mão não vai: aparece um olho em cima de quem viu. Quem conversa com você vira para você, e fica virado. Daí sai o jogo: chegar por trás, dar a volta no balcão, falar com a testemunha de um lado para ela virar o rosto e ir pelo outro. Não tem dado, não tem azar e não tem castigo por tentar. Cada bolso se abre uma vez.

**O preço.** Cada bolso sobe a vigilância em 2. Devolver baixa 3. O jogo conta `afanados`, `devolvidos` e `deixados`, e cada pessoa fica marcada (`afanou.SeuSete` vale 1 se ela tirou, 2 se você devolveu). As cenas podem usar tudo isso nas condições. Depois que a Una começa a falar (marca `unaVoz`, fim do ato 1), ela comenta o próprio serviço de vez em quando.

**Como se aprende.**
1. *O mundo mostra antes.* No abraço da Vó, no fim de `voNoveSoma`, a mão tira o cachimbo do avental sem você mandar. A Vó diz de quem é a mão e pede o cachimbo de volta.
2. *Sozinha e fácil.* A primeira vez que você aperta X é para **devolver**, na frente da Vó, sem como errar. Ela responde com a única dica do jogo, na voz dela: "De fiscal pode tirar à vontade. Pelas costas, que de frente eles contam os dedos da gente."
3. *Sozinha e exigindo.* Na ponte, o Fiscal Oito está de costas para quem chega da vila. Dá para passar a mão antes da luta. Na praça, o Um do Correio também está de costas para a rua de cima.
4. *A virada.* A Dona Quatro está de costas, mas o Seu Sete, da fila, está olhando. É preciso tirar os olhos dele de lá. Na padaria, o caixa só se alcança dando a volta no balcão.
5. *Misturada.* Vem com as próximas: a viola do Cinco vira o rosto de todo mundo de uma vez.

**Na tela.** Nada fixo. Ao lado de quem está ao alcance aparece um selo pequeno: a luva quando dá, a luva de palma para cima quando é para devolver, um olho em cima de quem está vendo. Nas três primeiras vezes o selo traz a tecla. Antes do abraço da Vó (marca `maoSolta`) nada disso existe. Quem olha para o fundo do mapa aparece de costas, sem olhos, para dar para ler quem está virado para onde.

**Pista plantada.** Na mochila do Um do Correio há um canhoto de carta registrada (item `canhoto`, marca `temCanhoto`). A mão fecha antes de você ler e guarda no bolso de trás. A história paga no ato 4.

**Para escrever um bolso.** Uma linha em `dados/bolsos.gd`, pelo nome da pessoa em `gente.gd`: o que leva (`virgulas`, `item` ou `vestigio`), o texto do narrador e o texto de devolver, ou uma cena no lugar. Quem não tem linha leva uns trocados. O narrador conta o que a mão fez; a mão nunca fala. O melhor bolso diz alguma coisa sobre o dono que ele não diria.

## Na fila
- **Gelo e clarão**, pedidos pela história para o ato 4 (`docs/atos/4_abaixo.md`).
- **A viola do Cinco** fora da luta: quem ouve vira para a música.
- **A Meia em frestas** e **o Treze derrubando coisa**.
- **Caixotes numerados**: empurrou um contra o outro, somou.
- **Procurado pelo número**: o cartaz procura um valor, e você pode deixar de ser ele.
- **Par ou ímpar** nos bares.

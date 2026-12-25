# Progressão

Como o jogador e o grupo crescem. Tudo aqui é [Claude], para o pedido do Pedro: jogo mais cheio, tela vazia, e coisa nova que entra pela experiência.

**A ideia:** o jogo nunca abre uma tela de evolução. Ele *repara* no que você já faz e no que você já é, e alguém comenta. Crescer é ser visto por quem anda com você.

## 1. Riscos no batente (pronto)
A Una e você se mediam na porta uma vez por ano: dois riscos na mesma altura, que é o desenho do sinal de igual. Depois da soma, a Vó abraça você, sente a altura errada e risca um só. Ela pede: “onde você dormir, risca”.

- Cada nível dá **um risco**. Ao dormir, quem encosta na madeira fica com ele: +5 de integridade máxima (`Batente.VIDA`). O nível sozinho dá +3 para cada um.
- No **terceiro risco** a pessoa mostra a que veio (`Batente.DONS`): você começa a luta com mais tinta, a viola do Cinco devolve integridade depois da vitória, a Meia cobra hora extra, o gato do Treze aumenta o azar dos outros.
- O dom só vale com a pessoa no grupo.
- Quem joga desde uma versão antiga recebe todos os riscos atrasados na próxima noite, com a opção de medir todo mundo em fila.
- Personagem novo: uma entrada em `DONS` e duas cenas, `medir_<id>` e `dom_<id>`, em `dados/cenas/x_progressao_batente.txt`. O teste acusa se faltar.
- Cama nova: `batente="no poste da barraca"` diz onde se risca ali. Sem isso, é “no batente da porta”.

## 2. Manias (a fazer)
Habilidades passivas que nascem da repetição. Quem respira muito na luta aprende a respirar melhor. A mania aparece no meio da luta, já funcionando, na vez em que você fez aquilo de novo, e alguém diz o nome dela. Não há lista do que falta: no caderno só aparece o que já é seu.

## 3. Fiado (a fazer)
A primeira coisa negativa do jogo é a sua carteira. Quando falta dinheiro, certas lojas deixam levar e anotam. As vírgulas ficam abaixo de zero, e a cada noite a dívida cresce um pouco. A caderneta é a mesma em toda parte e tem dona, que só se conhece no ato 4 (`docs/atos/4_abaixo.md`). Não dizer o nome antes.

## 4. Adereços vestidos (a fazer)
Quem ganha um adereço decide de quem ele é, numa cena curta. A pessoa passa a usar, e dá para ver no desenho.

## Curva
Medida com `eq`, com os riscos repartidos por igual. Jogador distraído perde de 5% a 30% da vida nas lutas comuns e de 15% a 40% nos chefes.

| Fim do ato | Nível | Vírgulas de quem não gasta |
|---|---|---|
| Prólogo | 3 | 30 |
| 1, Desparelha | 6 | 240 |
| 2, Parelha | 9 | 330 |
| 3, O Crivo | 11 | 850 |

Hoje sobra dinheiro do ato 2 em diante, porque há pouco para comprar. É o que os adereços e o fiado vêm resolver.

# Progressão

Como o jogador e o grupo crescem. Tudo aqui é [Claude], para o pedido do Pedro: jogo mais cheio, tela vazia, e coisa nova que entra pela experiência.

**A ideia:** o jogo nunca abre uma tela de evolução. Ele *repara* no que você já faz e no que você já é, e alguém comenta. Crescer é ser visto por quem anda com você.

**Tudo cresce de noite.** `nucleo/noite.gd` diz o que acontece ao dormir e em que ordem: carta, conversa de dupla ou botões (uma coisa só por noite), retalhos, juros do fiado, riscos. **Uma conversa comprida por noite, e estreia não divide a noite com outra:** na noite do primeiro retalho ninguém conversa, depois carta e dupla se revezam, e os botões esperam uma noite sem nada disso. Aviso repetido vira um só. Quando alguma coisa boa está esperando, as camas soltam uns Z (`cena/sono.gd`). É o único aviso, e fica no mundo. Sistema novo que aconteça à noite entra em `Noite.passar` e em `Noite.espera`.

## 1. Riscos no batente (pronto)
A Una e você se mediam na porta uma vez por ano: dois riscos na mesma altura, que é o desenho do sinal de igual. Depois da soma, a Vó abraça você, sente a altura errada e risca um só. Ela pede: “onde você dormir, risca”.

- Cada nível dá **um risco**. Ao dormir, quem encosta na madeira fica com ele: +5 de integridade máxima (`Batente.VIDA`). O nível sozinho dá +3 para cada um.
- No **terceiro risco** a pessoa mostra a que veio (`Batente.DONS`): você começa a luta com mais tinta, a viola do Cinco devolve integridade depois da vitória, a Meia cobra hora extra, o gato do Treze aumenta o azar dos outros, o Menos Quatro dá baixa em dívida de até seis.
- O dom só vale com a pessoa no grupo.
- Quem joga desde uma versão antiga recebe todos os riscos atrasados na próxima noite, com a opção de medir todo mundo em fila.
- Personagem novo: uma entrada em `DONS` e duas cenas, `medir_<id>` e `dom_<id>`, em `dados/cenas/x_progressao_batente.txt`. O teste acusa se faltar.
- Cama nova: `batente="no poste da barraca"` diz onde se risca ali. Sem isso, é “no batente da porta”.

## 2. Manias (pronto)
Habilidades passivas que nascem da repetição (`nucleo/manias.gd`). A luta conta o que você faz. Na vez em que passa do limite, a mania entra **já valendo**, no meio da luta, e alguém repara em voz alta: a Una, o Cinco, você mesmo. O que ela faz aparece num aviso depois da luta e fica anotado no caderno.

- São onze. Uma por luta, no máximo, e só depois da primeira soma.
- Não há lista do que falta, nem contador à vista. No caderno só aparece o que já é seu.
- Algumas dizem quem você está virando. “Mão pesada” nasce de zerar gente, funciona muito bem, e ninguém do grupo comenta.
- “A mão que vai antes” pode nascer no ato 1, antes de a Una falar: é pista de que ela está ali.
- Mania nova: uma entrada em `Manias.TODAS`, uma chamada de `Manias.contar` onde a coisa acontece e o efeito ao lado dela. Sem botão novo.
- Pior caso medido, com todas de uma vez (`eq -- "4 torre" manias`): as lutas ficam até 11 pontos mais leves, em geral de 0 a 5.

## 3. Fiado (pronto)
A primeira coisa negativa do jogo é a sua carteira. Quando falta dinheiro numa loja que aceita, tentar comprar abre uma conversa: o vendedor tira uma caderneta de capa preta, que não é dele, e você assina ou não. As vírgulas ficam abaixo de zero e aparecem assim, com o traço (`nucleo/fiado.gd`, falas em `x_progressao_fiado.txt`).

- **A mesma caderneta em toda parte.** Na segunda loja ela já abre na sua página. Ninguém sabe de quem é. A dona só se conhece no ato 4 (`docs/atos/4_abaixo.md`): **não dizer o nome antes**.
- **Na padaria da vila não se vende fiado.** Lá tem uma caderneta pendurada num prego que ninguém veio buscar há onze anos.
- **Quanto cabe na página:** 20, mais 5 por nível, mais 10 por conta paga (até três). Quem paga pode dever mais. O teto só vale para comprar: a história pode levar as vírgulas até onde quiser.
- **Juros:** 10% por noite dormida, até o dobro da página. Na primeira noite tem um papel dobrado do lado da cama; nas outras, um aviso. A marca `noVermelho` desliga os juros.
- **Pagar** é só ganhar vírgulas. Na próxima loja da caderneta, a conta aparece riscada.
- **Quem aceita:** `fiado=cena` na loja do mapa (Caixeiro Vinte, Alfaiate, Dona Vinte e Nove, a Banca do Crivo). As pensões aceitam depois que você assinou.
- **Para as cenas:** `devendo` (quanto deve, 0 se não deve), `maiorDivida`, `fiado` (quantas vezes), `caderneta`, `fiadoPago`. Em Parelha, a marca `divida` é outra coisa: são os “grátis” do Oitocentos.
- **Perdoar numa cena:** `virgulas` até zerar e `marca fiadoDevia 0`. Sem a segunda linha, a próxima loja trata como conta paga.

## 4. Adereços vestidos (pronto)
Um adereço é de uma pessoa. Quando ele chega (comprado, dado ou achado), o jogo pergunta com quem fica. A pessoa aparece com ele no mapa, na fala, na luta e no caderno, e diz alguma coisa (`nucleo/vestir.gd`, falas em `x_progressao_vestir.txt`).

- **Só vale para quem usa**, e só com a pessoa no grupo. Antes, o gorro no bolso dava vida a todos.
- **Um por lugar do corpo:** `cabeca`, `rosto`, `pescoco`, `corpo`, `mao`. O que sai volta para o bolso. Chapéu de quem ganha gorro também sai.
- **Trocar de dono:** o botão ao lado do adereço, no Bolso do caderno, passa para a próxima pessoa.
- **De cada um só existe um.** A loja mostra “já é de vocês”.
- **Jogo salvo antigo:** o que estava no bolso acha dono sozinho ao abrir, e ninguém fica com menos vida do que tinha (marca `bolsoAntigo`).
- **Adereço novo:** em `itens.gd`, `adereco` com lugar, desenho e **uma** coisa que faz (`vida`, `inicio`, `gratis`, `disfarce`, `abafa`, `firme`), e o desenho em `Arte.veste`. O teste acusa se faltar. Fala própria é opcional: `veste_<item>_<quem>`.
- **Foto de todos em todo mundo:** `tela telas_progressao vestir`.

| Adereço | Onde | Preço | O que faz |
|---|---|---|---|
| Gorro de uma orelha só | Alfaiate; Oitocentos | 32 | +12 de vida |
| Cachecol sem fim | Alfaiate; Baixa | 40 | +1 de tinta no começo |
| Luva avulsa | Alfaiate | 55 | a primeira conta da luta sai de graça |
| Aliança que gira | a escada dos dois números | | +18 de vida |
| Óculos espelhados | Vinte da Fila | 110 | os outros miram menos |
| Colete de crochê | Banca | 90 | +26 de vida |
| Paletó com ombreira | Baixa | 160 | sofre um quarto a menos |
| Guarda-chuva sem pano | Banca | 280 | uma vez por luta, não cai |
| Compacto do Quinteto | o baile | | +2 de tinta no começo |
| Novelo branco | a Madrinha | | +24 de vida |

Cada pessoa tem uma fala própria para cada adereço (`veste_<item>_<quem>`). Adereço novo funciona sem elas, com a fala geral `vestir_<quem>`, mas fica melhor com.

**No ato 4 a viola do Cinco e o cachecol do Treze passam um tempo no prego** (`pensaoNoite e !venceuCem`). Cena de progressão que fala deles confere isso antes.

## 5. A colcha de retalhos (pronto)
Quem vocês deixam ir embora inteiro manda um quadrado de pano. Ele aparece dobrado na beirada da cama, na noite seguinte. Cada retalho conta alguma coisa de quem mandou. No terceiro alguém costura, e a colcha vira um adereço (lugar `costas`) que cresce no desenho a cada tipo novo de gente (`nucleo/colcha.gd`, textos em `x_progressao_colcha.txt`).

- Conta quem saiu igualado, confessado ou com baixa. Uma vez por tipo de inimigo, no máximo dois retalhos por noite (três depois de pronta). Quem poupa todo mundo costura a colcha em Parelha.
- +3 de vida por retalho para quem usa, até doze.
- É o contrário da mania “Mão pesada”: o jogo não diz qual dos dois caminhos é o certo.
- **Ninguém diz como o pano chega ali.**
- Inimigo novo: uma cena `retalho_<tipo>`. Sem ela, aquele tipo não manda nada. Chefes e gente da história ficam de fora de propósito.

## 6. Duplas (pronto)
Quem faz conluio junto vira dupla, e dupla tem nome, porque o Cinco é violeiro. Depois do terceiro conluio do mesmo par, na próxima noite os dois conversam e o nome pega: “Cinco & Meia”, “Devo & Não Nego”, “Os Tagarelas” (`nucleo/duplas.gd`, falas em `x_progressao_duplas.txt`).

- São dez pares, um para cada dois do grupo. Uma conversa por noite, e só com os dois ali.
- Em cada luta, a **primeira** conta da dupla não paga a tinta do conluio, e o nome dela passa no alto da tela como nome de show. Da segunda em diante o preço é o de sempre.
- **Segunda conversa:** com nove conluios, o par conversa de novo (`dupla2_<par>`) e passa a **dividir o prato**: fora da luta, comida rende um quarto a mais para os dois, se estiverem juntos no grupo. Não soma com outra dupla. Quem ainda não tem nome passa na frente.
- Sem botão novo. No caderno, os nomes ficam numa linha embaixo do grupo.
- Acontece em qualquer cama: a conversa não fala do lugar, nem adianta segredo de ninguém.
- Personagem novo: os pares dele em `Duplas.NOMES` e as cenas `dupla_<par>` e `dupla2_<par>` para cada um. O teste acusa se faltar conversa.

## 7. Cartas da Vó (pronto)
Onde gastar o que sobra do ato 2 em diante. Desparelha, Parelha e a Baixa têm uma caixa de correio, e nela dá para mandar dinheiro para casa. A Vó usa para pagar o que deve desde a Tabuada, e responde na noite seguinte com uma **receita de cozinha que é truque de fuga disfarçado**, porque a Régua abre as cartas (`nucleo/receitas.gd`, textos em `x_progressao_receitas.txt`, caixas em `dados/mapas/x_progressao_correio.txt`).

| Receita | Custa | O que muda, para sempre |
|---|---|---|
| Bolo de Ar | 30 | a vigilância sobe um terço a menos |
| Caldo de Osso | 60 | comida recupera metade a mais |
| Café de Três Dias | 100 | a primeira luta depois de dormir começa com o tinteiro cheio |
| Pão com Recheio | 150 | quem cai não perde vírgulas |
| Sal Grosso | 220 | tudo custa um quinto a menos nas lojas |
| Conta paga | 300 | a Vó não deve mais nada, e manda o avental dela |

- São 860 vírgulas, perto do que sobra para quem não gasta até o fim do ato 3. Não dá para ter tudo e as roupas também.
- Um envelope de cada vez. Quase tudo ajuda fora da luta, porque a luta já não precisa de ajuda.
- Na noite em que chega carta, conversa de dupla fica para a seguinte.
- Com a marca `semCorreio`, que a história põe na queda do ato 4, nenhuma carta sai nem chega. **O motivo só se conta no ato 8**: não escrever resposta da Vó depois da marca `deuNove` nem explicar o silêncio.
- Fala da Una em cena de progressão: sempre com `se unaVoz e !unaCalada e !unaMente`.

## 8. Vidro de botões (pronto)
O outro lado da colcha. De cada pessoa zerada sobra um botão no seu bolso, e quem joga só descobre ao esvaziar o bolso para dormir (`nucleo/botoes.gd`, cenas em `x_progressao_botoes.txt`). São quatro noites curtas, com 1, 5, 12 e 25 zerados. Na terceira aparece um vidro de geleia lavado, que vira adereço (lugar `mao`) e **enche no desenho**.

- Dá tinta no começo da luta: +1 a partir de 12 botões, +2 com 20, +3 com 35. A colcha dá vida, o vidro dá tinta: os dois caminhos valem, e nenhum é o certo.
- Ninguém julga, ninguém explica e ninguém consola. É o único trecho da progressão sem piada.
- Só acontece em noite sem carta e sem conversa de dupla, e as camas não avisam.
- **Para a história:** no Lago Zero dá para devolver. A marca `botoesDevolvidos` diz quantos já voltaram, e o vidro esvazia sozinho. `botoes` ainda não é palavra de condição: usar `zerados`.

## 9. Bicos da reserva (pronto)
O grupo leva quatro, e do ato 4 em diante sobra gente. Quem fica de fora arruma um bico e volta de noite com alguma coisa (`nucleo/reserva.gd`, `x_progressao_reserva.txt`): o Cinco traz vírgulas, a Meia um vestígio, o Treze baixa a vigilância, o Menos Quatro abate a caderneta ou recebe de alguém. Assim escolher quem luta também é escolher quem vai para a rua.

- Só rende depois de umas contas feitas: dormir duas vezes seguidas não paga nada.
- Personagem novo: uma cena `bico_<id>`, com a paga dentro dela.

## Curva
Medida com `eq`, com os riscos repartidos por igual. Jogador distraído perde de 5% a 30% da vida nas lutas comuns e de 15% a 40% nos chefes.

| Fim do ato | Nível | Vírgulas de quem não gasta |
|---|---|---|
| Prólogo | 3 | 30 |
| 1, Desparelha | 6 | 240 |
| 2, Parelha | 9 | 330 |
| 3, O Crivo | 11 | 850 |

**Com tudo ligado de uma vez** (`eq -- "4 torre" tudo`: todas as manias, todas as duplas, colcha, vidro, avental e adereços), medido depois que a frente de combate reforçou o ato 3: as lutas comuns do Palácio e do Crivo caem de 8–24% para 4–16% da vida perdida, o prefeito de 28% para 22% e a Madrinha de 19% para 12%. É o limite. **Coisa nova de progressão, daqui em diante, ajuda fora da luta** ou troca uma coisa por outra.

**Ato 4, com quatro no grupo e juros 3.** Três ou quatro inimigos entre −25 e −70 tiram de 9% a 24% da vida. Com o Treze na frente dói menos, com a Meia no lugar dele dói mais. A Conta sozinha tira 10%, pouco para chefe. `eq -- "5"` mede as formações de exemplo.

O que sobra do ato 2 em diante vai para os adereços e as cartas da Vó (860 vírgulas). Medido de novo em 25/12/2026, com o robô jogando do prólogo à Agulha: 236 vírgulas no fim do Porão, 345 no Palácio, 804 no fim do ato 3, já descontado o que ele mandou para a Vó. As lutas comuns dos atos 1 a 3 seguem entre 2% e 34%, e os chefes de fim de ato entre 19% e 34%. Só `resto@10 resto@1`, na cidade, passa dos 30% combinados.

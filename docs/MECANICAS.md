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

## Gelo (`nucleo/gelo.gd`)
Pedido da história para o ato 4. O chão `-` dos mapas. Pisou, você desliza na mesma direção até bater em algo sólido ou numa coisa, ou até sair do gelo. Porta e gatilho no caminho seguram quem passa. Parado em cima do gelo, você escolhe para onde dar o próximo passo. Bicho não entra no gelo.

Vale igual para o teclado, o controle, o clique e o robô, porque `Mundo.caminho` já devolve o trajeto com os escorregões dentro e só promete parar onde o gelo deixa. Durante o escorregão ninguém muda de ideia, e os pés ficam parados.

Para a prova de cada sala: `m.resolver_gelo(casa)` devolve as teclas para parar naquela casa, ou `null`. O `tj` também confere sozinho todo mapa que tenha gelo: entrando por qualquer porta ou marca, não pode existir uma parada de onde não se chega mais a porta nenhuma (`Gelo.presos`).

## Clarão (`nucleo/clarao.gd`, `cena/clarao_no.gd`)
Pedido da história para o ato 4. Com `clarao` no cabeçalho do mapa, a neve deixa tudo branco. Só se enxerga dentro das sombras: em volta de qualquer coisa com `escuro=<raio em casas>` (um poste, alguém parado, alguém que anda) e em volta de você, se tiver o item `lanternaEscura` (raio de 2,6 casas). Sem a lanterna sobra meia casa, o bastante para ver o próprio lenço e não se perder de si. Quem está fora da sombra não aparece, mas está lá: bicho pega do mesmo jeito. `Clarao.na_sombra(m, casa)` diz se uma casa está à vista.

## A viola do Cinco (`nucleo/viola.gd`, `dados/plateia.gd`, `cena/viola_no.gd`)
Com ninguém ao alcance da mão esquerda, o X estala os dedos: o Cinco para na casa atrás de você e toca uns sete segundos. Outro estalo e ele para. Depois precisa de um fôlego curto para tocar de novo.

Enquanto a música dura:
- **Gente até 6,5 casas vira para ele.** Quem ouve não vê: o leque de visão da mão esquerda usa o lado para onde a pessoa está virada, então a música abre bolsos e tira testemunhas. `parado=1` não vira.
- **Fiscal e conta até 8,5 casas largam a ronda e vêm escutar**, e param em roda dele. Quem está ouvindo não começa luta, nem esbarrando. Quando a música acaba eles levam um instante para acordar, depois voltam a ser o que eram, e voltam para a ronda. Perseguição de cena (`corre=1`) não ouve nada.
- **Quem ouviu uma música inteira pela primeira vez deixa uma vírgula no chapéu.** Uma por pessoa no jogo inteiro. Música interrompida não paga.
- **Alguns têm o que dizer** (`dados/plateia.gd`: nome → cena, uma vez só). É por onde a história e o conteúdo paralelo penduram segredo em quem ouve.
- Luta começou, o Cinco larga a viola. Trocou de mapa, a música ficou para trás.

Como entra (as quatro batidas de `docs/FRENTES.md`):
1. *O mundo mostra antes.* Na praça de Desparelha o Cinco já toca (`toca=1` no mapa): os números da música sobem dele, e as crianças e o Dezessete estão de costas para você, virados para ele.
2. *Segura.* No fim de `cincoEntra`, a mão esquerda estala os dedos sozinha (`violaEstreia`). Ele toca do lugar dele, a praça vira, e o narrador só diz: "Ninguém está olhando para você." A única instrução é dele, em voz de personagem: "Estalou, eu toco."
3. *Paga.* A música da estreia acaba sozinha uns segundos depois: caem as vírgulas da praça no chapéu e alguém comenta.
4. *Sozinho.* Nas três primeiras vezes, com ronda por perto e ninguém ao lado, aparece em cima do Cinco o selo da luva estalando com a tecla. Depois nunca mais.
5. *Misturada.* Com a mão esquerda (vira a testemunha, abre o bolso) e com as rondas (planta a música de um lado, passa pelo outro).

Nada fica fixo na tela. Marcas: `violaSolta`, `violas` (quantos estalos), `chapeu` (vírgulas ganhas tocando), `ouviu.Nome`. Jogo salvo de antes, com o Cinco no grupo, já vem com `violaSolta`.

## O jeito de cada um (`nucleo/jeito.gd`, `cena/jeito_no.gd`)
Cada um do grupo faz no mapa uma coisa que só ele faz. Tudo sai do Z de sempre, em cima de uma coisa do mapa com `jeito=`. Sem a pessoa no grupo o narrador só olha, e é assim que o mundo mostra a fresta e a pilha muito antes de alguém poder mexer nelas.

- **A Meia passa por fresta** (`objeto fresta jeito=meia`, numa parede com face: `chao=!` na fileira de cima da sala). Sem ela: "Passa meia pessoa, se tanto." Com ela: entra, demora, volta com o que a fresta guarda. Vírgulas ela racha no meio ("taxa de fresta"; a ímpar que sobra é sua). Vestígio e item vêm inteiros, porque não dá para partir.
- **Perto do Treze, o que está bambo cai** (`objeto pilhaBamba jeito=treze`, com `some=1` para sair do caminho). Sem ele: "Só cai com muito azar." Com ele: pede licença, cai, pede desculpa.
- **O azar do Treze** não precisa de mapa: com ele no grupo, a primeira vez que cada ronda ia pegar você, o Bernardo (o gato preto) cruza na frente, ela tropeça e fica uns três segundos no chão. Uma vez por ronda, por visita ao mapa. Se é você que anda para cima dela, não vale.

O que a coisa guarda vai escrito nela, como num item: `virgulas=`, `vestigio=`, `item=`, `texto=` (o que o narrador conta), `abre=<porta do mesmo mapa>`, `cena=`, e `antes=` para trocar a frase de quem ainda não tem a pessoa. Numa cena, `jeito <símbolo>` manda quem sabe mexer agora.

Como entram:
1. *O mundo mostra antes.* A fresta do cartório fica entre os armários, na sala em que a Meia está na fila: "passa meia pessoa". A pilha da Baixa fica ao lado de onde o Treze varre: "só cai com muito azar". O azar já estava na boca dele: "Todo mundo tropeça, e eu sempre estou perto."
2. *Segura.* Chegando ao depósito dos avulsos, logo depois de entrar no grupo, a Meia vê a fresta sozinha, entra e volta com doze vírgulas. Entrega seis (`frestaEstreia`).
3. *Sozinho.* Há outra fresta na mesma sala, e o balão de olhar aparece nela como em qualquer objeto.
4. *Misturada.* `abre=` e `some=1` viram atalho e caminho: fica para os mapas dos atos 4 e 5.

Marcas: `jeito:mapa:símbolo`, `jeitos.meia`, `jeitos.treze`, `viuJeito.meia`, `viuJeito.treze`, `azares`.

## Caixotes de empurrar (`nucleo/caixote.gd`)
Um caixote com um número pintado. Andou contra ele, ele anda uma casa (precisa fazer um instante de força, para não empurrar sem querer; o Z e o clique empurram igual). Empurrou contra outro, os dois viram um, com a soma. É a regra do mundo valendo para madeira: encostar soma. No gelo o caixote escorrega até o chão firme.

- `objeto caixote caixote=<número>` é o caixote. `objeto balanca balanca="=10" abre=<porta do mesmo mapa>` é a balança de chão: o mostrador mostra o que ela quer (as mesmas regras dos portões: `"=10"`, `par`, `primo`, `m3`...), e o caixote certo em cima destranca a porta (`trancada=<cena>`), para sempre. `marca=` marca uma bandeira junto.
- Somar não tem volta, então toda sala com balança tem um `arruma=1` (a vassoura do Vinte: "bagunçou, arruma"), que põe cada caixote no lugar com o número de antes. Sair e entrar faz o mesmo. O que abriu continua aberto.
- Caixote não entra em parede, porta, gente nem móvel. Ninguém fica preso: quem empurra está sempre do lado de onde veio.

Como entram:
1. *O mundo mostra antes.* A tampa no assoalho da carroça do Vinte está lá desde a primeira visita, e só abre depois da mesa de conta, para não disputar com ela. Na sala, a placa do Vinte proíbe ("caixote não encosta em caixote"), e a proibição é a instrução.
2. *Segura.* `fundoFalso`: dois caixotes (1 e 2), uma balança que quer 3, nenhum bicho, nenhum relógio. A primeira soma tem uma cena curta (`caixoteSoma`), uma vez no jogo.
3. *Sozinho.* `fundoFalso2`: 2, 3 e 5 para uma balança de 10. Ninguém fala até a porta abrir.
4. *Paga.* `fundoFalso3`: a lata de vinte vírgulas, um vestígio de 7 no caminho e o livro-caixa do Vinte.
5. *Misturada.* `camaraFria`, atrás do Bar 51, no Crivo: o chão é gelo, o caixote escorrega até bater, e a balança só aceita primo. São 4, 8 e 9: somar tudo dá 21 e não serve; é preciso tirar o 8 do caminho, fazer 13 e usar os barris de batente para parar o caixote em cima da balança. A placa diz que não adianta somar na hora, e alguém escreveu embaixo que adianta.

Sala nova com balança precisa da solução escrita em `SAIDAS`, em `testes/caixote.gd` (passos contados desde a porta); o `tj` cobra, e joga cada uma. No percurso, `/ccd` dá passos contados empurrando o que estiver na frente.

Marcas: `pesou:mapa:símbolo`, `aberta:mapa:porta`, `somasDeCaixote`, `desceuFundo`.

## Procurado pelo número (`nucleo/procurado.gd`)
A Régua não procura gente, procura número. A vigilância (o olho do painel) já existia; agora ela tem alvo.

- Passou de 50 de vigilância, o número que você é vai para o cartaz. Enquanto você for um número do cartaz, vale o que já valia com vigilância alta: fiscal vê de sete casas, a blitz acha (80), a loja cobra mais (60).
- **Virou outro número numa mesa, é outro cidadão.** Fiscal nenhum vem atrás (esbarrar nele ainda dá luta), a blitz passa, o preço volta. Conta de rua não lê cartaz: continua igual.
- Ganhou de um fiscal sendo o número novo, ele conta, e esse número entra no cartaz também. Cabem três; o mais velho sai, e dá para voltar a ser ele.
- A vigilância baixou de 50 (rasgando cartaz, pagando a blitz, dormindo), o cartaz fica em branco.

Como entra:
1. *O mundo mostra antes.* Há um cartaz de procurado em branco em Desparelha e outro em Parelha (`objeto procurado procurado=1`), e Parelha já tinha o “PROCURA-SE: VEZES”.
2. *A primeira vez.* Na rua, um apito e um pincel de cola: o cartaz aparece com o seu número (`procuradoEstreia`). A letra miúda é a instrução, escrita como ordem: “quem for, queira deixar de ser”.
3. *Sem palavra.* Fiscal que acha você mostra o número em cima da cabeça, “5!”. Fiscal que olha e não acha mostra “5?”, para um instante e não vem.
4. *Paga.* Na primeira dúvida o fiscal pergunta se você viu o procurado passar (`procuradoPassou`). Apontar para o outro lado baixa um pouco a vigilância.

Nada novo no jogo salvo: mora em bandeiras `procurado:<número>`, `procurando`, `procurados`, `duvidas`. Numa cena, `{procurado}` vira “o *5*” ou “o *5* e o *12*”.

## Par ou ímpar nos bares (`nucleo/par_impar.gd`, `dados/apostadores.gd`)
Cada um abre a mão com um a cinco dedos. Soma par, leva quem pediu par, e leva **a soma** em vírgulas. Por isso a mão cheia é aposta alta e um dedo é aposta baixa: dá para arriscar pouco enquanto se descobre o outro. Não há sorte: cada apostador tem um vício de mão, e ele mesmo conta sem querer.

- **Trinta e Nove** (O Sobrante, Desparelha) pede ímpar e nunca mostra dedo par.
- **Sessenta e Dois** (Bar 51, Crivo) pede par e põe o que você pôs na rodada passada.
- **Cinquenta e Quatro** (Sete Vidas) pede par e põe os próprios algarismos: cinco, quatro, cinco, quatro.

Uma rodada por conversa, pelo menu de escolha de sempre (um, dois, quatro, a mão inteira, hoje não). Precisa de dez vírgulas na mesa. Cada um tem uma bolsa; quando ela acaba ele diz que está limpo e não joga mais (`limpou.<id>`).

Como entra:
1. *O mundo mostra antes.* Na primeira conversa você chega no fim de uma rodada dos outros: "Cinco seu, três meu: oito. Par. Leva." Dali se tira a regra, quanto se paga e o vício do Trinta e Nove.
2. *Segura.* O primeiro é o mais fácil e está no bar da primeira cidade. Um dedo custa no máximo seis vírgulas.
3. *Sozinho.* Os outros dois não têm rodada de mostra: um joga uma mão contra a outra, o outro treina sem adversário.
4. *Sem palavra.* Os punhos sobem fechados três vezes e abrem com o número em cima de cada um.

Apostador novo: uma linha em `dados/apostadores.gd`, uma em `dados/gente.gd`, uma cena com `parouimpar <id>` e a pessoa num mapa. O `tj` cobra as quatro coisas e confere que quem sabe o vício ganha todas.

Marcas: `parimpar.<id>.saldo`, `parimpar.<id>.rodadas`, `paresOuImpares`, `limpou.<id>`, `limpos`.

## Na fila
- Caixote que tapa a visão de ronda; balança de quadrado perfeito (ato 5).
- O olho do painel com o número procurado na pupila (é da frente de design).

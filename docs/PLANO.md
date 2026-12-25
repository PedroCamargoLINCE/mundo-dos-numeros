# Plano do jogo: O Crime de Somar

RPG para Windows, em português, feito na Godot 4.7.2. Não é de navegador, a pedido do Pedro. Sem servidor, sem internet, sem gastos.

## Como retomar sem conversa anterior
1. Leia `docs/STATUS.md` (onde parou), este plano, `docs/FRENTES.md` (quem cuida de quê e como trabalhar em paralelo), `docs/MUNDO.md` (enredo), `docs/TOM.md` (humor e voz, leia antes de escrever qualquer fala), `docs/ROTEIRO.md` (formato dos dados) e `docs/DECISIONS.md`.
2. `ferramentas/preparar.sh` baixa a Godot e deixa tudo pronto, e `ferramentas/bin/` tem atalhos para os testes abaixo (`tj`, `jg`, `eq`, `tela`). À mão: tenha a Godot 4.7.2 no caminho com o nome `godot`: https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable. Para exportar, os modelos (`export_templates`) vão em `~/.local/share/godot/export_templates/4.7.2.stable/`.
3. Dentro de `jogo/`:
   - `godot --headless --path . --import` depois de criar arquivos novos
   - `godot --headless --path . -s testes/rodar.gd` confere regras, mapas, cenas e joga a história sem tela
   - `godot --headless --fixed-fps 60 --path . -s testes/jogada.gd` joga a história pela tela de verdade
   - `godot --headless --fixed-fps 60 --path . -s testes/tato.gd` aperta teclas de verdade e confere a mão: arranque, conversa, aula da esquiva, pausa, refazer
   - `godot --headless --path . -s testes/equilibrio.gd [-- trecho [mao]]` mede a dificuldade; `testes/esquiva.gd` mede cada ataque em tempo real
   - `godot --headless --path . -s testes/trecho.gd -- parelha,avulsos [estado.json] [diario]` corre um trecho só com o robô e guarda o estado em `/tmp/r_<trecho>.json`; `testes/fuga.gd` mede a fuga da cama
   - `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --audio-driver Dummy -s testes/telas.gd -- mapa vila 8:b` fotografa (os casos estão no arquivo)
4. `ferramentas/exportar.sh` gera o `.zip` de Windows em `exportado/`.
5. Continue da primeira etapa que não esteja marcada como feita. Ao fim de cada uma: testes, jogada inteira pela tela, fotos de cada mapa e luta nova, `docs/STATUS.md`, commit, push, versão nova.

## Regras do combate
- O inimigo é um número. O valor dele é a vida, a força e a identidade ao mesmo tempo.
- Cada herói tem um valor, e só opera com esse valor (ou com um vestígio do bolso). Uma ação por rodada cada um. Sinais custam tinta.
- Vence-se de dois jeitos: **zerar** (levar a exatamente 0) ou **igualar** (deixar o inimigo com o valor de um herói e usar o sinal =). Zerar rende vírgulas e chama atenção. Igualar rende um vestígio e acalma.
- Passou de zero, o inimigo vira do avesso: fica negativo e continua lutando.
- Divisão com resto cria um inimigo Resto com o valor que sobrou.
- Fração com denominador maior que 9 arredonda para o inteiro mais perto. Sem isso as contas fogem do controle e a luta não acaba.
- Regras especiais de chefe, em `regras` no `dados/bichos.gd`: `elo` (a mesma conta vale para todos do elo), `espelho` (o outro sofre a conta inversa), `vidro` (devolve o golpe para ninguém), `atras` (intocável enquanto houver alguém daquele tipo).
- Número primo não se divide.
- Na primeira vez que o inimigo troca de paridade, perde a vez: crise de identidade. É a troca de facção do cânone virando tática.
- Conluio: dois heróis juntam os valores numa conta e usam o resultado como um operando só.

- **A vez do inimigo é em tempo real** (`nucleo/golpes.gd`): uma caixa, você dentro, e cada tipo de inimigo com o seu ataque. O tamanho do número manda na quantidade e na pressa, então baixar o valor de alguém também esvazia a tela. Cada região traz ataques novos. O desvio automático usa o dano cheio, sem reflexo.
- **O que ele joga sai dele.** Às vezes, no meio do ataque, vem um pedaço que vale o mesmo que quem está na caixa. Encostar nele não machuca, e o inimigo fica com esse valor a menos. A primeira vez é com o Oito, na ponte: tudo cala e o Dois vem atrás de você, sem dar para fugir.
- **Quem está abaixo de zero ataca do avesso.** Qualquer jeito vira de cabeça para baixo sozinho, e a caixa gira. Jeito que não deve virar entra em `Golpes.DIREITO`. Fração joga pedaços menores e mais rápidos.
- **A Una grita para onde ir** (`nucleo/pressente.gd`). No ato 1 os gritos já estão na tela, como rabiscos que não dá para ler. Quando ela enfim fala, no fim do ato, ficam legíveis. As marcas `unaCalada` e `unaMente` deixam a história calar a Una ou fazer ela apontar o lado errado.
- **Desfazer a soma por um instante** (X, só com você na caixa e depois de a Una falar): vocês viram dois, e uma grade de dois furos deixa de ser parede. Quem é par e vale 10 ou mais usa a grade.
- **O lugar também briga** (`clima` no mapa, `nucleo/clima.gd`): na Torre os golpes andam no tique do relógio, no porão a lâmpada falha, na estrada de Parelha o vento empurra. No Pátio um holofote varre a caixa, e na torre da Madrinha o crochê prende o pé. A primeira luta em cada um vem com uma fala, e só.
- **Cada um acerta no tempo do seu jeito** (`luta/miras.gd`): Cinco no compasso de cinco, Meia em duas metades que se somam, Treze segura e solta, Menos Quatro com o anel que abre, e a Una grita (antes de ter voz, o grito é um rabisco; calada, sobra o anel comum). Herói novo precisa de uma entrada lá; o teste cobra.
- **Segundo ataque** (`Golpes.SEGUNDO`): quem bate mais de uma vez na mesma luta alterna entre dois jeitos. O primeiro é sempre o conhecido.
- **Quem viu reage** (`dados/testemunhas.gd`), uma vez por luta e só entre gente do mesmo bando. Zerar alguém faz o menor querer ir embora (deixe, e ele vai; a marca `fugiram` conta quantos) e enfurece o maior. Igualar alguém deixa quem viu na dúvida: ele bate, com metade da força e metade dos golpes. E colega em crise tem quem cubra: um do mesmo bando que ia fazer outra coisa larga tudo e ataca no lugar dele (Régua e Família). Resto não conhece ninguém.
- **A fama chega antes** (`nucleo/boato.gd`, falas em `Testemunhas.BOATO`), uma coisa por luta, nunca em chefe nem aula. Quem vocês deixaram fugir contou: o maior daquele bando chega fechado para a conta que vocês mais fizeram naquela luta, e se a primeira conta nele for outra, fica na dúvida (metade da força). Quatro zerados do bando: o menor já entra querendo ir embora. Três igualados: um entra sem convicção. O boato se gasta ao ser dito, e enquanto corre aparece numa linha da página Encontros do caderno. Bandeiras `contou_<bando>`, `zerou_<bando>`, `igualou_<bando>`: a história pode ligar qualquer uma na mão.
- **Empreitadas** (`dados/empreitadas.gd`, `empreitada=` na linha `luta`): lutas com outro fim. `segura`: cai um, entra outro pela porta, e vocês só precisam estar de pé depois de tantas rodadas (a batida no salão, enquanto o público sai pela cozinha; marca `salaoVazio`). `puxa`: a cada rodada um inimigo arrasta alguém para fora em vez de bater; mexer com ele faz ele largar e voltar a bater em vocês (a Peneirada, com o Noventa e Nove, marca `levou_velho`; e a cobrança dos Juros, com a viola do Cinco, marca `levou_viola`). Não há contador na tela: quem está na cena é que diz a quantas anda. Nessas lutas não entra fama nem ninguém chega batendo.
- **Briga faz barulho** (`nucleo/ronda.gd`): com o seu número no cartaz (`Procurado.sou`), na terceira rodada de uma luta de rua ouve-se um apito longe, na quarta ele está na esquina, e na quinta quem apitou entra. Nada na tela avisa: é o som. Quem atende ao apito tira 25 da vigilância. Região nova precisa de uma linha em `Ronda.QUEM`, ou ninguém vem.
- **Quem caiu está ali do lado** (`Golpes.caido`, falas em `Corpo.CHAO`): com alguém sem forças, a pessoa aparece deitada num canto da caixa. Ficar ao lado dela, no meio dos golpes, por pouco mais de um segundo somado, põe a pessoa de pé com um quarto da vida, de graça. Não há barra: ela vai se levantando. Cada um só pode ser puxado assim uma vez por luta; depois, só gastando tinta.
- **A última frase** (`Testemunhas.ULTIMAS`): depois que vocês viram o que a Derivada fez com o Sobrante, cada tipo de inimigo, na primeira vez que é zerado, começa uma frase e não termina. Ninguém comenta.
- **Noventa e Um segura a mão**: quem dividir ele por sete ou por treze antes da terceira rodada acerta, e ele desfaz na hora, com raiva. É o jogo dizendo que era isso mesmo. Da terceira em diante, abre.
- **Parcela paga** (`amortiza`): o que os Juros tiram de vocês sai do valor deles. Apanhar é um jeito caro de quitar.
- **A caixa também é do chefe** (`moldura` na intenção: corredor, cela, laco; `Golpes._apertar`): quando o Onze grita ordem no recinto, o Carcereiro manda recolher ou a Madrinha puxa o fio, o papel encolhe em volta de você. A borda empurra, não machuca. Vem sempre com a fala do próprio chefe.
- **Cada um desvia do seu jeito** (`nucleo/corpo.gd`): quando o golpe é no Cinco, ele bate palma de cinco em cinco tempos e o que está perto some; a Meia ocupa metade do lugar; o Treze varre enquanto pula; o Menos Quatro atravessa por mais tempo. Cada um diz uma frase na primeira vez, e nunca junto com outra novidade. Herói novo precisa de uma entrada; o teste cobra.
- **Quem chega batendo** (`pressa` em `dados/bichos.gd`): dado, hora solta, Fiscal Doze, juros, reflexo, capanga e gêmeo não esperam a vez. Antes da primeira conta vem uma esquiva curta, no máximo com dois deles, com metade da força, e depois a luta segue como estava combinada. O texto de `pressa` é o que o primeiro de cada tipo diz, uma vez só no jogo. Só começa depois que você já sabe desviar e tem companhia: a primeira vez é no porão, com o Cinco.
- **Dois que fazem uma conta** (`Golpes._juntos`, `Batalha.dupla`): dois do mesmo bando que já bateram antes, atacando na mesma rodada, podem entrar um de cada lado da caixa com um sinal no meio. Com + nasce um número maior que vem atrás de você e uma onda com um vão; com − sobra um pequeno e ligeiro; se não sobra nada, tudo na caixa some; se o que sobra vale o mesmo que você, é um pedaço igual e não machuca. A primeira vez de cada bando vem com uma fala (`Testemunhas.JUNTOS`).
- Acertar no tempo e sair ileso devolvem tinta. A nota de estilo rende vírgulas a mais.
- Alvo de equilíbrio: jogador distraído vence as lutas comuns perdendo de 5% a 30% da vida, e o chefe perdendo de 15% a 40%.

## Regras do mundo
- Portões leem o seu valor: só ímpares, só pares, só primos, só múltiplos de 3.
- Mesa de conta: gasta um vestígio para mudar o seu valor. Como as contas são de verdade, com dois pares nunca se chega a um ímpar, e isso é o quebra-cabeça.
- Em cada ato, uma cena de ação fora da luta: perseguição (`corre=1` nos bichos), fuga, assalto.
- Espelho: num mapa com `reflexo`, a Una anda ao contrário de você na horizontal, e as duas `chapa` têm de ser pisadas ao mesmo tempo. O teste prova que cada sala tem solução.
- O Crivo: um chão numerado de 1 a 100 em que os múltiplos do primo chamado caem. Nas lutas de lá, a mesma chamada fere os dois lados no fim da rodada, então vale virar primo antes, ou empurrar o inimigo para um múltiplo.
- Vigilância sobe com operações e desce com descanso, cartazes arrancados e inimigos igualados. Alta demais, vem blitz.

## Etapas
- [x] **1. Motor e prólogo.** Aritmética, combate, mapa, diálogo, som, salvar; Vila da Unidade até a fuga.
- [x] **2. Desparelha (ímpares).** Cinco entra; mesas de conta; portões; missões; chefe; ação nas lutas; perseguição.
- [x] **3. Parelha (pares).** Meia entra; × e ÷ em tudo; quebra-cabeças de simetria; chefe.
- [x] **4. O Crivo (primos).** Treze entra; labirinto do crivo; o impostor 91; chefe 97.
- [ ] **5. Abaixo de Zero (negativos).** Menos Quatro entra; dívidas; chefe.
- [ ] **6. Entremeio (frações).** Mercado sem fim; denominadores; chefe.
- [ ] **7. Mar Sem Casas (irracionais).** Raiz entra; potência e raiz; Pi; chefe.
- [ ] **8. Capital e Ponta da Reta.** Derivada, Integral, Zero, Infinito, finais.
- [ ] **9. Acabamento.** Equilíbrio, missões extras, códice, conquistas, chefe secreto, novo jogo mais.

## Fora do escopo
Navegador (talvez um porte, muito depois), contas de usuário, multijogador, dinheiro real.

# Decisões

| Data | Decisão | Motivo |
|---|---|---|
| 2026-12-25 | O jogo mora em repositório próprio, e não no maGbRAIN | Pedro sugeriu, porque pode ficar grande demais |
| 2026-12-25 | Nome provisório: O Crime de Somar | Junta a regra central do Pedro com a primeira cena. Fácil de trocar |
| 2026-12-25 | Aritmética de verdade em tudo | As regras de facção do Pedro são propriedades reais dos números, então saem de graça e sem exceção |
| 2026-12-25 | O valor do inimigo é vida, força e identidade ao mesmo tempo | Faz cada conta ser uma decisão, não um exercício |
| 2026-12-25 | **Não é de navegador** (pedido do Pedro) | Palavras dele: "o mais importante". Um porte fica para muito depois, se um dia |
| 2026-12-25 | Godot 4.7.2, programa de Windows | Motor livre, testável sem tela, exporta para Windows a partir de Linux. A primeira versão, em JavaScript, foi apagada |
| 2026-12-25 | Desenho todo por código (SVG gerado na hora), com cara de impressão em poucas cores | Todo número, de 1 a √2, ganha corpo e rosto sem ninguém desenhar um por um |
| 2026-12-25 | Mapas e cenas em texto simples | Pedro muda história e lugares sem programar |
| 2026-12-25 | Música e efeitos sintetizados por `ferramentas/som.py` | Partituras são filas de números, combinam com o mundo, e nada depende de som de terceiros |
| 2026-12-25 | Tema da Una: graus 1 1 2 3 5 8 | 1 + 1 e daí em diante. Cada região toca o tema do seu jeito |
| 2026-12-25 | **Para gente grande, com piada, palavrão e ação** (pedido do Pedro) | "nao quero que so pq seja sobre números ele deveria ser um jogo educativo". Ver `docs/TOM.md` |
| 2026-12-25 | Podar o que soa forçado (preocupação do Pedro) | Palavrão só como reação, narrador sério, um remate por conversa. Um teste confere o limite por cena |
| 2026-12-25 | Turnos para atacar, tempo real para se defender | Pensar na conta continua sendo o jogo, e a ação entra onde antes só se assistia. Desvio automático para quem precisa |
| 2026-12-25 | Quem cai volta para a última entrada de lugar perigoso, não para a vila | Andar tudo de novo não é difícil, é chato |
| 2026-12-25 | A saída do depósito pede "abaixo de 2" | Obriga a dividir uma vez e devolve o herói ao tamanho de Um, com a Una ainda junto. É a cena que diz que dividir não é perder |
| 2026-12-25 | O segundo que cai é o Dividido, e não a Vezes | Ele já tinha se entregado uma vez no lugar dela. Repetir a escolha é o que dói |
| 2026-12-25 | Metade vencida arredonda | Frações exatas viravam 9375/8192 e a luta não terminava. O arredondamento entrou como piada de regra |
| 2026-12-25 | O Crivo é uma prisão com cara de bairro nobre | "A mais temida" do Pedro. O medo fica mais forte com varanda bonita e chá do que com espinho |
| 2026-12-25 | O 91 é perigoso por ser o que esconde (7 × 13), e não por ser mau | A luta com ele acaba quando alguém diz a conta em voz alta. Quem prende é quem mais teme ser preso |
| 2026-12-25 | O que a Derivada zera no ato 3 é a Madrinha 97 | Ela quebra a máquina, e a cidade fica sem dona. Ninguém da Baixa comemora |
| 2026-12-25 | No Pátio, cair custa um décimo da vida e nunca derruba ninguém | Voltar ao começo já é castigo, e a vontade é tentar de novo na hora |
| 2026-12-25 | O 91 que abre na primeira rodada fica | Quem soma 2 + 5 e divide por 7 entendeu a história antes do jogo contar. Isso é prêmio, não furo |
| 2026-12-25 | **Trabalho em frentes paralelas** (pedido do Pedro): design e interface, mecânicas, jogabilidade, progressão, combate, conteúdo paralelo, testes | "vamos lateralizar tudo para deixar o jogo mais cheio". A história segue na `main`, as outras trazem pull requests. Regras em `docs/FRENTES.md` |
| 2026-12-25 | **Coisa nova entra pela experiência, e a tela não enche** (pedido do Pedro) | "nao deixar a interface carregada demais", "introduzida pela experiência de um jeito que nem outros jogos de videogame muito bons fazem". Lugar seguro primeiro, motivo do mundo, quatro tempos, ninguém explica |
| 2026-12-25 | Os atalhos de teste moram em `ferramentas/bin/` | Antes ficavam só na máquina de quem fazia. Com várias frentes, todo mundo precisa dos mesmos |
| 2026-12-25 | A primeira esquiva e a primeira mira não têm texto: o tempo para no instante do golpe e só a ação certa o solta | A mão aprende na hora em que precisa. Quem já se mexe sozinho nem percebe a aula (`nucleo/tempo_dela.gd`) |
| 2026-12-25 | Tecla só aparece no mapa para quem hesita, uma vez (`cena/ensino.gd`, marcas `sabeAndar`, `sabeFalar`, `sabeCorrer`, `sabeCaderno`) | Quem descobre sozinho não é interrompido. Ação nova no mapa ganha um caso ali, não um aviso |
| 2026-12-25 | Quem cai pode refazer a luta na hora, sem custo; perder vírgulas só acontece a quem desiste | O castigo de repetir a luta já basta. Lutas com `perder=pode` continuam como eram |
| 2026-12-25 | A ajuda de dificuldade é a Una: depois de cada queda na mesma luta ela segura o tempo na hora do golpe, até três vezes por rodada | Dificuldade que se ajusta sem menu e com motivo na história. Dá para desligar ou deixar sempre ligada em Ajustes |
| 2026-12-25 | Z no mapa alcança quem está perto, mesmo sem encarar; use `palco.na_mao` em vez de `m.na_frente()` na tela | A mira de quem joga erra por meia casa, e o jogo não deve cobrar por isso |
| 2026-12-25 | X no mapa é a mão esquerda, que é da Una | Dois botões, duas pessoas: você fala, ela afana. A mecânica conta a história de quem está dentro de você sem uma linha de explicação. Ver `docs/MECANICAS.md` |
| 2026-12-25 | A mão não tem dado nem castigo: ou ninguém está vendo, ou ela não vai | O jogo é de pensar. O risco fica na vigilância, que sobe a cada bolso, e na conta de afanados que a história pode cobrar |
| 2026-12-25 | Quem olha para o fundo do mapa aparece sem olhos | Era preciso dar para ler quem está de costas. Vale para todo mundo, você também |
| 2026-12-25 | **Frente de arte e animação** (aberta com a liberdade que o Pedro deu: "abra quantas frentes quiser") | Desenho pedido por nome aparece rosa até chegar, e ninguém espera ninguém. Guia em `docs/ARTE.md` |
| 2026-12-25 | Abaixo de zero a luz é escura: a `cor2` da paleta `abaixo` é quase preta | Todo objeto que acende (poste, fogueira, janela) passa a jogar sombra sem ninguém redesenhar nada |
| 2026-12-25 | Subir de nível dá um risco no batente, gasto ao dormir, em vez de só somar vida para todos | Retoma a memória “A marca na porta” e faz o crescimento ser uma cena de família. O nível baixou de +4 para +3 de vida por pessoa e cada risco dá +5 a uma só |
| 2026-12-25 | Progressão não tem tela própria nem mostra o que falta desbloquear | A tela não enche, e descobrir vira história em vez de lista |
| 2026-12-25 | Momento forte ganha quadro: ilustração viva de tela cheia atrás da fala (`quadro nome`) | As camadas são pintadas por código e guardadas como imagem em 3840×2160; a gente por cima é a do jogo, então pisca, respira e veste o que estiver vestindo |
| 2026-12-25 | Conteúdo paralelo mora em arquivos `lado_*.txt` e entra nos mapas da história por blocos `em mapa` | Sete frentes mexendo nos mesmos arquivos de ato dariam conflito toda hora. A emenda põe gente e troca cenas sem tocar na grade de ninguém (ver ROTEIRO.md) |
| 2026-12-25 | Missão paralela não tem marcador no mapa nem aviso na tela: começa numa segunda conversa, numa porta que responde, num envelope | Pedido do Pedro: mundo cheio sem interface cheia. Quem conversa duas vezes acha; quem passa direto não perde nada da história |
| 2026-12-25 | A carta para “Um” atravessa o jogo sem ninguém dizer de quem é nem para quem | Combinado com a frente da história, que fecha isso no ato 8. Regras em docs/PARALELO.md |
| 2026-12-25 | Habilidade passiva nasce do que o jogador repete, e já aparece funcionando | Em vez de ensinar uma regra, o jogo repara num hábito que já é da pessoa. Não há nada para escolher nem tela para abrir |
| 2026-12-25 | As vírgulas podem ficar abaixo de zero, com uma caderneta que é a mesma em toda loja | Quem joga vive um número negativo no bolso três atos antes de descer ao Abaixo de Zero. Pagar aumenta a página, então dever também é um jeito de crescer |
| 2026-12-25 | Adereço é de uma pessoa e aparece no desenho dela | Dar um presente e ver o Treze de gorro diz mais do que um número no bolso. A pergunta “com quem fica?” é a única coisa nova na tela, e só na hora em que chega |
| 2026-12-25 | Segurar X apressa o que não é seu: falas e a vez dos outros na luta. Nunca a esquiva nem a mira | Quem já leu ou já viu não espera, e quem está jogando não perde o tempo do golpe |
| 2026-12-25 | Na fuga da cama, soltar a tecla no meio do caminho termina de entrar na faixa | Parar entre duas faixas era apanhar das duas |
| 2026-12-25 | Perseguição se sente no corpo: coração, borda e câmera (`cena/rastro.gd`), sem barra nem aviso | Perigo que se ouve não precisa de medidor |
| 2026-12-25 | Na aula da esquiva, a seta que afunda é a do lado que escapa | Com as quatro piscando à toa, quem ia para o lado errado apanhava em 83 de 600 aulas simuladas; seguindo a seta, em 4 |
| 2026-12-25 | Cada versão sai numa página aberta de downloads, em Releases (autorizado pelo Pedro) | "pode publicar numa pagina aberta sim" |
| 2026-12-25 | Dividir por um número maior que o inimigo é recusado: "Não cabe nem uma vez." | 48 ÷ 65 dava zero e deixava um Resto 48: derrubava qualquer não primo de uma vez, e a luta podia não acabar |
| 2026-12-25 | Jogo salvo até a 0.4.0 mantém a vida de antes até a primeira medida no batente | Sem isso, quem parou logo depois da ponte perdia todas as lutas da estrada |
| 2026-12-25 | A viola do Cinco fora da luta sai no mesmo X da mão esquerda, quando não há ninguém ao alcance | Uma tecla só para a mão: com alguém do lado ela mexe no bolso, sem ninguém ela estala os dedos. Nada novo para decorar |
| 2026-12-25 | Bicho que ouve a viola não começa luta nem esbarrando, e o perigo volta quando a música acaba | Se o toque continuasse valendo, a música só servia em rua larga. Assim ela serve em qualquer lugar e o risco é o relógio |
| 2026-12-25 | Cada pessoa paga a viola uma vez só no jogo (uma vírgula) | Recompensa por tocar em lugar novo sem virar máquina de dinheiro |
- Arte: os quadros do ato 2 (`valsa`, `derivada`, `sobranteZerado`) são de noite sem paleta nova: a noite é a `cor3` de Desparelha misturada com a tinta. O Sobrante zerado aparece sem rosto, e o caminho do cano é uma faixa de papel em branco, sem grade. Número nunca é espelhado num quadro (`vira` só serve para quem é simétrico).
| 2026-12-25 | Poupar gente faz crescer uma colcha, e zerar gente faz nascer uma mania | Os dois jeitos de jogar deixam marca em quem joga, sem placar de bondade e sem ninguém dar lição |
| 2026-12-25 | Música com instrumentos gravados (MuseScore General, MIT; Sonic Pi, CC0) no lugar de só síntese | Soa como gente tocando. Troca a decisão anterior de "nada depende de som de terceiros": a licença permite, e o aviso vai junto do programa em `docs/CREDITOS-SOM.txt` |
| 2026-12-25 | Cada música vem em camadas, e o jogo decide quais soam (`som/maestro.gd`) | Parou de andar, o ritmo recua. O companheiro caiu, o instrumento dele para. Ninguém precisa explicar |
| 2026-12-25 | O assobio é da Una e de mais ninguém | Quem joga passa a ouvi-la antes de ler o nome. A marca `unaCalada` tira ela da música: usar uma vez só, quando doer |
| 2026-12-25 | Lugar pode mudar de música depois de um acontecimento (`Som.MUDA`) | A vila fica mais calada depois da soma, Desparelha fica de luto. O mapa continua com uma música só |
| 2026-12-25 | O cartão de sinal novo mostra a conta sendo feita (`ui/mostra.gd`), sem frase | Regra 1 do TOM: ninguém explica conta. As frases antigas podiam estar num livro didático |
| 2026-12-25 | As dicas escritas das duas primeiras lutas só aparecem para quem fica 9 segundos parado na mesa | A previsão em cima do inimigo já ensina quem está mexendo |
| 2026-12-25 | Nas três primeiras chances de conluio a mesa abre em cima dele, e todo conluio escolhido liga os dois na tela (`luta/elo.gd`) | Dava para passar o jogo sem notar que ele existia |
| 2026-12-25 | Mesa de conta se faz segurando a tecla por um segundo; soltar antes desiste | Mudar quem você é não pode ser um clique distraído |
| 2026-12-25 | Na caixa com espelho, a primeira pancada que ia pegar só o reflexo para o tempo (`sabeVidro`) | Apanhar pelo outro lado da tela parecia defeito |
| 2026-12-25 | Nas três primeiras quedas de cada noite do Pátio, a casa que caiu se parte no primo chamado e no que sobra | Quem cai vê o motivo sem ninguém dizer |
| 2026-12-25 | As dicas de tecla mostram o que a pessoa usa: a última tecla que ela apertou para aquilo, WASD, mouse ou controle (`Controle.nome`, `Tecla`) | Quem joga com Espaço ou só com o mouse lia "Z" e ia procurar. Dispensa uma tela de configurar teclas |
| 2026-12-25 | A cartomante do portão de Parelha lê o tipo do seu número e não repete leitura | É um convite para mexer no próprio valor na mesa ao lado, feito por uma pessoa e não por um aviso. Paga pouco de propósito: a graça é ouvir |
| 2026-12-25 | A `main` só recebe pela fila: etiqueta `fila` no pull request | Com dez frentes e checagem de cinco minutos, uma atropelava a outra, e a `main` ficou sem lutas por uma junção à mão |
| 2026-12-25 | Cada um do grupo tem um jeito no mapa: a Meia passa por fresta, perto do Treze o que está bambo cai, e a ronda tropeça uma vez no azar dele | Quem anda atrás de você passa a servir para alguma coisa fora da luta, e o mundo pode mostrar a porta antes da chave |
| 2026-12-25 | A Meia fica com metade das vírgulas que busca | "Vale um meio, cobra inteiro": a regra é a piada dela, e ensina sozinha por que vestígio e item valem mais numa fresta |
- Arte: quadros do ato 3 (`irmao`, `meioPao`, `fogueiraCama`). O caminho do cano da Derivada é sempre a mesma faixa de papel em branco, em qualquer cidade. O que alguém segura (o meio pão do Dividido) é pintado numa camada acima da gente, com o mesmo paralaxe da camada do chão.
- Arte: efeitos de golpe em `luta/efeitos.gd`. O recorte do sinal entrou no lugar das manchas de tinta quando a conta acerta (um efeito grande por vez); as manchas continuam em quem quebra e em quem se parte. A cor do efeito é a de quem bateu.
| 2026-12-25 | Par que faz conluio junto ganha uma conversa à noite e um nome de dupla sertaneja | A relação entre os companheiros cresce pelo que o jogador faz com eles na luta, e não por escolha em menu |
| 2026-12-25 | O dinheiro que sobra vai para casa, e a Vó responde com receitas que valem para sempre | Gastar vira saudade, e a Vó continua na história depois do prólogo. Os truques ajudam fora da luta, que já está no ponto |
- Arte: quadros do ato 3 (`irmao`, `meioPao`, `fogueiraCama`). O caminho do cano da Derivada é sempre a mesma faixa de papel em branco, em qualquer cidade. O que alguém segura (o meio pão do Dividido) é pintado numa camada acima da gente, com o mesmo paralaxe da camada do chão.
- Arte: efeitos de golpe em `luta/efeitos.gd`. O recorte do sinal entrou no lugar das manchas de tinta quando a conta acerta (um efeito grande por vez); as manchas continuam em quem quebra e em quem se parte. A cor do efeito é a de quem bateu.
| 2026-12-25 | Quem anda 90 segundos sem achar nada novo vê pegadas da Una indo na frente (`nucleo/rumo.gd`, `cena/pegadas.gd`). Passo novo da missão `una` precisa de uma linha em `Rumo.PARA`, ou em `Rumo.SEM` se for de propósito; o `tj` cobra | Ninguém fica preso nem precisa de seta ou mapa na tela, e quem está explorando nunca vê |
| 2026-12-25 | Na luta, um inimigo fala por rodada (a vez passa), reação de testemunha e saída de quem foi igualado não seguram a próxima ação, e Z pula qualquer balão depois de 0,3 s. Medido com `testes/ritmo.gd`: a espera caiu de 5,2 s para 3,7 s por rodada com quatro inimigos | Com muita gente na tela, assistir tomava 42% da luta |
| 2026-12-25 | O jogo novo começa com você dormindo na cama, e o primeiro toque em qualquer direção é levantar (`cena/deitado.gd`) | A primeira coisa que a mão faz no jogo já conta alguma coisa |
| 2026-12-25 | A cartomante do portão de Parelha lê o tipo do seu número e não repete leitura | É um convite para mexer no próprio valor na mesa ao lado, feito por uma pessoa e não por um aviso. Paga pouco de propósito: a graça é ouvir |
| 2026-12-25 | Par que faz conluio junto ganha uma conversa à noite e um nome de dupla sertaneja | A relação entre os companheiros cresce pelo que o jogador faz com eles na luta, e não por escolha em menu |
| 2026-12-25 | Caixote empurrado contra caixote vira um só, com a soma, e não há como desfazer a não ser arrumando a sala inteira (`arruma=1`, ou sair e entrar) | É a regra do mundo ("encostar soma") num objeto. Desfazer um por um viraria menu; a vassoura é uma coisa do mapa, e errar custa dez segundos |
| 2026-12-25 | Empurra-se andando contra o caixote por um instante (0,14 s). Z e clique empurram igual. Não há balão em cima de caixote | O gesto é o de sempre, sem botão novo. O instante de força evita empurrão sem querer de quem só passa raspando |
| 2026-12-25 | As primeiras salas de caixote ficam embaixo da carroça do Vinte, e a tampa só abre depois da mesa de conta | Lugar sem perigo, opcional, logo antes da primeira cidade. Uma novidade por vez: na carroça a novidade é a mesa |
| 2026-12-25 | A vigilância alta só pesa enquanto você for um número do cartaz. Virou outro numa mesa, fiscal não vem atrás, a blitz passa e o preço volta (`nucleo/procurado.gd`) | O disfarce do jogo é o próprio verbo do jogo: mudar de número. Quem está disfarçado fica até mais seguro que quem nunca foi procurado, de propósito: a Régua, olhando para um número, não olha para os outros |
| 2026-12-25 | Ganhar de fiscal disfarçado põe o número novo no cartaz (cabem três) | O disfarce não é passe livre para bater em fiscal. Conta feita em mesa não denuncia: mesa é lugar escondido |
- Arte: quadros do Crivo (`agulhas`, `faltaUm`, `faixaDeLuz`). Multidão em quadro é gente de verdade do jogo em fila (dicionários de Pessoa), não silhueta pintada, quando o número de cada um importa para a cena.
| 2026-12-25 | A primeira vez que dois ponteiros fecham em você, o mundo para com a tecla de atravessar (`TempoDela.fecha`, `sabeFecha`) | Entre dois ponteiros só se sai por dentro, e quem não lembrava do pulo apanhava sem saber por quê |
| 2026-12-25 | Uma escolha só aceita a tecla depois que a mão descansa 0,28 s (`Dialogo._mao_parar`) | Quem passa falas depressa escolhia a primeira resposta sem ler, e há resposta que vira luta |
| 2026-12-25 | A mesa da luta só aceita a tecla depois de subir (0,26 s, `Luta._sem_querer`); número e mouse valem na hora | Quem ainda apertava para desviar gastava a rodada sem ver a mesa |
| 2026-12-25 | Quem zera gente fica com os botões, e o vidro cheio dá tinta | Escolher matar precisa render alguma coisa, senão não é escolha. O peso vem do desenho e do barulho, e não de um castigo |
- Arte: cada cidade ganha um quadro de primeira vista (`desparelhaVista`, `parelhaVista`, `baixaVista`) na cena de chegada. Parelha é pintada em espelho perfeito em torno do meio da tela, menos os números das casas, que nunca espelham.
| 2026-12-25 | Uma escolha só aceita a tecla depois que a mão descansa 0,28 s (`Dialogo._mao_parar`) | Quem passa falas depressa escolhia a primeira resposta sem ler, e há resposta que vira luta |
| 2026-12-25 | O ataque do inimigo toca o acorde da música, no ritmo dela, e cada sinal tem o seu som quando a conta acerta | A caixa de esquiva era muda até alguém apanhar. Agora dá para desviar também de ouvido, e nada novo aparece na tela |
| 2026-12-25 | A Derivada, o irmão do Prefeito e a rua do Crivo se juntando têm música própria. O instante em que alguém vira zero continua em silêncio | A mesma música da máquina nos três atos avisa antes da frase. O silêncio depois é o que dói |
- Arte: quadros ganham `luzes` (brilho chapado que respira ou treme, nunca degradê) e gente que dança. A luz é desenhada pelo jogo por cima da pintura, para a pintura continuar sem animação embutida.
| 2026-12-25 | A mão volta 0,1 s depois que a tela começa a abrir, nas portas sem cena e depois de briga de caminho | Cada porta segurava você 0,7 s, e são quase duzentas; agora segura menos de 0,4 s |
- Arte: a tira com o nome do chefe é filha do fundo da luta, não da tela: passa atrás dos pés de todo mundo e não cobre etiqueta nenhuma. Espera 0,45 s para a tela acabar de abrir.
| 2026-12-25 | Abaixo de zero a Una diz tudo ao contrário, e ninguém no jogo explica (`unaMente`) | A regra do lugar, o avesso, vira voz de personagem. Quem repara usa as falas dela como aviso, e o “não” do leilão só dói depois |
| 2026-12-25 | O gelo aguenta quatro: com o Menos Quatro, um companheiro vai pela margem, e as cenas falam com quem estiver (`nogrupo.x`) | A reserva entra pela história, num lugar seguro, e não por um aviso de menu |
| 2026-12-25 | Em cada uma das três cobranças você escolhe cobrar ou perdoar, e nenhuma resposta é a certa | A pergunta do ato é o que se faz com uma dívida que não é sua. A Menos Cem elogia qualquer resposta, e é isso que incomoda |
| 2026-12-25 | A Conta vale mais para quem zerou mais gente | O jogo se lembra de quantos foram, e agora cobra |
| 2026-12-25 | A queda tem tela própria, de cima para baixo, e vira no zero. A fuga do lago usa a tela da cama, com gelo que escorrega | Cada cena de ação nova muda uma coisa só do que a mão já sabe |
| 2026-12-25 | “Deu nove” fica sem explicação | De menos nove até nove dava dezoito. Quem faz a conta entende sozinho, e o texto fica curto na hora que dói |
- Arte: a Vila do Avesso e a escola do Avesso são a mesma pintura da Vila e da escola do prólogo, espelhada e com a paleta do avesso (`_espelho` em `quadros_1_vila.py`). Ali o que está escrito sai ao contrário de propósito; gente continua sem espelhar.

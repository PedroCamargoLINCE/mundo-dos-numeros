// Prólogo: Vila da Unidade.
const depois = j => j.b('somou');
const antes = j => !j.b('somou');

export const VILA = {
  quarto: {
    nome: 'Sua casa', regiao: 'vila', dentro: true, musica: 'casa', base: '_',
    grade: [
      '!!!!!!!!!',
      '!@_Cc_D@!',
      '!_______!',
      '!m______!',
      '!___i___!',
      '!_______!',
      '!!!!s!!!!',
    ],
    coisas: {
      i: { tipo: 'marca' },
      C: { tipo: 'cama', visual: 'cama' },
      c: { tipo: 'objeto', visual: 'cama', cor: 'cor2', async fala(j) { await j.narra(j.b('somou') ? 'A cama da Una. Você deita a mão no travesseiro e a mão sabe onde ficava o rosto dela.' : 'A cama da Una. Arrumada, o que é suspeito.'); } },
      D: { tipo: 'objeto', visual: 'escrivaninha', async fala(j) { await j.narra('A escrivaninha de vocês. Alguém riscou um + no tampo e depois tentou transformar num gatinho.'); } },
      m: { tipo: 'objeto', visual: 'batente', async fala(j) { await j.narra('No batente há dois riscos para cada ano, sempre na mesma altura.'); await j.lembrar('altura'); } },
      s: { tipo: 'porta', para: ['vila', 'a:b'], visual: 'saida' },
    },
    async aoEntrar(j) {
      if (j.b('acordou')) return;
      j.marcar('acordou');
      await j.narra(
        'Na Vila da Unidade todo mundo sabe o seu lugar. É fácil: está escrito em você.',
        'Você é Um. Mora no começo da Reta, na primeira casa à direita do nada.',
        'Hoje é dia de Contagem. A cama da Una já está vazia.');
      await j.missao('una', 'falarVo');
    },
  },

  vila: {
    nome: 'Vila da Unidade', regiao: 'vila', musica: 'vila', base: '.',
    grade: [
      '^^^^^^^^^^^^N^^^^^^^^^^^^^^',
      '^^^..,.^^^^.:.^^^^..,..^^^^',
      '^,..........:.........*.,^^',
      '^..A.....*..:....B.......^^',
      '^...........:..........*..^',
      '^.........P.:.............^',
      '^...a.....,.:......b..,...^',
      '^...:::::::::::::::::.....^',
      '^,......:.......:.......,.^',
      '^.*.....:..7..q.:....*....^',
      '^.......:.......:.........^',
      '^.C.....:...M...:.D.......^',
      '^.......:.......:.........^',
      '^.......:..4f6..:.........^',
      '^...c...:.......:...d..Q..^',
      '^...:::::::::::::::::.....^',
      '^..3.....,..:......,...x..^',
      '^""""""|....:....|""""""".^',
      '^""""""|..R.:.8..|""""""".^',
      '^||||||||...:...||||||||||^',
      '~~~~~~~~~#..:..#~~~~~~~~~~~',
      '~~~~~~~~~###G###~~~~~~~~~~~',
      '~~~~~~~~~~~#S#~~~~~~~~~~~~~',
    ],
    coisas: {
      N: { tipo: 'porta', para: ['pomar', 'S:c'], visual: 'trilha',
        async trancada(j) { await j.fala('voce', 'O pomar. Antes é melhor falar com a Vó.'); } },
      S: { tipo: 'porta', para: ['ponte', 'N:b'], visual: 'trilha', chao: '=' },
      A: { tipo: 'casa', w: 4, h: 4, cor: 'cor1', placa: '1' },
      a: { tipo: 'porta', para: ['quarto', 's:c'] },
      B: { tipo: 'casa', w: 5, h: 4, cor: 'cor2', placa: '9' },
      b: { tipo: 'porta', para: ['casaVo', 's:c'] },
      C: { tipo: 'casa', w: 5, h: 4, cor: 'cor2', placa: 'PÃO' },
      c: { tipo: 'porta', para: ['padaria', 's:c'] },
      D: { tipo: 'casa', w: 5, h: 4, cor: 'cor1', placa: 'CORREIO' },
      d: { tipo: 'porta', para: ['vila', 'd:b'], async trancada(j) { await j.narra('Na porta do correio: “Fechado para a Contagem. Cartas para endereços negativos não serão entregues.”'); } },
      M: { tipo: 'objeto', visual: 'mesaQuebrada', async fala(j) {
        await j.narra('Uma mesa de pedra partida ao meio, no centro da praça. A placa diz: “Aqui se fazia o que não se faz mais.”');
        if (j.b('caderno')) await j.narra('No caderno da Una há um desenho desta mesa inteira. Embaixo: “todo mundo em volta, rindo”.');
      } },
      P: { tipo: 'cartaz', texto: '“CADA NÚMERO NO SEU LUGAR.” Embaixo, o retrato do Infinito: um oito deitado, de olhos fechados.' },
      Q: { tipo: 'cartaz', texto: '“SOMOU, SUMIU. Viu alguém operando? Avise a Régua.” Alguém desenhou um bigode no retrato do Infinito.' },
      R: { tipo: 'cartaz', texto: '“DOIS VIRAM UM. UM VIRA NENHUM. Denuncie.” A conta do cartaz está errada, mas apontar isso também é crime.' },
      7: { tipo: 'npc', valor: 7, nome: 'Seu Sete', cor: 'cor3', acessorio: 'bigode', async fala(j, c) {
        const m = j.e.missoes.fila;
        if (m === 'entregar') {
          await j.fala(c, 'Meu tracinho! Sem ele todo mundo me confunde com um Um muito inclinado.');
          j.e.itens.tracinho = 0; delete j.e.itens.tracinho;
          await j.missao('fila', 'feita');
          return j.fala(c, 'Toma. É um vestígio meu. Não pergunte como um velho honesto tem um.');
        }
        if (m === 'feita') return j.fala(c, j.b('somou') ? 'Dois, né? Conheci um Dois. Dançava muito. Sempre acompanhado.' : 'Fila boa é fila em que eu já estou sentado.');
        if (m === 'achar') return j.fala(c, 'Deve ter caído no pomar, perto das pedras. É um tracinho desse tamanho. Do meu tamanho, quer dizer.');
        await j.fala(c, 'Estou na fila da Contagem desde ontem. Sou primo, sabia? O pessoal da cidade morre de medo de primo. Aqui só me pedem para segurar a escada.');
        await j.fala(c, 'E perdi o meu tracinho, este do meio. Sem ele o fiscal vai achar que sou Um.');
        if (await j.escolha(c, 'Você que é jovem não quer procurar no pomar para mim?', ['Procuro, sim', 'Agora não']) === 0) await j.missao('fila', 'achar');
      } },
      q: { tipo: 'npc', valor: 1, nome: 'Um do Correio', cor: 'cor2', acessorio: 'mochila', se: j => !j.b('conheceuVoDois'), async fala(j, c) {
        if (depois(j)) { await j.fala(c, 'Bom dia, moça. Moço. Dois. Perdão, não conheço nenhum Dois por aqui.'); return j.fala('voce', '(Vocês almoçaram juntos ontem.)'); }
        await j.fala(c, 'Eu sou o Um do Correio. Não confunda com o Um da Padaria, nem com você, nem com a sua irmã.', 'Falando nisso, chegou carta para “Um”. Entreguei para onze pessoas e nenhuma era.');
      } },
      3: { tipo: 'npc', valor: 3, nome: 'Três', cor: 'cor3', acessorio: null, crianca: true, async fala(j, c) {
        const m = j.e.missoes.cartazes, n = ['P', 'Q', 'R'].filter(k => j.b('cartaz:vila:' + k)).length;
        if (m === 'arrancar' && n === 3) { await j.fala(c, 'TODOS? Você arrancou TODOS?', 'Eu te dou isto. Achei. Não conta para a minha mãe, ela é Quatro e fica quadrada de raiva.'); return j.missao('cartazes', 'feita'); }
        if (m === 'arrancar') return j.fala(c, `Faltam ${3 - n}. Eu conto baixinho, porque contar alto é quase somar.`);
        if (m === 'feita') return j.fala(c, 'Quando eu crescer quero ser Quatro. Minha mãe disse para nunca falar isso na rua.');
        await j.fala(c, 'Não gosto desses cartazes. O oito dormindo fica me olhando de olho fechado.');
        if (await j.escolha(c, 'Você tem coragem de arrancar os três?', ['Tenho', 'Melhor não']) === 0) await j.missao('cartazes', 'arrancar');
      } },
      4: { tipo: 'npc', valor: 4, nome: 'Dona Quatro', cor: 'cor1', acessorio: 'coque', async fala(j, c) {
        await j.fala(c, depois(j) ? 'Você é de fora? Cuidado, hoje sumiram dois Uns. Dois de uma vez. Coitada da Nove.' : 'Endireite as costas, menino. Menina. Um. Na Contagem quem fica torto conta como sete.');
      } },
      6: { tipo: 'npc', valor: 6, nome: 'Seis', cor: 'cor2', async fala(j, c) {
        await j.fala(c, depois(j) ? 'Par? Que alegria ver um par novo! Quer dizer. Que normal. Pares aparecem o tempo todo, do nada. Não aparecem?' : 'Dizem que na cidade dos pares ninguém dorme sozinho. Aqui eu divido a casa com um Resto. Ele não paga aluguel.');
      } },
      f: { tipo: 'npc', valor: 5, nome: 'Dona Cinco', cor: 'cor3', acessorio: 'oculos', async fala(j, c) {
        await j.fala(c, depois(j) ? 'O fiscal passou gritando que sumiram dois Uns. E ali na ponte, disse, só passa par.' : 'Tenho um sobrinho violeiro em Desparelha. Cinco também. Se um dia for lá, diga que a tia pediu para ele aprender uma valsa.');
      } },
      8: { tipo: 'npc', valor: 8, nome: 'Fiscal Oito', cor: 'regua', acessorio: 'quepe', se: antes, async fala(j, c) {
        await j.fala(c, 'Um. Nascido Um, residente no lugar Um. Confere.', 'Falta outra Um. Igual a você. Quando ela aparecer, diga que atraso também é uma forma de sair do lugar.');
      } },
      x: { tipo: 'item', vestigio: 1, visual: 'vestigio', texto: 'Um borrão de tinta no formato de um 1, entre os canteiros. É um *vestígio*: o que fica quando alguém opera. Aqui, na vila?' },
      G: { tipo: 'portao', regra: 'par', chao: '=', async fala(j) { await j.narra('O portão da ponte lê você: *Um*. Na placa, “só pares”. A tranca nem se mexe.'); } },
    },
  },

  casaVo: {
    nome: 'Casa da Vó Nove', regiao: 'vila', dentro: true, musica: 'casa', base: '_',
    grade: [
      '!!!!!!!!!!',
      '!@@_9__K@!',
      '!________!',
      '!__tT____!',
      '!________!',
      '!_______l!',
      '!!!!s!!!!!',
    ],
    coisas: {
      s: { tipo: 'porta', para: ['vila', 'b:b'], visual: 'saida' },
      K: { tipo: 'objeto', visual: 'fogao', async fala(j) { await j.narra('Uma panela de sopa de letrinhas. A Vó cata as letras e deixa os numerinhos.'); } },
      t: { tipo: 'objeto', visual: 'mesa', async fala(j) { await j.narra('Três pratos na mesa. Um deles já frio.'); } },
      T: { tipo: 'objeto', visual: 'mesa', async fala(j) { await j.narra('Três pratos na mesa. Um deles já frio.'); } },
      l: { tipo: 'cama', visual: 'poltrona' },
      9: { tipo: 'npc', valor: 9, nome: 'Vó Nove', cor: 'cor2', acessorio: 'coque', async fala(j, c) {
        if (!j.b('somou')) {
          if (!j.b('falouVo')) {
            j.marcar('falouVo'); j.marcar('aberta:vila:N');
            await j.fala(c, 'Chegou um só. Cadê a outra?');
            await j.fala('voce', 'Achei que estivesse aqui.');
            await j.fala(c, 'A Contagem é ao meio-dia. Se faltar um Um, a Régua revira esta vila casa por casa. E a minha tem gaveta que é melhor não abrir.',
              'Ela anda indo ao pomar. Acha que eu não vejo a barra da saia suja de tinta.');
            await j.missao('una', 'procurar');
            return j.fala(c, 'Vá buscar a sua irmã. E pise leve: tem Resto solto por lá.');
          }
          return j.fala(c, 'No pomar, ao norte. Siga a trilha, e não deixe a comida esfriar mais.');
        }
        if (!j.b('caderno')) {
          await j.fala(c, 'Boa tarde. A senhora… o senhor… Perdão, não recebo visita hoje. Estou esperando dois…');
          await j.fala('voce', 'Vó. Sou eu.');
          await j.fala(c, '…', 'Esse lenço fui eu que tricotei.', 'Senta. Senta antes que eu caia.');
          await j.fala('voce', 'A gente somou, Vó. O fiscal chegou, ela me deu a mão, e depois só tinha eu. A Una morreu?');
          await j.fala(c, 'É o que eles ensinam. “Somou, sumiu.” Eu ouvi isso a vida inteira de gente que nunca abriu um número para olhar.',
            'Presta atenção. Eu sou Nove. Se você procurar direito, dentro de mim tem três vezes o Três. Tem um Oito e um Um. Ninguém sumiu. Está todo mundo aqui, apertado, dando palpite.');
          await j.fala('voce', 'Então ela está aqui dentro.');
          await j.fala(c, 'Está. O difícil é tirar um sem perder o outro. Menos é um sinal bruto: ele corta, não separa.',
            'No tempo da Tabuada havia uma conta para isso. Trazia de volta quem tinha sido desfeito. Chamavam de *Integral*. Se alguém ainda souber fazer, não mora em vila.');
          await j.narra('A Vó abre a gaveta que era melhor não abrir. Dentro, o caderno da Una e um pedaço de giz.');
          await j.fala(c, 'Ela esqueceu aqui ontem. Ou deixou. Com aquela menina nunca se sabe.');
          j.marcar('caderno'); j.e.itens.caderno = 1;
          await j.ui.efeito('pegou', { item: 'caderno' });
          await j.fala(c, 'E tem um sinal que nem ela tinha. O mais proibido de todos. Dois riscos do mesmo tamanho, um em cima do outro.',
            'Somar é crime. Dizer que dois números são *iguais*, minha criança, é heresia. Porque aí para que serve a fila?');
          j.e.podeIgualar = true;
          await j.ui.efeito('aprendeu', { sinal: '=' });
          await j.fala(c, 'Quando alguém na sua frente tiver o mesmo valor que você, não bata. Mostre o =. A pessoa se enxerga. Quase ninguém continua brigando depois de se enxergar.');
          const { guardarVestigio } = await import('../../nucleo/estado.js');
          guardarVestigio(j.e, 3, 1); guardarVestigio(j.e, 1, 1);
          await j.narra('Você ganhou um vestígio de 3 e um de 1.');
          await j.fala(c, 'A ponte só abre para par. Engraçado, não é? Fizeram a lei para ninguém virar outra coisa e puseram uma porta que só abre para quem virou.',
            'Vá para Desparelha. Pergunte pelos *Sinais*. E coma alguma coisa.');
          j.e.itens.pao = (j.e.itens.pao ?? 0) + 2;
          await j.narra('Dois pães na chapa, embrulhados num cartaz da Régua.');
          j.marcar('conheceuVoDois');
          return j.missao('una', 'ponte');
        }
        await j.fala(c, 'A ponte fica ao sul. Se o fiscal estiver lá, lembre: ele também é filho de alguém. De dois Quatros, se bem me lembro.');
      } },
    },
  },

  padaria: {
    nome: 'Padaria', regiao: 'vila', dentro: true, musica: 'casa', base: '_',
    grade: [
      '!!!!!!!!!',
      '!@@_p_@@!',
      '!&&&&&&_!',
      '!_______!',
      '!_____z_!',
      '!!!!s!!!!',
    ],
    coisas: {
      s: { tipo: 'porta', para: ['vila', 'c:b'], visual: 'saida' },
      p: { tipo: 'loja', valor: 1, nome: 'Um da Padaria', cor: 'cor1', acessorio: 'avental', vende: ['pao', 'cafe'],
        async ola(j, c) { await j.fala(c, j.b('somou') ? 'Bem-vindo, forasteiro. Dois pães? Todo Dois pede dois pães.' : 'Bom dia, Um! Um pão? Todo Um pede um pão.'); } },
      z: { tipo: 'npc', valor: 2, nome: 'Dois', cor: 'cor3', acessorio: 'chapeu', async fala(j, c) {
        if (j.b('somou')) return j.fala(c, 'Opa. Outro Dois. Que esquisito, me olhar assim de frente.', 'Você não tem uma sensação, às vezes, de estar acompanhado?');
        await j.fala(c, 'Eu sou par e sou primo. O único. Num lado me chamam de traidor, no outro de vira-casaca. Aqui me chamam de freguês, então eu fico aqui.');
      } },
    },
  },
};

export const POMAR = {
  pomar: {
    nome: 'Pomar das Árvores de Fatores', regiao: 'pomar', musica: 'pomar', base: '.',
    grade: [
      '^^^^^^^^^^^^^^^^^^^^',
      '^^^^^^.E....^^^^^^^^',
      '^^^^^^......^^^^^^^^',
      '^^^^^^......^^^^^^^^',
      '^^^^^^..e...^^^^^^^^',
      '^^^^^...:....^^^^^^^',
      '^^^^....:..,...^^^^^',
      '^^^..5..:....%..^^^^',
      '^^^.....::.......^^^',
      '^^^^^^...:..6....^^^',
      '^^^^^^^^.:....^..^^^',
      '^^^^^^^^.::......^^^',
      '^^.o..^^^.:...^^^^^^',
      '^^.....,..:..^^^^^^^',
      '^^^..4....:.,...^^^^',
      '^^^^^.....:......^^^',
      '^^^^^^^^..::..3...^^',
      '^^^^^^^^^..:....%m^^',
      '^^%t...^^..:...^^^^^',
      '^^^.....2..:..^^^^^^',
      '^^^^....:::::.^^^^^^',
      '^^^^^^..:..^^^^^^^^^',
      '^^^^^^^.:.^^^^^^^^^^',
      '^^^^^^^.g.^^^^^^^^^^',
      '^^^^^^^.:.^^^^^^^^^^',
      '^^^^^^^^S^^^^^^^^^^^',
    ],
    coisas: {
      S: { tipo: 'porta', para: ['vila', 'N:b'], visual: 'trilha' },
      E: { tipo: 'casa', w: 4, h: 4, cor: 'cor3', placa: 'ESCOLA', velha: true },
      e: { tipo: 'porta', para: ['escola', 's:c'], async trancada(j) { await j.narra('A escola velha. A porta está encostada, mas lá dentro alguém cochicha.'); } },
      g: { tipo: 'gatilho', se: j => !j.b('achouUna'), chao: ':', async quando(j) {
        j.marcar('achouUna');
        await j.narra('Alguma coisa se mexe na trilha. Parece um 1 que alguém começou a desenhar e largou no meio.');
        await j.fala({ nome: 'Una', valor: 1, visual: 'una' }, 'Não corre! Resto sente cheiro de pressa.');
        await j.narra('A Una desce de uma árvore com tinta até os cotovelos.');
        await j.entrarNoGrupo('una');
        await j.fala('una', 'Olha bem para ele. Quanto ele vale?');
        await j.fala('voce', 'Um. Feito a gente.');
        await j.fala('una', 'Então faz assim com o dedo, no ar. Um risco deitado.');
        await j.aprender('−');
        await j.fala('una', 'Um *menos* um. Escolhe o sinal e toca nele. Confia.');
        await j.batalhar({ inimigos: ['resto@1'], fuga: false, tutorial: 'menos' });
        await j.fala('voce', 'Una, isso é uma operação. Isso é CRIME.');
        await j.fala('una', 'É. E você fez direitinho.', 'Este mundo era cheio de sinais. A gente vive num caderno de onde apagaram as contas e deixaram só os números. Não te dá aflição?');
        await j.fala('voce', 'A Vó está chamando. Tem Contagem.');
        await j.fala('una', 'Antes vem ver uma coisa. É na escola velha, no fundo do pomar. Cinco minutos.', 'E se aparecer um grandão, tem o outro sinal. Um risco em pé em cima do deitado.');
        await j.aprender('+');
        await j.missao('una', 'escola'); j.marcar('aberta:pomar:e');
      } },
      2: { tipo: 'bicho', luta: ['resto@2'], valor: 2, visual: 'resto' },
      3: { tipo: 'bicho', luta: ['resto@2', 'resto@1'], valor: 2, visual: 'resto' },
      4: { tipo: 'bicho', luta: ['resto@3'], valor: 3, visual: 'resto' },
      5: { tipo: 'bicho', luta: ['resto@3', 'resto@2'], valor: 3, visual: 'resto' },
      6: { tipo: 'bicho', luta: ['restao@5'], valor: 5, visual: 'resto', manso: true },
      t: { tipo: 'item', visual: 'tracinho', se: j => j.e.missoes.fila === 'achar', item: 'tracinho', texto: 'Um tracinho deitado, muito digno, entre as pedras. É do Seu Sete.', async depois(j) { await j.missao('fila', 'entregar'); } },
      m: { tipo: 'item', visual: 'memoria', memoria: 'pomar' },
      o: { tipo: 'item', visual: 'vestigio', vestigio: 2, texto: 'Um *vestígio* de 2, preso numa teia. Na luta, um vestígio serve no lugar do seu valor. Uma vez só.' },
    },
  },

  escola: {
    nome: 'Escola da Tabuada', regiao: 'pomar', dentro: true, musica: 'escola', base: '_',
    grade: [
      '!!!!!!!!!!!',
      '!@__LLL__@!',
      '!_________!',
      '!____X____!',
      '!_________!',
      '!_c_c_c_c_!',
      '!_________!',
      '!_c_k_c_c_!',
      '!_________!',
      '!!!!!s!!!!!',
    ],
    coisas: {
      s: { tipo: 'porta', para: ['pomar', 'e:b'], visual: 'saida', async trancada(j) { await j.fala('una', 'Espera, você ainda não viu a mesa!'); } },
      L: { tipo: 'objeto', visual: 'lousa', async fala(j) { await j.narra('Na lousa, meio apagado: “1 × 1 = 1”. “2 × 1 = 2”. “3 × 1 =”. A aula parou aí.'); } },
      c: { tipo: 'objeto', visual: 'carteira', async fala(j) { await j.narra('Uma carteira pequena, com o tampo riscado de contas. Alguém colou na prova. A cola estava certa.'); } },
      k: { tipo: 'objeto', visual: 'carteira', async fala(j) { await j.narra('Esta carteira tem um recado entalhado.'); await j.lembrar('recado'); } },
      X: { tipo: 'objeto', visual: 'mesaConta', async fala(j) { await (j.b('somou') ? j.narra('A mesa de conta. O + do tampo está quente.') : aSoma(j)); } },
    },
  },
};

async function aSoma(j) {
  await j.narra('No meio da sala, uma mesa de pedra inteira. No tampo, dois lugares para as mãos e, entre eles, um + gasto de tanto uso.');
  await j.fala('una', 'É uma mesa de conta. Uma de verdade. A última, eu acho.', 'Sabe o que eu li? Que não sumia ninguém. Que as pessoas somavam e *continuavam*. Iam juntas para casa.');
  await j.fala('voce', 'E quem escreveu isso?');
  await j.fala('una', 'Não sei. A assinatura era um sinal.');
  await j.ui.efeito('tremor');
  const oito = { nome: 'Fiscal Oito', valor: 8, cor: 'regua', acessorio: 'quepe' };
  await j.fala(oito, 'Pela Lei do Lugar! Dois Uns fora da fila e uma mesa em funcionamento. Ninguém se mexe. Ninguém se SOMA.');
  await j.fala('una', 'A janela tem grade. A porta tem fiscal.', 'Um. Olha para mim. Ele está procurando dois Uns.');
  const r = await j.escolha('una', 'Me dá a mão.', ['Dar a mão', 'E se a gente sumir?']);
  if (r === 1) { j.marcar('hesitou'); await j.fala('una', 'Então some comigo. Melhor do que sumir de medo.', 'Mas eu não acho que some. Acho que *soma*.'); }
  await j.narra('Você põe a mão na pedra. Ela põe a dela. O + acende.');
  await j.ui.efeito('soma');
  j.marcar('somou'); j.sairDoGrupo('una');
  await j.mudarValor(2, { base: true });
  await j.narra('Silêncio.', 'Do outro lado da mesa não tem ninguém.');
  await j.fala('voce', 'Una?');
  await j.fala(oito, 'Parados! Vocês d…', '…', 'Quem é você?');
  await j.fala('voce', '…');
  await j.fala(oito, 'Dois. Número par. Sem ocorrências.', 'O senhor viu passar dois Uns? Mais ou menos desta altura, juntos, com cara de crime?');
  const f = await j.escolha('voce', '', ['“Não vi nenhum Um.”', '“Eles saíram pela janela.”', 'Ficar em silêncio']);
  await j.fala(oito, ['Nenhum. Estranho. Eu ouvi dois.', 'Tem grade na janela. Devem ser finos. Uns são finos.', 'Está em choque. Compreensível. Uns causam isso.'][f]);
  await j.fala(oito, 'Circulando, cidadão. E parabéns por ser par. Mantenha-se assim.');
  await j.narra('Ele procura duas pessoas. Você é uma só. Pela primeira vez na vida a lei funcionou a seu favor.');
  j.marcar('aberta:escola:s');
  await j.missao('una', 'voltar');
}

export const PONTE = {
  ponte: {
    nome: 'Ponte da Primeira Casa', regiao: 'vila', musica: 'vila', base: '=',
    grade: [
      '~~~~~~#N#~~~~~~',
      '~~~~~~|=|~~~~~~',
      '~~~~~~|=|~~~~~~',
      '~~~~~~|=|~~~~~~',
      '~~~~~|===|~~~~~',
      '~~~~~|=8=|~~~~~',
      '~~~~~|gGg|~~~~~',
      '~~~~~~|=|~~~~~~',
      '~~~~~~|=|~~~~~~',
      '~~~~~~|=|~~~~~~',
      '#####.|=|.#####',
      '^^^^^..:..^^^^^',
      '^^^^...:...^^^^',
      '^^^.,..F..,.^^^',
      '^^^^...S...^^^^',
      '^^^^^^^^^^^^^^^',
    ],
    coisas: {
      N: { tipo: 'porta', para: ['vila', 'S:c'], visual: 'trilha', chao: '=' },
      8: { tipo: 'npc', valor: 8, nome: 'Fiscal Oito', cor: 'regua', acessorio: 'quepe', se: j => !j.b('venceuOito'), async fala(j) { await fiscalNaPonte(j); } },
      G: { tipo: 'gatilho', se: j => !j.b('venceuOito'), async quando(j) { await fiscalNaPonte(j); } },
      g: { tipo: 'gatilho', se: j => !j.b('venceuOito'), async quando(j) { await fiscalNaPonte(j); } },
      F: { tipo: 'placa', visual: 'placa', chao: ':', async fala(j) { await j.narra('“DESPARELHA, 3 léguas. PARELHA, 4 léguas. ABAIXO DE ZERO: não vá.”'); } },
      S: { tipo: 'porta', para: ['fimEtapa', 'i'], visual: 'trilha', chao: ':' },
    },
  },
  fimEtapa: {
    nome: 'Estrada da Reta', regiao: 'vila', musica: 'escola', base: '.',
    grade: ['^^^^^^^', '^..i..^', '^.....^', '^^^S^^^'],
    coisas: { i: { tipo: 'marca' }, S: { tipo: 'porta', para: ['ponte', 'S:c'], visual: 'trilha' } },
    async aoEntrar(j) { await j.narra('Fim do prólogo. A estrada para Desparelha ainda está sendo construída.', 'O jogo foi salvo aqui. Quando a próxima parte sair, você continua deste ponto.'); j.marcar('fimPrologo'); },
  },
};

async function fiscalNaPonte(j) {
  if (j.b('venceuOito')) return;
  const c = j.coisa('8');
  if (!j.b('oitoPonte')) {
    j.marcar('oitoPonte');
    await j.fala(c, 'Ah. O Dois da escola.', 'Fiquei pensando numa coisa. Entrei naquela sala atrás de um Um e de outro Um. E encontrei um Dois.');
    await j.fala('voce', 'Coincidência.');
    await j.fala(c, 'Fui até contar nos dedos. Escondido.', 'O senhor está preso por ser um *resultado*.');
  } else await j.fala(c, 'De novo o senhor. O regulamento permite que eu também tente de novo.');
  j.caiu = false;
  const r = await j.batalhar({ inimigos: ['oito'], chefe: true, musica: 'chefe', tutorial: j.b('dicaIgual') ? null : 'igual' });
  j.marcar('dicaIgual');
  if (r !== 'vitoria') return;
  j.marcar('venceuOito');
  await j.fala(c, 'O que… o que foi isso? Por um instante eu olhei para o senhor e era *eu*.', 'Eu tinha uma irmã. Não. O senhor é que tinha.', 'Isso não vai constar do relatório.');
  await j.narra('O fiscal ajeita o quepe do lado errado e vai embora pela ponte, contando os próprios passos.');
  await j.missao('una', 'estrada');
}

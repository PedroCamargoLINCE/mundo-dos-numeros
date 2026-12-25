// Quem se enfrenta. Um texto no formato "tipo@valor" troca só o valor.
import { num } from '../nucleo/numero.js';

export const BICHOS = {
  resto: { nome: 'Resto', valor: 1, visual: 'resto', resto: true, xp: 2, virgulas: 2, padrao: ['atacar'], sobre: 'O que sobra quando uma conta não fecha. Não tem facção nem nome, só fome.' },
  restao: { nome: 'Restão', valor: 7, visual: 'resto', resto: true, xp: 6, virgulas: 6, padrao: ['atacar', { t: 'operar', sinal: '+', com: 1 }], sobre: 'Vários Restos que se juntaram. Continuam com fome.' },
  fiscalSeis: { nome: 'Fiscal Seis', valor: 6, acessorio: 'quepe', cor: 'regua', xp: 7, padrao: ['atacar', { t: 'fechar', sinal: '−' }], sobre: 'Agente da Régua. Mede tudo, até o silêncio.' },
  oito: {
    nome: 'Fiscal Oito', valor: 8, acessorio: 'quepe', cor: 'regua', forca: 1.15, xp: 16, virgulas: 8, regras: { naoZera: true },
    padrao: [
      { t: 'atacar', fala: 'Cada número no seu lugar!' },
      { t: 'operar', sinal: '+', com: 1, fala: 'Isto não é uma operação. É um… reforço regulamentar.' },
      'atacar',
      { t: 'fechar', sinal: '−', fala: 'Artigo primeiro: ninguém tira nada de ninguém.' },
    ],
    aoMudar(b, i, antes, ev) {
      if (i.valor.n !== 0) return;
      i.valor = num(8);
      ev.push({ t: 'disse', uid: i.uid, texto: 'Zerar um fiscal? O regulamento não prevê. Então não aconteceu.' });
      ev.push({ t: 'cresceu', uid: i.uid, sinal: '+', com: num(8), antes: num(0), depois: num(8) });
    },
    sobre: 'Correto, orgulhoso e com medo de altura. Dorme de lado e sonha que é outra coisa.',
  },
};

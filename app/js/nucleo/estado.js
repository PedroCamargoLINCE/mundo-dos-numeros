// O que se salva. Só dados simples, para caber em texto.
import { num, chave } from './numero.js';
import { HEROIS } from '../dados/herois.js';

export const VERSAO = 1;
export const LUGAR = 'mundo-dos-numeros/salvo';

export function novoEstado() {
  return {
    v: VERSAO, valor: '1', valorBase: '1', nivel: 1, xp: 0, virgulas: 0, vigilancia: 0,
    grupo: ['voce'], reserva: [], vida: { voce: vidaMax('voce', 1) },
    sinais: [], podeIgualar: false, podeConluio: false,
    vestigios: {}, itens: {}, bandeiras: {}, vencidos: {}, missoes: {}, memorias: [], codice: {},
    mapa: 'quarto', x: 0, y: 0, dir: 'b', descanso: null,
    zerados: 0, igualados: 0, contas: 0, valores: ['1'], passos: 0, tempo: 0,
    ajustes: { musica: 0.6, efeitos: 0.8, texto: 1, rapido: false },
  };
}

export function vidaMax(id, nivel) { return 16 + (HEROIS[id]?.vida ?? 0) + nivel * 4; }
export const tintaMax = nivel => 8 + Math.floor(nivel / 2);
export const ganhoTinta = nivel => 3 + Math.floor(nivel / 5);
export const xpPara = nivel => 8 + nivel * nivel * 4;

export function valorDe(e, id) { return num(id === 'voce' ? e.valor : HEROIS[id].valor); }

export function guardarVestigio(e, v, q = 1) {
  const k = chave(v);
  e.vestigios[k] = (e.vestigios[k] ?? 0) + q;
  if (e.vestigios[k] <= 0) delete e.vestigios[k];
}

/** Soma experiência; devolve os níveis ganhos. */
export function ganharXp(e, xp) {
  e.xp += xp; let subiu = 0;
  while (e.xp >= xpPara(e.nivel)) { e.xp -= xpPara(e.nivel); e.nivel++; subiu++; }
  if (subiu) for (const id of [...e.grupo, ...e.reserva]) e.vida[id] = vidaMax(id, e.nivel);
  return subiu;
}

export function curar(e) { for (const id of [...e.grupo, ...e.reserva]) e.vida[id] = vidaMax(id, e.nivel); }

export function vigiar(e, q) { e.vigilancia = Math.max(0, Math.min(100, e.vigilancia + q)); }

export const paraTexto = e => JSON.stringify(e);
export function deTexto(t) {
  const lido = JSON.parse(t);
  if (!lido || typeof lido !== 'object' || lido.v > VERSAO || !lido.mapa) throw new Error('Este código não é de um jogo salvo.');
  const base = novoEstado();
  return { ...base, ...lido, v: VERSAO, ajustes: { ...base.ajustes, ...lido.ajustes } };
}

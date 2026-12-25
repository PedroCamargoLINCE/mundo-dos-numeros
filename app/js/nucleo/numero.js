// Aritmética exata do mundo. Um número é uma fração n/d já simplificada, com d > 0.
// Nada aqui sabe de tela: é testado sozinho em testes/numero.test.mjs.

export const LIMITE = 9999; // acima disso o mundo recusa a conta

const mdc = (a, b) => { a = Math.abs(a); b = Math.abs(b); while (b) [a, b] = [b, a % b]; return a || 1; };

/** Cria um número a partir de inteiro, [n, d], "n/d" ou outro número. */
export function num(a, d = 1) {
  if (a && typeof a === 'object' && 'n' in a) return a;
  if (Array.isArray(a)) return num(a[0], a[1] ?? 1);
  if (typeof a === 'string') { const [x, y] = a.replace('−', '-').split('/'); return num(Number(x), y ? Number(y) : 1); }
  if (!Number.isInteger(a) || !Number.isInteger(d)) throw new Error(`número inválido: ${a}/${d}`);
  if (d === 0) throw new Error('divisão por zero');
  if (d < 0) { a = -a; d = -d; }
  const g = mdc(a, d);
  return Object.freeze({ n: a === 0 ? 0 : a / g, d: d / g });
}

export const real = v => { v = num(v); return v.n / v.d; };
export const igual = (a, b) => { a = num(a); b = num(b); return a.n === b.n && a.d === b.d; };
export const chave = v => { v = num(v); return v.d === 1 ? String(v.n) : `${v.n}/${v.d}`; };
/** Texto para a tela, com o sinal de menos tipográfico. */
export const texto = v => chave(v).replace('-', '−');

export const ehInteiro = v => num(v).d === 1;
export const ehPar = v => ehInteiro(v) && Math.abs(num(v).n) % 2 === 0;
export const ehImpar = v => ehInteiro(v) && Math.abs(num(v).n) % 2 === 1;
export const ehNegativo = v => num(v).n < 0;
export function ehPrimo(v) {
  v = num(v);
  if (v.d !== 1 || v.n < 2) return false;
  for (let i = 2; i * i <= v.n; i++) if (v.n % i === 0) return false;
  return true;
}
export function ehQuadrado(v) {
  v = num(v);
  if (v.d !== 1 || v.n < 1) return false;
  return Math.round(Math.sqrt(v.n)) ** 2 === v.n;
}
export function fatores(v) {
  let n = Math.abs(num(v).n); const f = [];
  for (let i = 2; i * i <= n; i++) while (n % i === 0) { f.push(i); n /= i; }
  if (n > 1) f.push(n);
  return f;
}

/** Facções a que um valor pertence, da mais marcante para a mais comum. */
export function faccoes(v) {
  v = num(v);
  if (v.n === 0) return ['zero'];
  const f = [];
  if (v.d !== 1) f.push('partidos');
  if (v.n < 0) f.push('negativos');
  if (ehPrimo(v)) f.push('primos');
  if (ehQuadrado(v) && v.n > 1) f.push('quadrados');
  if (v.d === 1) f.push(ehPar(v) ? 'pares' : 'impares', 'inteiros');
  return f;
}

export const NOME_FACCAO = {
  zero: 'Sem facção', partidos: 'Partidos', negativos: 'Negativos', primos: 'Primos',
  quadrados: 'Quadrados', pares: 'Pares', impares: 'Ímpares', inteiros: 'Inteiros', irracionais: 'Irracionais',
};

export const SINAIS = ['+', '−', '×', '÷', '^', '√'];

/**
 * Faz a conta "a sinal b". Devolve { ok, valor, resto } ou { ok: false, motivo }.
 * A divisão entre inteiros que não fecha devolve o quociente e o resto, a menos que exata = true.
 */
export function operar(a, sinal, b, { exata = false } = {}) {
  a = num(a); b = num(b);
  let r, resto = null;
  if (sinal === '+') r = [a.n * b.d + b.n * a.d, a.d * b.d];
  else if (sinal === '−') r = [a.n * b.d - b.n * a.d, a.d * b.d];
  else if (sinal === '×') r = [a.n * b.n, a.d * b.d];
  else if (sinal === '÷') {
    if (b.n === 0) return { ok: false, motivo: 'Ninguém divide por zero. Foi assim que o mundo rasgou.' };
    if (!exata && a.d === 1 && b.d === 1 && a.n % b.n !== 0) {
      const q = Math.trunc(a.n / b.n);
      r = [q, 1]; resto = num(a.n - q * b.n);
    } else r = [a.n * b.d, a.d * b.n];
  } else if (sinal === '^') {
    if (b.d !== 1 || Math.abs(b.n) > 12) return { ok: false, motivo: 'Esse expoente não cabe aqui.' };
    if (a.n === 0 && b.n <= 0) return { ok: false, motivo: 'Zero não aguenta esse expoente.' };
    const e = Math.abs(b.n);
    r = [a.n ** e, a.d ** e];
    if (b.n < 0) r = r[0] < 0 ? [-r[1], -r[0]] : [r[1], r[0]];
  } else if (sinal === '√') {
    // raiz de índice b
    if (b.d !== 1 || b.n < 2 || b.n > 12) return { ok: false, motivo: 'O índice da raiz tem de ser 2 ou mais.' };
    if (a.n < 0 && b.n % 2 === 0) return { ok: false, motivo: 'Raiz de negativo? Isso é imaginação sua.' };
    const s = Math.sign(a.n), x = Math.round(Math.abs(a.n) ** (1 / b.n)), y = Math.round(a.d ** (1 / b.n));
    if (x ** b.n !== Math.abs(a.n) || y ** b.n !== a.d) return { ok: false, motivo: 'Essa raiz não termina nunca.' };
    r = [s * x, y];
  } else return { ok: false, motivo: 'Sinal desconhecido.' };
  if (!r.every(Number.isSafeInteger)) return { ok: false, motivo: 'Número grande demais para caber neste mundo.' };
  const valor = num(r[0], r[1]);
  if (Math.abs(valor.n) > LIMITE || valor.d > LIMITE) return { ok: false, motivo: 'Número grande demais para caber neste mundo.' };
  return { ok: true, valor, resto };
}

const U = ['zero', 'um', 'dois', 'três', 'quatro', 'cinco', 'seis', 'sete', 'oito', 'nove', 'dez', 'onze', 'doze', 'treze', 'catorze', 'quinze', 'dezesseis', 'dezessete', 'dezoito', 'dezenove'];
const D = ['', '', 'vinte', 'trinta', 'quarenta', 'cinquenta', 'sessenta', 'setenta', 'oitenta', 'noventa'];
const C = ['', 'cento', 'duzentos', 'trezentos', 'quatrocentos', 'quinhentos', 'seiscentos', 'setecentos', 'oitocentos', 'novecentos'];
const PARTES = { 2: ['meio', 'meios'], 3: ['terço', 'terços'], 4: ['quarto', 'quartos'], 5: ['quinto', 'quintos'], 6: ['sexto', 'sextos'], 7: ['sétimo', 'sétimos'], 8: ['oitavo', 'oitavos'], 9: ['nono', 'nonos'], 10: ['décimo', 'décimos'] };

function inteiroExtenso(n) {
  if (n < 20) return U[n];
  if (n < 100) return D[Math.floor(n / 10)] + (n % 10 ? ' e ' + U[n % 10] : '');
  if (n === 100) return 'cem';
  if (n < 1000) return C[Math.floor(n / 100)] + (n % 100 ? ' e ' + inteiroExtenso(n % 100) : '');
  const m = Math.floor(n / 1000), r = n % 1000;
  const liga = r === 0 ? '' : (r < 100 || r % 100 === 0) ? ' e ' : ' ';
  return (m === 1 ? 'mil' : inteiroExtenso(m) + ' mil') + liga + (r ? inteiroExtenso(r) : '');
}

/** O nome de um número é o seu valor por extenso: "Doze", "Menos Quatro", "Três Quartos". */
export function extenso(v) {
  v = num(v);
  let s = inteiroExtenso(Math.abs(v.n));
  if (v.d !== 1) {
    const p = PARTES[v.d];
    s += ' ' + (p ? p[Math.abs(v.n) === 1 ? 0 : 1] : inteiroExtenso(v.d) + ' avos');
  }
  if (v.n < 0) s = 'menos ' + s;
  return s;
}
export const nomeDe = v => extenso(v).split(' ').map(p => p === 'e' || p === 'avos' ? p : p[0].toUpperCase() + p.slice(1)).join(' ');

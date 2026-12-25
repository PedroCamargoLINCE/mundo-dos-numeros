import test from 'node:test'; import assert from 'node:assert/strict';
import { num, operar, chave, ehPar, ehImpar, ehPrimo, faccoes, nomeDe, fatores } from '../app/js/nucleo/numero.js';
const f = (a, s, b, o) => { const r = operar(a, s, b, o); return r.ok ? chave(r.valor) : r.motivo; };

test('cânone: trocas de facção pelas operações', () => {
  for (let a = 1; a < 60; a++) for (let b = 1; b < 60; b++) {
    const soma = operar(a, '+', b).valor, mult = operar(a, '×', b).valor;
    if (ehImpar(a) && ehImpar(b)) { assert.ok(ehPar(soma), 'dois ímpares somados viram par'); assert.ok(ehImpar(mult), 'dois ímpares multiplicados não viram par'); }
    if (ehPar(a) && ehPar(b)) { assert.ok(ehPar(soma), 'dois pares somados não viram ímpar'); assert.ok(ehPar(mult), 'nem multiplicados'); }
  }
});
test('contas', () => {
  assert.equal(f(1, '+', 1), '2'); assert.equal(f('1/2', '+', '1/3'), '5/6'); assert.equal(f(3, '−', 7), '-4');
  assert.equal(f(6, '×', '1/2'), '3'); assert.equal(f(2, '^', 5), '32'); assert.equal(f(2, '^', -1), '1/2'); assert.equal(f(-2, '^', -1), '-1/2'); assert.equal(f(49, '√', 2), '7');
  const d = operar(17, '÷', 5); assert.equal(chave(d.valor), '3'); assert.equal(chave(d.resto), '2');
  const n = operar(-17, '÷', 5); assert.equal(n.valor.n * 5 + n.resto.n, -17);
  assert.equal(f(17, '÷', 5, { exata: true }), '17/5'); assert.equal(f(8, '÷', -2), '-4');
  assert.equal(operar(1, '÷', 0).ok, false); assert.equal(operar(9999, '+', 1).ok, false); assert.equal(operar(2, '√', 2).ok, false); assert.equal(operar(-4, '√', 2).ok, false);
});
test('facções', () => {
  assert.deepEqual(faccoes(2), ['primos', 'pares', 'inteiros']); assert.deepEqual(faccoes(9), ['quadrados', 'impares', 'inteiros']);
  assert.deepEqual(faccoes('1/2'), ['partidos']); assert.deepEqual(faccoes(0), ['zero']); assert.ok(!ehPrimo(1)); assert.ok(!ehPrimo(91)); assert.deepEqual(fatores(91), [7, 13]);
});
test('nomes', () => {
  for (const [v, n] of [[1, 'Um'], [21, 'Vinte e Um'], [100, 'Cem'], [101, 'Cento e Um'], [1000, 'Mil'], [1200, 'Mil e Duzentos'], [2024, 'Dois Mil e Vinte e Quatro'], [1984, 'Mil Novecentos e Oitenta e Quatro'], [-4, 'Menos Quatro'], ['1/2', 'Um Meio'], ['3/4', 'Três Quartos'], ['2/13', 'Dois Treze avos']]) assert.equal(nomeDe(v), n);
});

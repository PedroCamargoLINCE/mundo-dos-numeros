import test from 'node:test'; import assert from 'node:assert/strict';
import { novoRobo } from './robo.mjs';
import { paraTexto, deTexto } from '../app/js/nucleo/estado.js';
import { prologo } from './roteiro.mjs';

for (const semente of [1, 7, 42]) test(`prólogo do começo ao fim, semente ${semente}`, async () => {
  const r = novoRobo({ semente }); await prologo(r);
  assert.equal(r.j.e.valor, '2'); assert.ok(r.j.b('fimPrologo')); assert.equal(r.j.e.missoes.fila, 'feita'); assert.equal(r.j.e.missoes.cartazes, 'feita');
  assert.deepEqual(r.j.e.memorias.sort(), ['altura', 'pomar', 'recado']);
  assert.ok(r.lutas.every(l => l.fim === 'vitoria'), JSON.stringify(r.lutas, null, 1));
  if (process.env.DIARIO && semente === 1) console.log(r.diario.join('\n'));
  assert.deepEqual(deTexto(paraTexto(r.j.e)), r.j.e);
});

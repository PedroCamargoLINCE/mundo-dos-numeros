import test from 'node:test'; import assert from 'node:assert/strict';
import { Batalha, danoDe } from '../app/js/nucleo/batalha.js';
import { chave, num } from '../app/js/nucleo/numero.js';
const h = (id, valor, o = {}) => ({ id, nome: id, valor, vida: 30, vidaMax: 30, ...o });
const luta = (hs, is, o = {}) => new Batalha(hs, is.map(v => typeof v === 'object' ? v : { nome: 'X' + v, valor: v }), { sinais: ['+', '−', '×', '÷'], sorte: () => 0, tinta: 20, tintaMax: 20, ...o });

test('zerar e igualar vencem e contam diferente', () => {
  let b = luta([h('a', 3)], [3]); b.agir({ heroi: 'a', sinal: '−', alvo: b.vivos[0].uid });
  assert.equal(b.fim, 'vitoria'); assert.equal(b.conta.zerados, 1); assert.equal(b.conta.virgulas, 3);
  b = luta([h('a', 3)], [6]); const u = b.vivos[0].uid; assert.equal(b.igualar(u).ok, false);
  b.agir({ heroi: 'a', sinal: '−', alvo: u }); assert.equal(b.igualar(u).ok, true); assert.equal(b.fim, 'vitoria'); assert.equal(chave(b.conta.vestigios[0]), '6');
});
test('divisão com resto solta um Resto e primo não se divide', () => {
  const b = luta([h('a', 5), h('b', 5)], [16, 17]); const [x, y] = b.vivos;
  b.agir({ heroi: 'a', sinal: '÷', alvo: x.uid }); assert.equal(chave(x.valor), '3'); assert.equal(b.vivos.length, 3); assert.equal(chave(b.vivos[2].valor), '1');
  assert.equal(b.prever({ heroi: 'b', sinal: '÷', alvo: y.uid }).motivo, 'Primo não se divide.');
});
test('troca de paridade tira a vez uma vez só', () => {
  const b = luta([h('a', 1)], [6]), i = b.vivos[0];
  b.agir({ heroi: 'a', sinal: '−', alvo: i.uid }); assert.ok(b.passar().some(e => e.t === 'perdeuVez')); assert.equal(b.herois[0].vida, 30);
  b.agir({ heroi: 'a', sinal: '−', alvo: i.uid }); b.passar(); assert.equal(b.herois[0].vida, 30 - danoDe(4));
});
test('conluio, vestígio, tinta e fechamento', () => {
  const b = luta([h('a', 3), h('b', 5)], [{ nome: 'E', valor: 8, padrao: [{ t: 'fechar', sinal: '+' }] }], { vestigios: { 8: 1 } }), u = b.vivos[0].uid;
  assert.equal(b.prever({ heroi: 'a', sinal: '+', alvo: u }).ok, false);
  const p = b.prever({ heroi: 'a', parceiro: 'b', interno: '+', sinal: '−', alvo: u }); assert.equal(chave(p.valor), '0'); assert.equal(p.custo, 2);
  assert.equal(chave(b.prever({ heroi: 'a', vestigio: '8', sinal: '÷', alvo: u }).valor), '1');
  b.tinta = 1; assert.match(b.prever({ heroi: 'a', parceiro: 'b', interno: '+', sinal: '−', alvo: u }).motivo, /tinta/);
  b.tinta = 9; b.agir({ heroi: 'a', parceiro: 'b', interno: '+', sinal: '−', alvo: u }); assert.equal(b.fim, 'vitoria');
});
test('passar de zero vira do avesso e continua', () => {
  const b = luta([h('a', 5)], [3]), i = b.vivos[0]; b.agir({ heroi: 'a', sinal: '−', alvo: i.uid });
  assert.equal(chave(i.valor), '-2'); assert.ok(i.vivo); assert.equal(b.fim, null);
});

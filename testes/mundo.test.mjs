import test from 'node:test'; import assert from 'node:assert/strict';
import { MAPAS } from '../app/js/dados/mapas.js';
import { BICHOS } from '../app/js/dados/bichos.js';
import { MEMORIAS } from '../app/js/dados/memorias.js';
import { ITENS } from '../app/js/dados/itens.js';
import { Jogo, regra } from '../app/js/nucleo/jogo.js';
import { novoRobo } from './robo.mjs';

const TIPOS = new Set(['npc', 'placa', 'item', 'mesa', 'cama', 'cartaz', 'portao', 'objeto', 'loja', 'porta', 'gatilho', 'bicho', 'casa', 'marca']);
for (const [id, m] of Object.entries(MAPAS)) test(`mapa ${id}`, () => {
  assert.ok(m.nome && m.regiao && m.musica, 'faltam campos');
  const usados = new Set(m.grade.join(''));
  for (const c of usados) if (/[A-Za-z0-9]/.test(c)) assert.ok(m.coisas?.[c], `símbolo ${c} sem definição`);
  const larg = new Set(m.grade.map(l => l.length)); assert.equal(larg.size, 1, `linhas de tamanhos ${[...larg]}`);
  for (const [k, c] of Object.entries(m.coisas ?? {})) {
    assert.ok(usados.has(k), `coisa ${k} não aparece na grade`); assert.ok(TIPOS.has(c.tipo), `tipo ${c.tipo}`);
    if (c.tipo === 'porta') { const [alvo, marca] = c.para; assert.ok(MAPAS[alvo], `porta ${k} leva a ${alvo}`); assert.ok(MAPAS[alvo].grade.join('').includes(marca.split(':')[0]), `marca ${marca} em ${alvo}`); }
    if (c.tipo === 'portao') regra(c.regra);
    if (c.tipo === 'bicho') for (const l of Array.isArray(c.luta) ? c.luta : c.luta.inimigos) if (typeof l === 'string') assert.ok(BICHOS[l.split('@')[0]], l);
    if (c.memoria) assert.ok(MEMORIAS[c.memoria]); if (c.item && !['tracinho'].includes(c.item)) assert.ok(ITENS[c.item], c.item);
  }
  // chegando por qualquer porta, tudo que não depende de portão tem de ser alcançável
  const { j } = novoRobo(); j.e.mapa = id; j.montar();
  for (const c of j.coisas) { c.se = undefined; }
  const portas = j.coisas.filter(c => c.tipo === 'porta' && c.visual), ini = portas[0] ?? j.coisas.find(c => c.tipo === 'marca');
  for (const c of j.coisas) if (c.tipo === 'portao') j.marcar(`portao:${id}:${c.id}`);
  for (const lado of ['c', 'b', 'e', 'd', null]) { j.por(lado ? `${ini.id}:${lado}` : ini.id); if (j.livre(j.e.x, j.e.y)) break; }
  for (const c of j.coisas) if (c.tipo !== 'casa' && c.tipo !== 'marca' && !(c.tipo === 'gatilho')) {
    const antes = c.trancada; c.trancada = undefined;
    const outros = j.coisas.filter(o => o !== c && ['npc', 'bicho'].includes(o.tipo)); outros.forEach(o => o.sumiu = true);
    if (j.e.x !== c.x || j.e.y !== c.y) assert.ok(j.caminho(c.x, c.y), `${c.id} (${c.nome ?? c.tipo}) inalcançável em ${c.x},${c.y}`);
    outros.forEach(o => o.sumiu = false); c.trancada = antes;
  }
});

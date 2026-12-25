// Regras do combate, sem tela. Cada método devolve uma lista de eventos para quem for animar.
import { num, operar, igual, real, ehPar, ehPrimo, ehInteiro, texto } from './numero.js';

export const CUSTO = { '+': 1, '−': 1, '×': 2, '÷': 2, '^': 4, '√': 3 };
export const MAX_INIMIGOS = 4;
export const danoDe = (v, forca = 1) => Math.max(1, Math.round(1.5 * Math.sqrt(Math.abs(real(v))) * forca));

let serie = 0;

export class Batalha {
  /**
   * herois: [{ id, nome, valor, vida, vidaMax, vocacao }]
   * inimigos: [{ tipo, nome, valor, padrao: [intenções], forca, regras, ... }]
   * opcoes: { sinais, tinta, tintaMax, ganho, vestigios, sorte, podeIgualar, fuga }
   */
  constructor(herois, inimigos, opcoes = {}) {
    this.sorte = opcoes.sorte ?? Math.random;
    this.sinais = opcoes.sinais ?? ['+', '−'];
    this.podeIgualar = opcoes.podeIgualar ?? true;
    this.podeConluio = opcoes.podeConluio ?? true;
    this.podeFugir = opcoes.podeFugir ?? true;
    this.tintaMax = opcoes.tintaMax ?? 8;
    this.ganho = opcoes.ganho ?? 3;
    this.tinta = opcoes.tinta ?? Math.min(this.tintaMax, this.ganho + 2);
    this.vestigios = { ...(opcoes.vestigios ?? {}) };
    this.itens = { ...(opcoes.itens ?? {}) };
    this.herois = herois.map(h => ({ ...h, valor: num(h.valor), agiu: false, respira: false }));
    this.inimigos = [];
    for (const i of inimigos) this.entrar(i);
    this.rodada = 1;
    this.fim = null;
    this.conta = { operacoes: 0, zerados: 0, igualados: 0, xp: 0, virgulas: 0, vestigios: [] };
    this.planejar();
  }

  get vivos() { return this.inimigos.filter(i => i.vivo); }
  get dePe() { return this.herois.filter(h => h.vida > 0); }
  heroi(id) { return this.herois.find(h => h.id === id); }
  inimigo(uid) { return this.inimigos.find(i => i.uid === uid); }

  entrar(def) {
    const valor = num(def.valor);
    const i = {
      forca: 1, regras: {}, padrao: ['atacar'], ...def, uid: ++serie, valor, original: valor,
      vivo: true, passo: 0, crise: false, perdeVez: false, fechado: null, intencao: null, saida: null,
    };
    this.inimigos.push(i);
    return i;
  }

  /** Escolhe e mostra o que cada inimigo vai fazer. */
  planejar() {
    for (const i of this.vivos) this.planejarUm(i);
  }
  planejarUm(i) {
    let p = typeof i.padrao === 'function' ? i.padrao(this, i) : i.padrao[i.passo % i.padrao.length];
    if (typeof p === 'string') p = { t: p };
    p = { ...p };
    i.passo++;
    i.fechado = null;
    if (p.t === 'atacar' && !p.todos) {
      const alvos = this.dePe;
      p.alvo = alvos.length ? alvos[Math.floor(this.sorte() * alvos.length)].id : null;
    }
    if (p.t === 'fechar') i.fechado = p.sinal ?? this.sinais[Math.floor(this.sorte() * this.sinais.length)];
    i.intencao = p;
  }

  dano(i) { return danoDe(i.valor, i.forca * (i.intencao?.vezes ?? 1)); }

  custo(heroi, sinal) {
    return Math.max(1, CUSTO[sinal] - (heroi?.vocacao === sinal ? 1 : 0));
  }

  /** Calcula o operando: valor do herói, vestígio do bolso ou conluio com outro herói. */
  operando(acao) {
    const h = this.heroi(acao.heroi);
    if (!h || h.vida <= 0) return { ok: false, motivo: 'Esse herói não pode agir.' };
    if (h.agiu) return { ok: false, motivo: `${h.nome} já agiu nesta rodada.` };
    if (acao.vestigio != null) {
      if (!(this.vestigios[acao.vestigio] > 0)) return { ok: false, motivo: 'Você não tem esse vestígio.' };
      return { ok: true, valor: num(acao.vestigio), custo: 0 };
    }
    if (acao.parceiro != null) {
      const p = this.heroi(acao.parceiro);
      if (!this.podeConluio) return { ok: false, motivo: 'Vocês ainda não sabem fazer conluio.' };
      if (!p || p.id === h.id || p.vida <= 0) return { ok: false, motivo: 'Escolha outro parceiro.' };
      if (p.agiu) return { ok: false, motivo: `${p.nome} já agiu nesta rodada.` };
      if (!this.sinais.includes(acao.interno)) return { ok: false, motivo: 'Escolha o sinal do conluio.' };
      const r = operar(h.valor, acao.interno, p.valor, { exata: true });
      if (!r.ok) return r;
      return { ok: true, valor: r.valor, custo: this.custo(h, acao.interno), parceiro: p };
    }
    return { ok: true, valor: h.valor, custo: 0 };
  }

  /** Diz o que aconteceria, sem fazer. É o que a tela mostra em cima de cada inimigo. */
  prever(acao) {
    const op = this.operando(acao);
    if (!op.ok) return op;
    const h = this.heroi(acao.heroi), i = this.inimigo(acao.alvo);
    if (!i?.vivo) return { ok: false, motivo: 'Esse inimigo já saiu.' };
    if (!this.sinais.includes(acao.sinal)) return { ok: false, motivo: 'Você não conhece esse sinal.' };
    const custo = this.custo(h, acao.sinal) + op.custo;
    const base = { operando: op.valor, custo, parceiro: op.parceiro };
    const nao = motivo => ({ ok: false, motivo, ...base });
    if (custo > this.tinta) return nao(`Falta tinta: custa ${custo}.`);
    if (i.fechado === acao.sinal) return nao(`${i.nome} está fechado para ${acao.sinal}.`);
    if (i.regras.imune?.includes(acao.sinal)) return nao(i.regras.motivoImune ?? `${i.nome} ignora ${acao.sinal}.`);
    if (acao.sinal === '÷' && ehPrimo(i.valor) && !igual(op.valor, i.valor) && !igual(op.valor, 1) && ehInteiro(op.valor)) return nao('Primo não se divide.');
    const r = operar(i.valor, acao.sinal, op.valor);
    if (!r.ok) return nao(r.motivo);
    if (igual(r.valor, i.valor) && !r.resto) return nao('Não muda nada.');
    return { ...base, ok: true, valor: r.valor, resto: r.resto };
  }

  agir(acao) {
    const p = this.prever(acao);
    if (!p.ok || this.fim) return { ok: false, motivo: p.motivo ?? 'A luta acabou.', eventos: [] };
    const h = this.heroi(acao.heroi), i = this.inimigo(acao.alvo), ev = [];
    this.tinta -= p.custo;
    h.agiu = true;
    if (p.parceiro) p.parceiro.agiu = true;
    if (acao.vestigio != null) this.vestigios[acao.vestigio]--;
    this.conta.operacoes++;
    const antes = i.valor;
    i.valor = p.valor;
    ev.push({ t: 'operou', heroi: h.id, parceiro: p.parceiro?.id, alvo: i.uid, sinal: acao.sinal, operando: p.operando, antes, depois: p.valor });
    if (p.resto) this.soltarResto(i, p.resto, h, ev);
    this.conferir(i, antes, ev);
    this.conferirFim(ev);
    return { ok: true, eventos: ev };
  }

  soltarResto(i, resto, h, ev) {
    if (this.vivos.length < MAX_INIMIGOS && !i.regras.semResto) {
      const r = this.entrar({ tipo: 'resto', nome: `Resto ${texto(resto)}`, valor: resto, visual: 'resto', xp: 1, virgulas: 0, resto: true });
      this.planejarUm(r);
      ev.push({ t: 'resto', uid: r.uid, valor: resto });
    } else {
      const d = Math.max(1, Math.min(6, Math.abs(resto.n)));
      this.ferir(h, d, ev, 'O resto voltou em você');
    }
  }

  /** Consequências de um inimigo mudar de valor. */
  conferir(i, antes, ev) {
    if (i.valor.n === 0 && !i.regras.naoZera) {
      i.vivo = false; i.saida = 'zerado';
      this.conta.zerados += i.resto ? 0 : 1;
      this.conta.xp += i.xp ?? 3;
      this.conta.virgulas += i.virgulas ?? Math.ceil(Math.abs(real(i.original)));
      ev.push({ t: 'zerou', uid: i.uid });
      return;
    }
    if (!i.crise && !i.resto && ehInteiro(antes) && ehInteiro(i.valor) && ehPar(antes) !== ehPar(i.valor)) {
      i.crise = true;
      if (!i.regras.semCrise) {
        i.perdeVez = true;
        ev.push({ t: 'crise', uid: i.uid, para: ehPar(i.valor) ? 'par' : 'ímpar' });
      }
    }
    i.aoMudar?.(this, i, antes, ev);
  }

  /** Heróis que podem usar o = neste inimigo agora. */
  iguais(uid) {
    const i = this.inimigo(uid);
    if (!this.podeIgualar || !i?.vivo || i.resto || i.regras.semIgual) return [];
    return this.dePe.filter(h => igual(h.valor, i.valor));
  }
  igualar(uid) {
    const h = this.iguais(uid)[0], i = this.inimigo(uid);
    if (!h || this.fim) return { ok: false, motivo: 'Vocês ainda não são iguais.', eventos: [] };
    const ev = [];
    i.vivo = false; i.saida = 'igualado';
    this.conta.igualados++;
    this.conta.xp += i.xp ?? 3;
    if (!i.regras.semVestigio) this.conta.vestigios.push(i.original);
    ev.push({ t: 'igualou', uid, heroi: h.id, vestigio: i.regras.semVestigio ? null : i.original });
    this.conferirFim(ev);
    return { ok: true, eventos: ev };
  }

  respirar(id) {
    const h = this.heroi(id);
    if (!h || h.vida <= 0 || h.agiu || this.fim) return { ok: false, motivo: 'Agora não.', eventos: [] };
    h.agiu = true; h.respira = true;
    this.tinta = Math.min(this.tintaMax, this.tinta + 2);
    return { ok: true, eventos: [{ t: 'respirou', heroi: id }] };
  }

  /** Usa um item do bolso: { cura } ou { tinta }. Gasta a vez do herói. */
  usar(id, item, def) {
    const h = this.heroi(id);
    if (!h || h.vida <= 0 || h.agiu || this.fim || !(this.itens[item] > 0)) return { ok: false, motivo: 'Agora não.', eventos: [] };
    this.itens[item]--; h.agiu = true;
    if (def.cura) h.vida = Math.min(h.vidaMax, h.vida + def.cura);
    if (def.tinta) this.tinta = Math.min(this.tintaMax, this.tinta + def.tinta);
    return { ok: true, eventos: [{ t: 'usou', heroi: id, item, cura: def.cura, tinta: def.tinta }] };
  }

  ferir(h, d, ev, texto) {
    if (h.respira) d = Math.ceil(d / 2);
    h.vida = Math.max(0, h.vida - d);
    ev.push({ t: 'feriu', heroi: h.id, dano: d, texto });
    if (h.vida === 0) ev.push({ t: 'caiu', heroi: h.id });
  }

  get todosAgiram() { return this.dePe.every(h => h.agiu); }

  passar() {
    if (this.fim) return [];
    const ev = [];
    for (const i of [...this.vivos]) {
      if (this.fim || !i.vivo) continue;
      if (i.perdeVez) { i.perdeVez = false; ev.push({ t: 'perdeuVez', uid: i.uid }); continue; }
      const p = i.intencao ?? { t: 'esperar' };
      if (p.fala) ev.push({ t: 'disse', uid: i.uid, texto: p.fala });
      if (p.t === 'atacar') {
        const alvos = p.todos ? this.dePe : [this.heroi(p.alvo)?.vida > 0 ? this.heroi(p.alvo) : this.dePe[0]].filter(Boolean);
        ev.push({ t: 'atacou', uid: i.uid, alvos: alvos.map(a => a.id) });
        for (const a of alvos) this.ferir(a, this.dano(i), ev);
        if (i.valor.n < 0 && this.tinta > 0) { this.tinta--; ev.push({ t: 'sugou', uid: i.uid, tinta: 1 }); }
      } else if (p.t === 'operar') {
        const r = operar(i.valor, p.sinal, p.com);
        if (r.ok && r.valor.n !== 0) {
          const antes = i.valor; i.valor = r.valor;
          ev.push({ t: 'cresceu', uid: i.uid, sinal: p.sinal, com: num(p.com), antes, depois: r.valor });
        }
      } else if (p.t === 'sugar') {
        const q = Math.min(this.tinta, p.quanto ?? 2); this.tinta -= q;
        ev.push({ t: 'sugou', uid: i.uid, tinta: q });
      } else if (p.t === 'chamar') {
        if (this.vivos.length < MAX_INIMIGOS) { const n = this.entrar(p.quem); this.planejarUm(n); n.novato = true; ev.push({ t: 'chamou', uid: i.uid, novo: n.uid }); }
      } else if (p.t === 'fechar') ev.push({ t: 'fechou', uid: i.uid, sinal: i.fechado });
      else ev.push({ t: 'esperou', uid: i.uid });
      this.conferirFim(ev);
    }
    if (this.fim) return ev;
    this.rodada++;
    for (const h of this.herois) { h.agiu = false; h.respira = false; }
    this.tinta = Math.min(this.tintaMax, this.tinta + this.ganho);
    for (const i of this.vivos) { if (i.novato) i.novato = false; else this.planejarUm(i); }
    ev.push({ t: 'rodada', n: this.rodada });
    return ev;
  }

  fugir() {
    if (!this.podeFugir) return { ok: false, motivo: 'Desta não dá para fugir.', eventos: [] };
    this.fim = 'fuga';
    return { ok: true, eventos: [{ t: 'fugiu' }] };
  }

  conferirFim(ev) {
    if (this.fim) return;
    if (!this.dePe.length) this.fim = 'derrota';
    else if (!this.vivos.length) this.fim = 'vitoria';
    if (this.fim) ev.push({ t: 'fim', como: this.fim });
  }
}

/**
 * Jogador automático: usado nos testes de equilíbrio e na dica da tela.
 * Olha todas as jogadas de um herói e dá nota para cada uma.
 */
export function melhorJogada(b, { prefereIgual = true } = {}) {
  for (const i of b.vivos) if (prefereIgual && b.iguais(i.uid).length) return { t: 'igualar', alvo: i.uid };
  const livres = b.dePe.filter(h => !h.agiu);
  if (!livres.length) return { t: 'passar' };
  const valores = b.herois.filter(h => h.vida > 0).map(h => h.valor);
  const vest = Object.keys(b.vestigios).filter(k => b.vestigios[k] > 0);
  // passos até resolver: distância em contas usando os valores do grupo
  const nota = v => {
    if (v.n === 0) return 100;
    if (b.podeIgualar && valores.some(h => igual(h, v))) return prefereIgual ? 110 : 95;
    let m = -Math.abs(real(v));
    for (const h of valores) for (const s of b.sinais) {
      const r = operar(v, s, h);
      if (r.ok && !r.resto && (r.valor.n === 0 || valores.some(x => igual(x, r.valor)))) m = Math.max(m, 40);
    }
    return m;
  };
  let melhor = null;
  for (const h of livres) {
    const fontes = [{}, ...vest.map(k => ({ vestigio: k }))];
    if (b.podeConluio) for (const p of livres) if (p.id !== h.id) for (const s of b.sinais) fontes.push({ parceiro: p.id, interno: s });
    for (const f of fontes) for (const s of b.sinais) for (const i of b.vivos) {
      const acao = { heroi: h.id, sinal: s, alvo: i.uid, ...f };
      const p = b.prever(acao);
      if (!p.ok) continue;
      let n = nota(p.valor) - p.custo - (f.vestigio ? 6 : 0) - (f.parceiro ? 4 : 0) - (p.resto ? 8 : 0);
      if (i.regras.naoZera && p.valor.n === 0) n -= 80;
      n -= nota(i.valor) >= 40 ? 30 : 0;
      if (!melhor || n > melhor.nota) melhor = { t: 'operar', acao, nota: n, prev: p };
    }
  }
  if (!melhor || (melhor.nota < -Math.min(...b.vivos.map(i => Math.abs(real(i.valor)))) - 1 && b.tinta < b.tintaMax)) return { t: 'respirar', heroi: livres[0].id };
  return melhor;
}

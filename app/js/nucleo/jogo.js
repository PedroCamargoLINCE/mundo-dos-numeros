// O mundo em movimento, sem tela. A interface (de verdade ou de teste) entra em `ui`:
//   ui.fala(quem, texto, coisa)  ui.escolha(quem, texto, opcoes) -> índice
//   ui.batalha(batalha, def) -> espera a luta terminar  ui.efeito(nome, dados)  ui.mudouMapa()  ui.salvar()  ui.mesa(jogo)
import { Batalha } from './batalha.js';
import { num, chave, igual, operar, ehPar, ehImpar, ehPrimo, ehQuadrado, ehInteiro, faccoes, nomeDe, real } from './numero.js';
import * as E from './estado.js';
import { HEROIS } from '../dados/herois.js';
import { BICHOS } from '../dados/bichos.js';
import { MAPAS } from '../dados/mapas.js';
import { MISSOES } from '../dados/missoes.js';

export const DIRS = { c: [0, -1], b: [0, 1], e: [-1, 0], d: [1, 0] };
const SOLIDOS = new Set(['#', '^', '~', '%', '|', ' ', '!', '&', '@']);
const RESISTE = new Set(['npc', 'placa', 'item', 'mesa', 'cama', 'cartaz', 'portao', 'objeto', 'loja']);

/** Regras de portão: o que cada placa aceita. */
export const REGRAS = {
  par: ['só pares', ehPar], impar: ['só ímpares', ehImpar], primo: ['só primos', ehPrimo],
  quadrado: ['só quadrados', ehQuadrado], inteiro: ['só inteiros', ehInteiro],
  negativo: ['só negativos', v => real(v) < 0], partido: ['só partidos', v => !ehInteiro(v)],
};
export function regra(r) {
  if (typeof r === 'function') return ['', r];
  if (REGRAS[r]) return REGRAS[r];
  let m;
  if ((m = /^m(\d+)$/.exec(r))) return [`só múltiplos de ${m[1]}`, v => ehInteiro(v) && num(v).n % +m[1] === 0];
  if ((m = /^=(.+)$/.exec(r))) return [`só o ${m[1].replace('-', '−')}`, v => igual(v, m[1])];
  if ((m = /^>(\d+)$/.exec(r))) return [`só acima de ${m[1]}`, v => real(v) > +m[1]];
  if ((m = /^<(\d+)$/.exec(r))) return [`só abaixo de ${m[1]}`, v => real(v) < +m[1]];
  throw new Error('regra desconhecida: ' + r);
}

export class Jogo {
  constructor(ui, estado, { sorte = Math.random } = {}) {
    this.ui = ui; this.sorte = sorte;
    this.e = estado ?? E.novoEstado();
    this.ocupado = false; this.rastro = [];
  }

  // ---------- mapa ----------
  get mapa() { return MAPAS[this.e.mapa]; }
  get valor() { return num(this.e.valor); }

  comecar(marca) {
    if (marca) this.por(marca);
    this.montar();
  }

  /** Prepara as coisas do mapa atual conforme o estado. */
  montar() {
    const m = this.mapa; this.coisas = []; this.fixo = new Map();
    m.grade.forEach((linha, y) => [...linha].forEach((c, x) => {
      const def = m.coisas?.[c];
      if (def) this.coisas.push({ ...def, id: c, x, y, x0: x, y0: y, def, dir: def.dir ?? 'b' });
    }));
    for (const c of this.coisas) if (c.tipo === 'casa') for (let j = 0; j < c.h; j++) for (let i = 0; i < c.w; i++) this.fixo.set(`${c.x + i},${c.y + j}`, c);
    this.rastro = this.e.grupo.slice(1).map(() => ({ x: this.e.x, y: this.e.y, dir: this.e.dir }));
  }
  ativa(c) {
    if (c.sumiu) return false;
    if (c.tipo === 'bicho' && this.e.vencidos[this.e.mapa + ':' + c.id]) return false;
    if (c.tipo === 'item' && this.b(`pegou:${this.e.mapa}:${c.id}`)) return false;
    return !c.se || !!c.se(this);
  }
  coisaEm(x, y) { return this.coisas.find(c => c.x === x && c.y === y && c.tipo !== 'casa' && this.ativa(c)); }
  coisa(id) { return this.coisas.find(c => c.id === id); }
  chao(x, y) {
    const l = this.mapa.grade[y]; if (!l || x < 0 || x >= l.length) return null;
    const c = l[x];
    return this.mapa.coisas?.[c] ? (this.mapa.coisas[c].chao ?? this.mapa.base ?? '.') : c;
  }
  livre(x, y, { bicho = false } = {}) {
    const t = this.chao(x, y);
    if (t === null || SOLIDOS.has(t) || this.fixo.has(`${x},${y}`)) return false;
    const c = this.coisaEm(x, y);
    if (!c) return true;
    if (bicho) return false;
    if (c.tipo === 'portao') return this.portaoAberto(c);
    return !RESISTE.has(c.tipo) || c.atravessa === true;
  }
  portaoAberto(c) { return this.b(`portao:${this.e.mapa}:${c.id}`) || regra(c.regra)[1](this.valor); }

  por(marca) {
    const m = this.mapa; const [id, lado] = String(marca).split(':');
    for (let y = 0; y < m.grade.length; y++) {
      const x = m.grade[y].indexOf(id);
      if (x >= 0) {
        const [dx, dy] = lado ? DIRS[lado] : [0, 0];
        this.e.x = x + dx; this.e.y = y + dy; if (lado) this.e.dir = lado;
        return;
      }
    }
    throw new Error(`marca ${marca} não existe em ${this.e.mapa}`);
  }

  /** Um passo. Devolve 'andou', 'virou' ou 'parado'. */
  async passo(dir) {
    if (this.ocupado) return 'parado';
    const [dx, dy] = DIRS[dir], e = this.e;
    e.dir = dir;
    const x = e.x + dx, y = e.y + dy, c = this.coisaEm(x, y);
    if (!this.livre(x, y)) {
      if (c?.tipo === 'porta') return this.entrarPorta(c);
      return 'virou';
    }
    this.rastro.unshift({ x: e.x, y: e.y, dir });
    this.rastro.length = Math.max(0, e.grupo.length - 1);
    e.x = x; e.y = y; e.passos++;
    if (c?.tipo === 'porta') { await this.entrarPorta(c); return 'andou'; }
    if (c?.tipo === 'gatilho') { await this.rodar(() => c.quando(this, c)); return 'andou'; }
    if (c?.tipo === 'bicho') { await this.encontrar(c); return 'andou'; }
    return 'andou';
  }
  async entrarPorta(c) {
    if (c.trancada && !this.b(`aberta:${this.e.mapa}:${c.id}`)) { await this.rodar(() => c.trancada(this, c)); return 'virou'; }
    await this.rodar(() => this.ir(...c.para));
    return 'andou';
  }

  /** Interage com o que está na frente (ou com uma coisa dada). */
  async interagir(alvo) {
    if (this.ocupado) return false;
    const [dx, dy] = DIRS[this.e.dir];
    let c = alvo ?? this.coisaEm(this.e.x + dx, this.e.y + dy);
    // balcão: conversa por cima
    if (!c && this.chao(this.e.x + dx, this.e.y + dy) === '&') c = this.coisaEm(this.e.x + 2 * dx, this.e.y + 2 * dy);
    if (!c) { const casa = this.fixo.get(`${this.e.x + dx},${this.e.y + dy}`); if (casa?.fala) c = casa; }
    if (!c) return false;
    if (c.tipo === 'bicho') { await this.encontrar(c); return true; }
    if (c.tipo === 'npc') c.dir = { c: 'b', b: 'c', e: 'd', d: 'e' }[this.e.dir];
    await this.rodar(async () => {
      if (c.tipo === 'item') return this.pegar(c);
      if (c.tipo === 'portao') return this.lerPortao(c);
      if (c.tipo === 'mesa') return c.fala && !this.b('mesaVista') ? (this.marcar('mesaVista'), await c.fala(this, c), this.ui.mesa(this)) : this.ui.mesa(this);
      if (c.tipo === 'cama') return this.descansar(c);
      if (c.tipo === 'loja') return this.ui.loja(this, c);
      if (c.tipo === 'cartaz') return this.arrancar(c);
      if (c.fala) return c.fala(this, c);
    });
    return true;
  }

  async rodar(f) {
    if (this.ocupado) return f();
    this.ocupado = true;
    try { await f(); } finally { this.ocupado = false; }
    this.ui.atualizou?.();
  }

  async ir(mapa, marca) {
    await this.ui.efeito('sair');
    this.e.mapa = mapa; this.por(marca); this.montar();
    this.ui.mudouMapa?.();
    await this.ui.efeito('entrar');
    await this.mapa.aoEntrar?.(this);
    this.ui.salvar?.();
  }

  async encontrar(c) {
    await this.rodar(async () => {
      const r = await this.batalhar(c.luta, { origem: c });
      if (r === 'vitoria') this.e.vencidos[this.e.mapa + ':' + c.id] = 1;
      if (r === 'fuga') { c.x = c.x0; c.y = c.y0; c.pausa = 6; }
    });
  }

  /** Chamado de tempos em tempos pela tela: bichos passeiam e, se virem você, perseguem. */
  async tique() {
    if (this.ocupado) return;
    for (const c of this.coisas) {
      if (c.tipo !== 'bicho' || !this.ativa(c)) continue;
      if (c.pausa > 0) { c.pausa--; continue; }
      const dx = this.e.x - c.x, dy = this.e.y - c.y, perto = Math.abs(dx) + Math.abs(dy);
      const bravo = c.manso ? 0 : 4 + (this.e.vigilancia >= 50 && c.fiscal ? 3 : 0);
      let dir;
      if (perto <= bravo) dir = Math.abs(dx) > Math.abs(dy) ? (dx > 0 ? 'd' : 'e') : (dy > 0 ? 'b' : 'c');
      else if (this.sorte() < 0.45) dir = 'cbed'[Math.floor(this.sorte() * 4)];
      if (!dir) continue;
      const x = c.x + DIRS[dir][0], y = c.y + DIRS[dir][1];
      c.dir = dir;
      if (x === this.e.x && y === this.e.y) { await this.encontrar(c); return; }
      if (this.livre(x, y, { bicho: true }) && Math.abs(x - c.x0) + Math.abs(y - c.y0) <= (c.raio ?? 5)) { c.x = x; c.y = y; }
    }
  }

  /** Caminho mais curto até (x, y). Se o destino não é pisável, para ao lado. */
  caminho(x, y) {
    const e = this.e, ini = `${e.x},${e.y}`, veio = new Map([[ini, null]]), fila = [[e.x, e.y]];
    const alvoLivre = this.livre(x, y) && !['bicho'].includes(this.coisaEm(x, y)?.tipo);
    const porta = this.coisaEm(x, y)?.tipo === 'porta';
    const balcao = !alvoLivre && Object.values(DIRS).some(([dx, dy]) => this.chao(x + dx, y + dy) === '&');
    const chegou = (a, b) => {
      if (alvoLivre || porta) return a === x && b === y;
      if (Math.abs(a - x) + Math.abs(b - y) === 1) return true;
      return balcao && ((a === x && Math.abs(b - y) === 2 && this.chao(x, (b + y) / 2) === '&') || (b === y && Math.abs(a - x) === 2 && this.chao((a + x) / 2, y) === '&'));
    };
    while (fila.length) {
      const [a, b] = fila.shift();
      if (chegou(a, b)) {
        const r = []; let k = `${a},${b}`;
        while (veio.get(k)) { const [p, d] = veio.get(k); r.unshift(d); k = p; }
        if (!alvoLivre && !porta) { const dx = Math.sign(x - a), dy = Math.sign(y - b); r.vira = dx > 0 ? 'd' : dx < 0 ? 'e' : dy > 0 ? 'b' : 'c'; }
        return r;
      }
      for (const d of 'cbed') {
        const nx = a + DIRS[d][0], ny = b + DIRS[d][1], k = `${nx},${ny}`;
        if (veio.has(k)) continue;
        const c = this.coisaEm(nx, ny), fim = nx === x && ny === y;
        if (!(this.livre(nx, ny) && (fim || !['porta', 'bicho'].includes(c?.tipo))) && !(porta && fim)) continue;
        veio.set(k, [`${a},${b}`, d]); fila.push([nx, ny]);
      }
    }
    return null;
  }

  // ---------- ferramentas dos roteiros ----------
  b(k) { return this.e.bandeiras[k]; }
  marcar(k, v = 1) { this.e.bandeiras[k] = v; }
  tem(id) { return this.e.grupo.includes(id); }
  fala(quem, ...textos) { return this._falas(quem, textos); }
  async _falas(quem, textos) { for (const t of textos) await this.ui.fala(this.quem(quem), typeof t === 'function' ? t(this) : t); }
  escolha(quem, texto, opcoes) { return this.ui.escolha(this.quem(quem), texto, opcoes); }
  narra(...textos) { return this._falas(null, textos); }

  /** Transforma um id ou coisa do mapa em quem está falando. */
  quem(q) {
    if (!q) return null;
    if (q === 'voce') return { nome: nomeDe(this.e.valor), valor: this.valor, visual: 'voce' };
    if (typeof q === 'string' && HEROIS[q]) return { ...HEROIS[q], nome: HEROIS[q].nome, valor: num(HEROIS[q].valor), visual: q };
    if (typeof q === 'string') { const c = this.coisas.find(c => c.nome === q || c.id === q); if (c) return c; return { nome: q }; }
    return q;
  }

  async mudarValor(v, { base = false } = {}) {
    const antes = this.valor, fa = faccoes(antes);
    this.e.valor = chave(v); if (base) this.e.valorBase = chave(v);
    if (!this.e.valores.includes(chave(v))) this.e.valores.push(chave(v));
    const fb = faccoes(v);
    await this.ui.efeito('mudou', { antes, depois: num(v), entrou: fb.filter(f => !fa.includes(f)), saiu: fa.filter(f => !fb.includes(f)) });
  }

  /** Conta na mesa clandestina: seu valor, um sinal, um vestígio. */
  preverMesa(sinal, vest) {
    if (!this.e.sinais.includes(sinal)) return { ok: false, motivo: 'Você não conhece esse sinal.' };
    if (!(this.e.vestigios[vest] > 0)) return { ok: false, motivo: 'Você não tem esse vestígio.' };
    const r = operar(this.valor, sinal, vest, { exata: true });
    if (!r.ok) return r;
    if (r.valor.n === 0) return { ok: false, motivo: 'Isso zeraria você. A mesa se recusa.' };
    if (igual(r.valor, this.valor)) return { ok: false, motivo: 'Não muda nada.' };
    if (!ehInteiro(r.valor) && !this.b('partidos')) return { ok: false, motivo: 'Não fecha. Você ficaria em pedaços, e ainda não sabe viver assim.' };
    if (real(r.valor) < 0 && !this.b('negativos')) return { ok: false, motivo: 'Abaixo de zero? Você ainda não sabe viver lá embaixo.' };
    return r;
  }
  async usarMesa(sinal, vest) {
    const r = this.preverMesa(sinal, vest);
    if (!r.ok) return r;
    E.guardarVestigio(this.e, vest, -1);
    this.e.contas++; E.vigiar(this.e, 6);
    await this.mudarValor(r.valor);
    return r;
  }

  async batalhar(def, { origem } = {}) {
    if (typeof def === 'string') def = BICHOS[def] ? { inimigos: [def] } : def;
    if (Array.isArray(def)) def = { inimigos: def };
    const inimigos = def.inimigos.map(i => {
      if (typeof i === 'string') { const [t, v] = i.split('@'); if (!BICHOS[t]) throw new Error('bicho desconhecido: ' + t); i = { ...BICHOS[t], tipo: t, ...(v ? { valor: v } : {}) }; }
      else if (i.tipo && BICHOS[i.tipo]) i = { ...BICHOS[i.tipo], ...i };
      return { ...i, nome: i.nome ?? nomeDe(i.valor) };
    });
    const e = this.e;
    const herois = e.grupo.map(id => ({
      id, nome: id === 'voce' ? nomeDe(e.valor) : HEROIS[id].nome, valor: E.valorDe(e, id),
      vida: Math.max(1, e.vida[id] ?? E.vidaMax(id, e.nivel)), vidaMax: E.vidaMax(id, e.nivel), vocacao: HEROIS[id].vocacao,
    }));
    const b = new Batalha(herois, inimigos, {
      sinais: def.sinais ?? e.sinais, podeIgualar: def.podeIgualar ?? e.podeIgualar, podeConluio: e.podeConluio,
      tintaMax: E.tintaMax(e.nivel), ganho: E.ganhoTinta(e.nivel), vestigios: e.vestigios, itens: e.itens, sorte: this.sorte,
      podeFugir: def.fuga ?? !def.chefe,
    });
    for (const i of inimigos) if (i.tipo) e.codice[i.tipo] = (e.codice[i.tipo] ?? 0) + 1;
    await this.ui.batalha(b, def, this);
    for (const h of b.herois) e.vida[h.id] = Math.max(1, h.vida);
    e.vestigios = Object.fromEntries(Object.entries(b.vestigios).filter(([, q]) => q > 0));
    e.itens = Object.fromEntries(Object.entries(b.itens).filter(([, q]) => q > 0));
    e.contas += b.conta.operacoes;
    if (b.fim === 'vitoria') {
      e.zerados += b.conta.zerados; e.igualados += b.conta.igualados;
      E.vigiar(e, b.conta.operacoes + 4 * b.conta.zerados - 5 * b.conta.igualados);
      e.virgulas += b.conta.virgulas;
      for (const v of b.conta.vestigios) E.guardarVestigio(e, v);
      const subiu = E.ganharXp(e, b.conta.xp);
      await this.ui.efeito('premio', { ...b.conta, subiu, nivel: e.nivel });
    } else if (b.fim === 'derrota' && !def.podePerder) await this.cair();
    b.origem = origem;
    this.ultima = b;
    return b.fim;
  }

  async cair() {
    const e = this.e, perde = Math.floor(e.virgulas / 4);
    e.virgulas -= perde; E.curar(e); e.vigilancia = Math.max(0, e.vigilancia - 30);
    const d = e.descanso ?? { mapa: e.mapa, x: e.x, y: e.y };
    await this.ui.efeito('caiu', { perde });
    Object.assign(e, d); this.montar(); this.ui.mudouMapa?.();
    await this.ui.efeito('entrar');
    this.caiu = true;
  }

  async descansar(c, { preco = 0 } = {}) {
    const e = this.e; preco = c?.preco ?? preco;
    if (c?.fala && (await c.fala(this, c)) === false) return;
    if (preco && e.virgulas < preco) return this.narra(`A diária custa ${preco} vírgulas e você tem ${e.virgulas}.`);
    if (preco && await this.escolha(null, `Dormir aqui custa ${preco} vírgulas.`, ['Dormir', 'Agora não']) !== 0) return;
    e.virgulas -= preco;
    await this.ui.efeito('dormir');
    E.curar(e); E.vigiar(e, -25); e.vencidos = {};
    e.descanso = { mapa: e.mapa, x: e.x, y: e.y, dir: e.dir };
    this.ui.salvar?.();
    await this.narra('Vocês descansaram. A vigilância baixou e os Restos voltaram a circular.'.replace('Vocês descansaram', e.grupo.length > 1 ? 'Vocês descansaram' : 'Você descansou'));
  }

  async pegar(c) {
    this.marcar(`pegou:${this.e.mapa}:${c.id}`);
    await this.ui.efeito('pegou', c);
    if (c.vestigio) { E.guardarVestigio(this.e, c.vestigio, c.quantos ?? 1); await this.narra(c.texto ?? `Um vestígio de ${chave(c.vestigio).replace('-', '−')}. Ainda morno.`); }
    if (c.virgulas) { this.e.virgulas += c.virgulas; await this.narra(c.texto ?? `${c.virgulas} vírgulas no chão. Alguém errou a casa decimal.`); }
    if (c.item) { this.e.itens[c.item] = (this.e.itens[c.item] ?? 0) + 1; if (c.texto) await this.narra(c.texto); }
    if (c.memoria) await this.lembrar(c.memoria);
    await c.depois?.(this, c);
  }
  async lembrar(id) {
    if (this.e.memorias.includes(id)) return;
    this.e.memorias.push(id);
    await this.ui.efeito('memoria', { id });
  }
  async arrancar(c) {
    if (this.b(`cartaz:${this.e.mapa}:${c.id}`)) return this.narra('Só sobraram os quatro cantos colados.');
    await this.narra(c.texto);
    if (await this.escolha(null, 'O cartaz está mal colado.', ['Arrancar', 'Deixar']) === 0) {
      this.marcar(`cartaz:${this.e.mapa}:${c.id}`); E.vigiar(this.e, -8);
      this.e.cartazes = (this.e.cartazes ?? 0) + 1;
      await this.ui.efeito('rasgou', c);
      await this.narra('Menos um. A vigilância baixou um pouco.');
    }
  }
  async lerPortao(c) {
    const [txt] = regra(c.regra);
    if (this.portaoAberto(c)) return;
    if (c.fala) return c.fala(this, c);
    await this.narra(`Na placa do portão: “${txt}”. Ele lê você, ${nomeDe(this.e.valor)}, e não abre.`);
  }

  entrarNoGrupo(id) {
    if (this.e.grupo.includes(id) || this.e.reserva.includes(id)) return;
    this.e.vida[id] = E.vidaMax(id, this.e.nivel);
    (this.e.grupo.length < 3 ? this.e.grupo : this.e.reserva).push(id);
    this.rastro.push({ x: this.e.x, y: this.e.y, dir: this.e.dir });
    return this.ui.efeito('entrou', { id });
  }
  sairDoGrupo(id) { this.e.grupo = this.e.grupo.filter(x => x !== id); this.e.reserva = this.e.reserva.filter(x => x !== id); this.rastro.length = this.e.grupo.length - 1; }
  aprender(s) { if (!this.e.sinais.includes(s)) { this.e.sinais.push(s); return this.ui.efeito('aprendeu', { sinal: s }); } }

  async missao(id, passo) {
    if (this.e.missoes[id] === passo || this.e.missoes[id] === 'feita') return;
    const nova = !this.e.missoes[id];
    this.e.missoes[id] = passo;
    if (!MISSOES[id]) throw new Error('missão desconhecida: ' + id);
    const m = MISSOES[id];
    if (passo === 'feita' && m.premio) { this.e.virgulas += m.premio.virgulas ?? 0; if (m.premio.xp) E.ganharXp(this.e, m.premio.xp); if (m.premio.vestigio) E.guardarVestigio(this.e, m.premio.vestigio); }
    await this.ui.efeito('missao', { id, passo, nova, premio: passo === 'feita' ? m.premio : null });
  }
  /** Missão principal atual, para o alto da tela. */
  get objetivo() {
    for (const [id, m] of Object.entries(MISSOES)) if (m.principal && this.e.missoes[id] && this.e.missoes[id] !== 'feita') return m.passos[this.e.missoes[id]];
    return null;
  }
}

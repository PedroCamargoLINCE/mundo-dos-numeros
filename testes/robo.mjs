// Joga sem tela: interface falsa e um robô que anda, conversa e luta sozinho.
import { Jogo, DIRS } from '../app/js/nucleo/jogo.js';
import { melhorJogada } from '../app/js/nucleo/batalha.js';

export function dado(semente = 1) { let s = semente >>> 0; return () => { s = (s * 1664525 + 1013904223) >>> 0; return s / 4294967296; }; }

/** respostas: lista de [trecho da pergunta, índice]; o resto responde 0. */
export function novoRobo({ semente = 1, respostas = [], prefereIgual = true, estado } = {}) {
  const diario = [], lutas = [];
  const ui = {
    async fala(q, t) { if (typeof t !== 'string' || !t) throw new Error('fala vazia de ' + q?.nome); diario.push(`${q?.nome ?? '*'}: ${t}`); },
    async escolha(q, t, o) { if (!o?.length) throw new Error('escolha sem opções'); const r = respostas.find(([k]) => t.includes(k)); diario.push(`? ${t} -> ${o[r?.[1] ?? 0]}`); return r?.[1] ?? 0; },
    async batalha(b, def, j) {
      let n = 0;
      while (!b.fim) {
        if (++n > 600) throw new Error('luta sem fim: ' + JSON.stringify(def.inimigos));
        const m = melhorJogada(b, { prefereIgual });
        if (m.t === 'igualar') b.igualar(m.alvo);
        else if (m.t === 'operar') { const r = b.agir(m.acao); if (!r.ok) throw new Error(r.motivo); }
        else if (m.t === 'respirar') b.respirar(m.heroi);
        else b.passar();
      }
      const l = { nome: def.inimigos.map(i => typeof i === 'string' ? i : i.tipo ?? i.nome).join('+'), rodadas: b.rodada, fim: b.fim, vida: b.herois.map(h => `${h.vida}/${h.vidaMax}`).join(' ') };
      lutas.push(l); diario.push(`LUTA ${l.nome}: ${l.fim} em ${l.rodadas} (${l.vida})`);
    },
    async efeito(n, d) { diario.push(`[${n}] ${d ? JSON.stringify(d, (k, v) => typeof v === 'function' ? undefined : v).slice(0, 90) : ''}`); },
    async mesa() {}, async loja() {}, mudouMapa() {}, salvar() {}, atualizou() {},
  };
  const j = new Jogo(ui, estado, { sorte: dado(semente) });
  return { j, diario, lutas, ...acoes(j) };
}

function acoes(j) {
  const achar = id => { const c = j.coisas.filter(c => c.id === id && j.ativa(c)); if (!c.length) throw new Error(`${id} não está ativo em ${j.e.mapa}`); return c; };
  /** Anda até a coisa e interage (ou entra, se for porta). Refaz o caminho se algo interromper. */
  async function ate(id) {
    const mapa = j.e.mapa;
    for (let tentativa = 0; tentativa < 40; tentativa++) {
      const alvos = achar(id).map(c => [c, j.caminho(c.x, c.y)]).filter(([, p]) => p).sort((a, b) => a[1].length - b[1].length);
      if (!alvos.length) throw new Error(`sem caminho até ${id} em ${mapa} saindo de ${j.e.x},${j.e.y}`);
      const [c, p] = alvos[0]; let cortou = false;
      for (const d of p) {
        const x = j.e.x + DIRS[d][0], y = j.e.y + DIRS[d][1];
        await j.passo(d);
        if (j.e.mapa !== mapa) return;
        if (j.e.x !== x || j.e.y !== y) { cortou = true; break; }
      }
      if (cortou) { if (c.tipo === 'porta' && !p.length) return; continue; }
      if (['porta', 'gatilho'].includes(c.tipo)) return;
      if (p.vira) j.e.dir = p.vira;
      await j.interagir(c);
      return;
    }
    throw new Error(`não cheguei em ${id} em ${mapa}`);
  }
  const ir = async (...ids) => { for (const id of ids) await ate(id); };
  return { ate, ir };
}

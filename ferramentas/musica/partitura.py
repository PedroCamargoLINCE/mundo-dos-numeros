"""Escreve e toca as partituras. Uma melodia aqui é uma fila de números, como tudo neste mundo.

    p = Peca("vila", bpm=112, tom=60, escala="maior", sala="rua")
    p.sec("A", "1 5 1 5 | 1 6 4 5/1")         acordes, um por compasso ("5/1" divide o compasso)
    p.forma("A A2 B A3")                       a ordem. "A2" usa os acordes de "A" se não tiver os seus
    p.v("A*", "marimba", 0, "1 1 2 . | ...")   onde, instrumento, volume em dB (0 é a voz principal), notas

Onde: "A" só esse trecho, "A*" todos que começam com A, "*" tudo, "-B" menos o B. Quem tem menos compassos que o trecho repete.
Notas são graus da escala: 1 é a primeira, 8 a mesma uma oitava acima, 0 e negativos descem. "b7" "#4" alteram. "-" segura, "." cala, "[1 3 5]" é acorde.
Depois do número: "!" acento, "'" curtinha, "t" trêmulo. Antes: "~" cai nela vinda de baixo, "^" vinda de cima.
rel=True conta a partir do acorde (1 é a raiz, 3 a terça de verdade do acorde). ">" é a nota que empurra para o próximo acorde.
Acordes: grau da escala, com alteração na frente (b2) e, se precisar mudar a cor: M maior, m menor, d diminuto, + aumentado, 7 sétima menor (5M7).
cam é a camada: base, ritmo, melodia, ou uma que o jogo acende quando precisa (perigo, una, cinco...). Veja docs/SOM.md.
"""
import json, re, sys
from pathlib import Path
import numpy as np
from scipy.signal import butter, sosfilt, sosfiltfilt, fftconvolve
AQUI = Path(__file__).resolve().parent; sys.path[:0] = [str(AQUI), str(AQUI.parent)]
import som, sintetizador as sint  # noqa: E402
from instrumentos import I, P  # noqa: E402

SR = 44100
ESCALAS = {"maior": [0, 2, 4, 5, 7, 9, 11], "menor": [0, 2, 3, 5, 7, 8, 10], "harmonica": [0, 2, 3, 5, 7, 8, 11], "melodica": [0, 2, 3, 5, 7, 9, 11], "lidia": [0, 2, 4, 6, 7, 9, 11], "mixolidia": [0, 2, 4, 5, 7, 9, 10],
           "nordestina": [0, 2, 4, 6, 7, 9, 10], "dorica": [0, 2, 3, 5, 7, 9, 10], "frigia": [0, 1, 3, 5, 7, 8, 10], "cigana": [0, 1, 4, 5, 7, 8, 11], "locria": [0, 1, 3, 5, 6, 8, 10]}
NOTA = re.compile(r"([~^]?)([b#]?)(-?\d+)([!'t]*)")
ACORDE = re.compile(r"([b#]?)(\d+)([Mmd+]?)(7?)$")
# sala: (segundos até sumir no grave, no agudo, atraso ms, brilho Hz, primeiras reflexões)
SALAS = {"seca": (.35, .2, 4, 6000, .5), "quarto": (.55, .35, 7, 5500, .6), "bar": (.8, .5, 11, 5000, .6), "rua": (1.1, .6, 22, 6000, .45), "salao": (1.9, 1.1, 24, 6000, .4), "campo": (2.2, 1.0, 38, 4800, .2),
         "igreja": (3.8, 1.8, 42, 5000, .25), "porao": (2.6, .9, 16, 2800, .5), "gelo": (4.6, 3.4, 34, 9000, .2), "palco": (1.4, .9, 18, 7000, .45)}
_ir = {}


def filtro(x, hp, lp):
    f = [butter(2, hp, "high", fs=SR, output="sos")] if hp else []
    if lp and lp < 16000: f.append(butter(2, lp, "low", fs=SR, output="sos"))
    return _sos(np.concatenate(f), x) if f else x


_KA = np.array([[1.53512485958697, -2.69169618940638, 1.19839281085285, 1., -1.69065929318241, .73248077421585], [1., -2., 1., 1., -1.99004745483398, .99007225036621]])
def _sos(f, x):
    y = np.array(x.T, order="C"); y[..., ::2] += 1e-15; return sosfilt(f, y).T # o sussurro evita números minúsculos demais, que deixam a conta cem vezes mais lenta
def pesar(x): return _sos(_KA, x) # o ouvido segundo a ITU 1770 (48 kHz, erro desprezível a 44,1)
def blocos(x, s=.1):
    k = int(s * SR); y = pesar(x) ** 2; m = len(y) // k; y = y[:m * k].reshape(m, k, -1).mean(1).sum(1); return -.691 + 10 * np.log10(y + 1e-12)
def lufs(x):
    y = 10 ** (blocos(x, .1) / 10); y = np.convolve(y, np.ones(4) / 4, "valid"); a = y[y > 10 ** -7]
    if not len(a): return -99.
    a = a[a > a.mean() * .1]; return 10 * np.log10(a.mean())
def presenca(x):
    """O volume de quando está tocando: média dos 30% de blocos mais fortes."""
    b = np.sort(blocos(x, .1)); b = b[b > -80]; return 10 * np.log10(np.mean(10 ** (b[int(len(b) * .7):] / 10))) if len(b) > 3 else -80.


def sala(nome):
    if nome not in _ir:
        g, a, atraso, brilho, cedo = SALAS[nome]; n = int(SR * (g + .1)); t = np.arange(n) / SR; r = np.random.default_rng(77); out = []
        for c in range(2):
            y = np.zeros(n); fs = [60, 250, 1000, 3000, 9000]
            for lo, hi, k in zip(fs, fs[1:], range(4)):
                d = g + (a - g) * k / 3; q = sosfilt(butter(2, [lo, hi], "band", fs=SR, output="sos"), r.normal(0, 1, n)); y += q * np.exp(-6.9 * t / d) * (1 - .12 * k)
            y *= 1 - np.exp(-t / .012); y /= np.sqrt((y ** 2).sum())
            for _ in range(9): i = int(r.uniform(.004, .06) * SR); y[i] += cedo * r.choice([-1, 1]) * r.uniform(.1, .3) * np.exp(-i / SR / .04)
            y = sosfilt(butter(1, brilho, "low", fs=SR, output="sos"), y); out.append(np.r_[np.zeros(int(atraso * SR / 1000)), y / np.sqrt((y ** 2).sum())])
        _ir[nome] = np.stack(out, 1)
    return _ir[nome]


def acorde(txt, escala):
    """→ (semitom da raiz, terça, quinta, sétima, grau)"""
    m = ACORDE.match(txt)
    if not m: raise ValueError(f"acorde ruim: {txt!r}")
    alt, g, cor, sete = m.groups(); g = int(g); s = lambda k: 12 * ((g - 1 + k) // 7) + escala[(g - 1 + k) % 7]  # noqa: E731
    r = s(0) + {"b": -1, "#": 1, "": 0}[alt]; t, q, st = s(2) - s(0), s(4) - s(0), s(6) - s(0)
    if alt: t, q, st = 4, 7, 11
    if cor == "M": t, q = 4, 7
    if cor == "m": t, q = 3, 7
    if cor == "d": t, q, st = 3, 6, 9
    if cor == "+": t, q = 4, 8
    if sete: st = 10 if cor != "d" else 9
    return r, t, q, st, g


class Peca:
    def __init__(self, nome, bpm, tom, escala="maior", tempos=4, sala="rua", balanco=0., grade=2, alvo=-17., eco=1., sobre=""):
        self.nome, self.bpm, self.tom, self.escala, self.tempos, self.sala, self.balanco, self.grade, self.alvo, self.quanto_eco, self.sobre = nome, bpm, tom, ESCALAS[escala], tempos, sala, balanco, grade, alvo, eco, sobre
        self.modo = escala; self.secs = {}; self.dins = {}; self.vozes = []; self.ordem = []; self.avisos = []; self.laco = True

    def sec(self, nome, acordes, din=1.):
        self.secs[nome] = [c.split("/") for c in acordes.replace("|", " ").split()]; self.dins[nome] = din; return self
    def forma(self, texto, **din):
        self.ordem = texto.split(); self.dins.update(din)
        for s in self.ordem:
            if s not in self.secs: self.secs[s] = self.secs[re.match(r"[A-Za-z]+", s)[0]]
            self.dins.setdefault(s, self.dins.get(re.match(r"[A-Za-z]+", s)[0], 1.))
        if len(set(self.ordem)) != len(self.ordem): raise ValueError(f"{self.nome}: trecho repetido na forma; dê número a ele (A2)")
        return self

    def v(self, onde, inst, vol, texto, passos=2, oit=0, rel=False, curto=None, pan=0., cam=None, eco=None, de=0, ate=None, vira=None, humano=1., forca=0):
        if inst not in I and inst not in P: raise ValueError(f"não conheço o instrumento {inst}")
        if cam is None: cam = "ritmo" if inst in P else "melodia" if vol > -4 and not rel else "base"
        self.vozes.append(dict(onde=onde, inst=inst, vol=vol, texto=texto, passos=passos, oit=oit, rel=rel, curto=curto, pan=pan, cam=cam, eco=eco, de=de, ate=ate, vira=vira, humano=humano, forca=forca)); return self

    # ---- da partitura para as notas
    def _vale(self, onde, s):
        sim = False
        for o in onde.split():
            nega = o[0] == "-"; o = o.lstrip("-"); bate = o == "*" or o == s or (o.endswith("*") and s.startswith(o[:-1]))
            if bate: sim = not nega
        return sim
    @property
    def batida(self): return 60 / self.bpm
    @property
    def compassos(self): return [(s, i, c) for s in self.ordem for i, c in enumerate(self.secs[s])]
    @property
    def dura(self): return len(self.compassos) * self.tempos * self.batida
    def grau(self, g, alt): k = g - 1; return 12 * (k // 7) + self.escala[k % 7] + {"": 0, "b": -1, "#": 1}[alt]
    def quando(self, passo, passos):
        """segundo em que cai o passo, já com o balanço"""
        b = passo / passos; g = self.grade; k = b * g; i = int(np.floor(k + 1e-6)); f = k - i
        return ((i + (self.balanco if i % 2 else 0)) + f * (1 - self.balanco if i % 2 else 1 + self.balanco)) / g * self.batida if self.balanco else b * self.batida

    def notas(self, v):
        """→ lista de [inicio em passos, duração em passos, [alturas], marcas, seção, letra]"""
        inst = v["inst"]; bate = inst in P; larg = self.tempos * v["passos"]
        if abs(larg - round(larg)) > 1e-6: raise ValueError(f"{self.nome}/{inst}: {larg} casas por compasso")
        larg = int(round(larg)); textos = [c.strip() for c in v["texto"].strip().strip("|").split("|")]; vira = v["vira"]; evs = []; c0 = 0; lista = self.compassos
        for s in self.ordem:
            n = len(self.secs[s])
            if self._vale(v["onde"], s):
                aberta = None; fim = n if v["ate"] is None else min(n, v["ate"])
                for i in range(v["de"], fim):
                    bruto = textos[(i - v["de"]) % len(textos)]
                    if vira and i == n - 1: bruto = vira
                    casas = list(bruto.replace(" ", "")) if bate else re.findall(r"\[[^\]]*\]\S*|\S+", bruto)
                    if len(casas) != larg:
                        if larg % len(casas) == 0: k = larg // len(casas); casas = [y for x in casas for y in [x] + ["." if bate or x == "." else "-"] * (k - 1)]
                        else: raise ValueError(f"{self.nome}/{inst} {s}{i + 1}: {len(casas)} casas, precisa de {larg}: {bruto!r}")
                    for k, x in enumerate(casas):
                        pos = (c0 + i) * larg + k
                        if x == "-":
                            if aberta: aberta[1] += 1
                            continue
                        aberta = None
                        if x == ".": continue
                        if bate: evs.append([pos, 1, [], "", s, x]); continue
                        ac = self.secs[s][i]; j = k * len(ac) // larg; raiz, t3, q5, s7, _ = acorde(ac[j], self.escala); alts = []; marcas = ""
                        if x.startswith(">"):
                            prox = ac[j + 1] if j + 1 < len(ac) else lista[(c0 + i + 1) % len(lista)][2][0]; alts = [self.tom + 12 * v["oit"] + acorde(prox, self.escala)[0] - 1]
                        else:
                            for pre, a, g, pos_ in NOTA.findall(x):
                                g = int(g)
                                if v["rel"]:
                                    o, r = divmod(g - 1, 7); base = {0: 0, 2: t3, 4: q5, 6: s7}.get(r)
                                    if base is None: gr = acorde(ac[j], self.escala)[4]; base = self.grau(gr + r, "") - self.grau(gr, ""); base = min(max(base, {1: 1, 3: 5, 5: 8}[r]), {1: 2, 3: 6, 5: 9}[r])
                                    h = self.tom + raiz + base + 12 * o + {"": 0, "b": -1, "#": 1}[a]
                                else: h = self.tom + self.grau(g, a)
                                alts.append(h + 12 * v["oit"]); marcas += pre + pos_
                        marcas += x[x.index("]") + 1:] if "]" in x else ""
                        if not alts: raise ValueError(f"{self.nome}/{inst} {s}{i + 1}: não entendi {x!r}")
                        if v["rel"]: lo, hi = I[inst][7]; alts = sorted({h - 12 * -(-max(0, h - hi) // 12) + 12 * -(-max(0, lo - h) // 12) for h in alts}) # acompanhamento cabe no instrumento: dobra a oitava
                        aberta = [pos, 1, alts, marcas, s, None]; evs.append(aberta)
            c0 += n
        return evs

    def eventos(self, v, semente):
        """→ [(segundo, duração em s, [alturas], força 1..127, marcas, letra)]"""
        r = np.random.default_rng(semente); inst = v["inst"]; ps = v["passos"]; out = []; solta = inst in P; tarde = 0. if solta or "baixo" in inst.lower() else .004; deriva = 0.
        evs = self.notas(v); todas = [max(e[2]) for e in evs if e[2]]; meio = np.mean(todas) if todas else 60; larg = self.tempos * ps; rel = v["rel"]
        for pos, dur, alts, marcas, s, letra in evs:
            k = pos % larg / ps; forte = 9 if k == 0 else 4 if abs(k - round(k)) < 1e-6 and self.tempos % 2 == 0 and int(round(k)) % 2 == 0 else 0 if abs(k - round(k)) < 1e-6 else -7
            comp = pos // larg; frase = 5 * np.sin(np.pi * ((comp % 4) + k / self.tempos) / 4); f = 80 + v["forca"] + forte + (0 if rel else frase)
            if alts and not rel: f += np.clip((max(alts) - meio) * .8, -8, 10)
            if "!" in marcas: f += 18
            din = self.dins.get(s, 1.); f = (f * din ** .7) + r.normal(0, 3.2) * v["humano"]
            deriva = .8 * deriva + r.normal(0, .0022 if solta else .0035) * v["humano"]; t0 = self.quando(pos, ps); t1 = self.quando(pos + dur, ps)
            out.append((t0 + tarde + deriva, t1 - t0, alts, float(np.clip(f, 18, 126)), marcas, letra, din))
        return out

    def tocar_voz(self, v, idx, n):
        """→ onda (n, 2), sem eco e sem volume"""
        inst = v["inst"]; evs = self.eventos(v, 1000 + idx * 17 + sum(map(ord, self.nome))); out = np.zeros((n, 2))
        if not evs: raise ValueError(f"{self.nome}/{inst} em {v['onde']!r} não toca nada")
        if inst in P:
            hp, lp, _, letras = P[inst]; midi = {}; cache = {}
            for t, d, _, f, _, x, din in evs:
                if x not in letras: raise ValueError(f"{self.nome}/{inst}: batida {x!r}")
                onde, que, forca = letras[x]; g = np.clip(forca * (f / 80) * (.6 + .4 * din), 8, 127); a = max(0, int(t * SR))
                if onde in ("som", "spi"):
                    if que not in cache: cache[que] = getattr(som, que)(0, 0) if onde == "som" else _amostra(que)
                    y = cache[que] * (g / 100) ** 1.5; y = y[:n - a]; out[a:a + len(y)] += y[:, None]
                else: midi.setdefault(onde, []).extend([(a, "on", que, g), (a + int(.5 * SR), "off", que, 0)])
            for kit, e in midi.items(): out += sint.tocar("ms", 128, kit, e, n)
            return filtro(out, hp, lp)
        banco, bank, prog, jeito, hp, lp, _, (lo, hi), adianta = I[inst]; curto = v["curto"]; ev = []; fora = set()
        if jeito == "sintese":
            fn = getattr(som, inst); cache = {}; cc = 1. if curto is None else curto
            for t, d, alts, f, marcas, _, din in evs:
                for h in alts:
                    ch = (h, round(d, 3))
                    if ch not in cache: cache[ch] = fn(som.hz(h), d * cc)
                    a = max(0, int(t * SR)); y = cache[ch][:n - a] * (f / 90) ** 1.4; out[a:a + len(y)] += y[:, None]
            return filtro(out, hp, lp)
        cc = {"sopro": .97, "arco": 1.02, "corda": 1.15, "tecla": .95, "golpe": 1.}[jeito] if curto is None else curto; lento = jeito in ("sopro", "arco"); fim_ant = {}
        for q, (t, d, alts, f, marcas, _, din) in enumerate(evs):
            a = t - adianta / 1000; dd = d * (.42 if "'" in marcas else cc); ordem = sorted(alts, reverse=(q % 2 == 1 and jeito == "corda"))
            for h in alts:
                if not lo <= h <= hi: fora.add(h)
            for j, h in enumerate(ordem):
                aj = a + (j * (.011 if len(alts) > 3 else .014) if jeito == "corda" else 0); fj = f - (4 * j if jeito == "corda" else 0)
                if "~" in marcas or "^" in marcas:
                    g = h + (-1 if "~" in marcas else 2); ga = aj - .055; ev += [(ga * SR, "on", g, fj * .72), ((aj + .01) * SR, "off", g, 0)]
                if "t" in marcas:
                    passo = .068; m = max(2, int(dd / passo))
                    for w in range(m): ev += [((aj + w * passo) * SR, "on", h, fj * (.72 + .28 * np.sin(np.pi * (w + 1) / m)) * (1 if w % 2 == 0 else .88)), ((aj + (w + .9) * passo) * SR, "off", h, 0)]
                    continue
                on = aj * SR; off = max(on + .05 * SR, (aj + dd) * SR)
                if fim_ant.get(h, -1) > on: ev = [e for e in ev if not (e[1] == "off" and e[2] == h and e[0] == fim_ant[h])]; ev.append((on - 40, "off", h, 0))
                ev += [(on, "on", h, fj), (off, "off", h, 0)]; fim_ant[h] = off
            if lento:
                m = a * SR
                if d > 1.1 * self.batida and len(alts) < 3: # respira: abre no meio da nota e fecha
                    for w in np.linspace(0, 1, 7): ev.append((m + w * dd * SR * .98, "cc", 11, 98 + 26 * np.sin(np.pi * min(1, w * .75 + .18)) - 14 * w))
                    for w in np.linspace(.3, 1, 5): ev.append((m + w * dd * SR, "cc", 1, 46 * (w - .3) / .7))
                else: ev += [(m, "cc", 11, 116), (m, "cc", 1, 0)]
        if fora: self.avisos.append(f"{inst} em {v['onde']}: fora do alcance {sorted(fora)}")
        ev = [(max(0, e[0]), *e[1:]) for e in ev]; return filtro(sint.tocar(banco, bank, prog, ev, n).astype(float), hp, lp)

    def render(self):
        """→ {camada: onda (n, 2)}, medidas"""
        rabo = int((SALAS[self.sala][0] + 1.6) * SR); n = int(round(self.dura * SR)); T = n + rabo; secas = {}; molhadas = {}; niveis = []; curva = self._curva(T)[:, None] if len({round(self.dins[s], 3) for s in self.ordem}) > 1 else None
        for k, v in enumerate(self.vozes):
            x = self.tocar_voz(v, k, T); p = presenca(x[:n]); alvo = -20 + v["vol"] + (1.8 if v["vol"] < -4 and v["cam"] in ("base", "ritmo") else 0); x *= 10 ** ((alvo - p) / 20)
            if curva is not None: x *= curva
            m = x.mean(1); l = (x[:, 0] - x[:, 1]) / 2 * .7; a = (v["pan"] + 1) * np.pi / 4; e, d = np.cos(a) * 1.414, np.sin(a) * 1.414
            x = np.stack([m * e + l * min(e, 1), m * d - l * min(d, 1)], 1); q = (P[v["inst"]][2] if v["inst"] in P else I[v["inst"]][6]) if v["eco"] is None else v["eco"]
            c = v["cam"]; secas[c] = secas.get(c, 0) + x; molhadas[c] = molhadas.get(c, 0) + x * q * self.quanto_eco; niveis.append((v, p, x if v["inst"] not in P else None))
        ir = sala(self.sala); cams = {}
        for c in secas:
            w = np.stack([fftconvolve(molhadas[c][:, j], ir[:, j])[:T] for j in range(2)], 1); y = secas[c] + filtro(w, 160, None)
            if self.laco: z = y[:n].copy(); r = y[n:]; z[:len(r)] += r[:n]; cams[c] = z
            else: cams[c] = y
        fixas = [c for c in cams if c in ("base", "ritmo", "melodia")] or list(cams); mix = sum(cams[c] for c in fixas); g = 10 ** ((self.alvo - lufs(mix)) / 20); tudo = sum(cams.values()) * g
        # limitador: uma curva de ganho só, a mesma para todas as camadas, então a soma delas no jogo é igual à mistura daqui
        pico = np.abs(tudo).max(1); j = int(.004 * SR); jan = np.maximum.reduceat(pico, np.arange(0, len(pico), j)); jan = np.maximum(jan, np.roll(jan, -1)); cg = np.minimum(1, .84 / np.maximum(jan, 1e-9))
        reduz = -20 * np.log10(cg.min()); rel = np.exp(-j / SR / .09); s = 1.
        for i in list(range(len(cg))) * 2: s = min(cg[i], 1 - (1 - s) * rel); cg[i] = s
        curva = np.interp(np.arange(len(pico)), np.arange(len(cg)) * j, np.minimum(cg, np.roll(cg, -1)))[:, None] * g
        return {c: x * curva for c, x in cams.items()}, dict(reduz=reduz, niveis=niveis)

    def _curva(self, T):
        c = np.ones(T); a = 0
        for s in self.ordem: b = a + int(round(len(self.secs[s]) * self.tempos * self.batida * SR)); c[a:b] = self.dins[s] ** .55; a = b
        c[a:] = c[0] if self.laco else self.dins[self.ordem[-1]] ** .55; k = int(.12 * SR); z = np.cumsum(np.r_[np.full(k, c[0]), c, np.full(k, c[-1])]); return (z[k:] - z[:-k])[k // 2:k // 2 + T] / k

    def ficha(self):
        """O que o jogo precisa saber para afinar os efeitos com a música."""
        ac = []
        for _, _, c in self.compassos:
            ac.append([sorted({(self.tom + acorde(x, self.escala)[0] + d) % 12 for d in (0, acorde(x, self.escala)[1], acorde(x, self.escala)[2])}) for x in c])
        return {"bpm": self.bpm, "tempos": self.tempos, "tom": self.tom % 12, "escala": self.escala, "acordes": ac, "dura": round(self.dura, 4), "laco": self.laco}


_am = {}
def _amostra(nome):
    if nome not in _am:
        import subprocess; b = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", f"/usr/share/sonic-pi/samples/{nome}.flac", "-f", "f32le", "-ac", "1", "-ar", str(SR), "-"], capture_output=True, check=True).stdout; _am[nome] = np.frombuffer(b, np.float32).astype(float)
    return _am[nome]

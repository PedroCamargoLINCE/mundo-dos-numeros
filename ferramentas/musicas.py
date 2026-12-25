"""As partituras do jogo. Uma melodia aqui é uma fila de números, como tudo neste mundo.

Cada nota é o grau da escala: 1 é a primeira nota, 8 é a mesma uma oitava acima, 0 e negativos
descem. "-" segura a nota, "." é silêncio, "[1 3 5]" é acorde, "#4" e "b7" alteram, "!" acentua.
O "|" separa compassos. Quem tem menos compassos que a música repete desde o começo.
Com rel=True os graus contam a partir do acorde do compasso (1 é a raiz do acorde).
Percussão usa um caractere por passo: "x" forte, "o" fraca, "." nada.

O tema da Una é 1 1 2 3 5 8: um mais um, e daí em diante. Ele aparece em quase tudo.
"""
import re
import numpy as np
import som
from som import SR, hz

ESCALAS = {
    "maior": [0, 2, 4, 5, 7, 9, 11], "menor": [0, 2, 3, 5, 7, 8, 10], "harmonica": [0, 2, 3, 5, 7, 8, 11], "lidia": [0, 2, 4, 6, 7, 9, 11],
    "mixolidia": [0, 2, 4, 5, 7, 9, 10], "nordestina": [0, 2, 4, 6, 7, 9, 10], "dorica": [0, 2, 3, 5, 7, 9, 10], "frigia": [0, 1, 3, 5, 7, 8, 10],
    "tons": [0, 2, 4, 6, 8, 10, 12],
}
NOTA = re.compile(r"([b#]?)(-?\d+)(!?)")


class Musica:
    def __init__(self, bpm, tom, escala, acordes, tempos=4, eco=(0.45, 0.22), alvo=0.13, balanco=0.0):
        self.bpm, self.tom, self.escala, self.tempos, self.eco, self.alvo, self.balanco = bpm, tom, ESCALAS[escala], tempos, eco, alvo, balanco
        self.acordes = [c.split("/") for c in acordes.split()]; self.vozes = []

    def voz(self, inst, vol, texto, passos=2, pan=0.0, oitava=0, rel=False, curto=1.0, de=0, ate=None):
        """passos: quantas casas por tempo. curto: quanto da duração a nota soa. de/ate: compassos em que toca."""
        self.vozes.append((inst, vol, texto, passos, pan, oitava, rel, curto, de, ate)); return self

    def altura(self, grau, alt, oitava, base=1):
        g = grau - 1 + base - 1; return self.tom + 12 * (oitava + g // 7) + self.escala[g % 7] + {"": 0, "b": -1, "#": 1}[alt]

    def tocar(self):
        n_comp = len(self.acordes); batida = 60 / self.bpm; total = int(round(n_comp * self.tempos * batida * SR)); mix = np.zeros((total, 2)); r = som.sorteio(12)
        for inst, vol, texto, passos, pan, oitava, rel, curto, de, ate in self.vozes:
            fn = getattr(som, inst); batuque = inst in som.PERCUSSAO; comps = [c.strip() for c in texto.split("|")]; larg = int(self.tempos * passos); cache = {}
            seg = lambda s: (s // passos + (s % passos + (self.balanco if s % 2 else 0)) / passos) * batida  # noqa: E731, B023
            eventos = []; aberta = None
            for c in range(n_comp):
                if c < de or (ate is not None and c >= ate): aberta = None; continue
                bruto = comps[(c - de) % len(comps)]
                casas = list(bruto.replace(" ", "")) if batuque else re.findall(r"\[[^\]]*\]|\S+", bruto)
                if len(casas) != larg: raise ValueError(f"{inst}: compasso {c + 1} tem {len(casas)} casas, precisa de {larg}: {bruto!r}")
                for i, x in enumerate(casas):
                    s = c * larg + i
                    if x == "-":
                        if aberta is not None: aberta[1] += 1
                        continue
                    aberta = None
                    if x == ".": continue
                    if batuque: eventos.append([s, 1, None, 1.0 if x == "x" else 0.45]); continue
                    ac = self.acordes[c]; base = int(ac[i * len(ac) // larg]) if rel else 1
                    ns = [(self.altura(int(g), a, oitava, base), bool(f)) for a, g, f in NOTA.findall(x)]
                    aberta = [s, 1, [q for q, _ in ns], 1.18 if any(f for _, f in ns) else 1.0]; eventos.append(aberta)
            e, d = np.cos((pan + 1) * np.pi / 4), np.sin((pan + 1) * np.pi / 4)
            for s, dur, ns, forca in eventos:
                ini = seg(s) + r.normal(0, 0.0025); k = max(0, int(ini * SR)); g = vol * forca * r.uniform(0.92, 1.05)
                for q in ns or [None]:
                    ch = (q, dur)
                    if ch not in cache: cache[ch] = fn(0, 0) if q is None else fn(hz(q), dur * batida / passos * curto)
                    x = cache[ch]; idx = (k + np.arange(len(x))) % total
                    np.add.at(mix[:, 0], idx, x * g * e); np.add.at(mix[:, 1], idx, x * g * d)
        return som.fechar(som.eco(mix, *self.eco), self.alvo)


def fazer(nome):
    x = TODAS[nome]().tocar(); som.gravar_ogg(som.SAIDA / f"m_{nome}.ogg", x)
    # confere a emenda: o salto entre o fim e o começo não pode ser maior que os saltos de dentro
    salto = np.abs(x[0] - x[-1]).max(); normal = np.abs(np.diff(x[:SR * 4], axis=0)).max()
    return f"{nome}: {len(x) / SR:.0f} s, pico {np.abs(x).max():.2f}, energia {np.sqrt((x ** 2).mean()):.3f}, emenda {salto / normal:.2f}"


# ---------- prólogo ----------
TEMA_A = "1 1 2 3 5 - 8 - | 7 - 5 - 6 - - . | 1 1 2 3 5 - 8 - | 9 - 8 - 5 - - . | 6 6 5 3 4 - 6 - | 5 - 3 - 1 - - . | 2 2 3 4 6 - 5 - | 5 - - - . . . ."
TEMA_B = "8 8 9 10 12 - 10 - | 9 - 8 - 6 - - . | 4 4 5 6 8 - 9 - | 10 - 9 - 5 - - - | 6 8 6 5 4 - 3 - | 2 3 4 6 5 - 3 - | 2 - 3 - 4 - 2 - | 1 - - - - - . ."


def titulo():
    m = Musica(100, 55, "maior", "1 6 1 5 4 1 2 5 1 6 4 5 4 2 5 1", eco=(0.5, 0.22))
    m.voz("viola", 0.75, TEMA_A + " | " + TEMA_B, oitava=1, pan=-0.1)
    m.voz("sopro", 0.34, TEMA_B, oitava=1, pan=0.25, de=8)
    m.voz("caixinha", 0.16, ". . . . . . . . | . . . . 13 12 10 8 | . . . . . . . . | . . . . 12 11 9 5", oitava=1, pan=0.45)
    m.voz("viola", 0.3, "1 5 8 10 8 5 8 5", rel=True, pan=0.35)
    m.voz("baixo", 0.7, "1 - . 1 5 - 1 .", rel=True, oitava=-1)
    m.voz("cama", 0.16, "[1 3 5] - - - - - - -", rel=True, oitava=0)
    m.voz("lapis", 0.3, "o.x.o.xx", pan=-0.3).voz("chocalho", 0.18, "oxoxoxox", pan=0.4).voz("bumbo", 0.55, "x..xx...", de=4)
    return m


def casa():
    m = Musica(82, 62, "maior", "1 6 4 5 1 6 2 5 4 1 2 5 1 5 1 1", tempos=3, eco=(0.35, 0.2), alvo=0.1)
    m.voz("caixinha", 0.4, "1 1 2 3 5 - | 8 - 7 - 5 - | 6 - 5 - 4 - | 5 - - - . . | 1 1 2 3 5 - | 8 - 10 - 8 - | 9 - 8 - 6 - | 7 - - - . . |"
          "6 6 8 - 6 - | 5 5 8 - 5 - | 4 4 6 - 4 - | 5 - 3 - 2 - | 1 1 2 3 5 - | 4 - 2 - 7 - | 8 - - - - - | . . . . . .", oitava=0, pan=0.1)
    m.voz("corda", 0.45, "1 . 5 . 8 . | 1 . 5 . 10 .", rel=True, oitava=-1, pan=-0.25)
    m.voz("cama", 0.14, "[1 5 10] - - - - -", rel=True, oitava=-1)
    m.voz("sopro", 0.16, "3 - - - 2 - | 1 - - - - - | 1 - - - 3 - | 2 - - - - -", oitava=0, de=8, ate=12, pan=0.35)
    return m


def vila():
    m = Musica(112, 60, "maior", "1 5 1 5 1 6 4 5/1 4 1 4 5 2 6 4/5 1", eco=(0.3, 0.16), balanco=0.12)
    a = "1 1 2 . 1 1 2 . | 3 2 1 2 -2 - - . | 1 1 2 . 3 3 4 . | 5 4 3 4 2 - - . | 1 1 2 . 1 1 2 . | 3 5 4 3 6 - 5 . | 4 4 3 2 3 3 2 1 | 2 2 1 0 1 - . ."
    b = "6 - 5 - 4 - 3 4 | 5 - 3 - 1 - . . | 6 - 5 - 4 - 3 2 | 3 - - - 2 - . . | 4 - 3 - 2 - 4 - | 3 - 5 - 8 - 7 5 | 6 6 5 4 3 3 4 2 | 1 - 1 - 1 1 2 -"
    m.voz("marimba", 0.7, a, oitava=1, ate=8, pan=-0.15).voz("clarinete", 0.36, b, oitava=1, de=8, pan=0.1, curto=0.92)
    m.voz("marimba", 0.3, "1 5 3 5 8 5 3 5", rel=True, oitava=0, de=8, pan=-0.3)
    m.voz("corda", 0.36, ". [3 5] . [3 5] . [3 5] . [3 5]", rel=True, oitava=0, pan=0.35, curto=0.4)
    m.voz("baixo", 0.7, "1 . . 1 5 . 5 .", rel=True, oitava=-2)
    m.voz("lapis", 0.45, "x.ox.oxo | x.ox.xox", pan=0.2).voz("mesa", 0.5, "x...x... | x...x.x.").voz("chocalho", 0.2, "xoxoxoxo", pan=-0.45)
    m.voz("caixinha", 0.12, ". . . . . . 12 15 | . . . . . . . .", oitava=0, pan=0.5)
    return m


def pomar():
    m = Musica(76, 65, "lidia", "1 2 1 5 6 2 4 5 1 2 1 5 6 2 1 1", tempos=3, eco=(0.7, 0.32), alvo=0.105)
    m.voz("sopro", 0.4, "1 - 1 - 2 - | 3 - - - . . | 5 - - - 8 - | 7 - - - . . | 6 - 5 - 3 - | 4 - 2 - - . | 1 - 2 - 4 - | 5 - - - - . |"
          "1 - 1 - 2 - | 3 - 5 - 6 - | 8 - - - 10 - | 9 - - - . . | 8 - 6 - 5 - | 4 - 3 - 2 - | 1 - - - - - | . . . . . .", oitava=1, pan=0.12)
    m.voz("marimba", 0.36, "1 . 5 . 8 . 10 . 8 . 5 . | 1 . 5 . 9 . 10 . 9 . 5 .", passos=4, rel=True, oitava=-1, pan=-0.3)
    m.voz("cama", 0.22, "[1 5 9] - - - - -", rel=True, oitava=-1).voz("baixo", 0.4, "1 - - - - .", rel=True, oitava=-2)
    m.voz("caixinha", 0.12, ". . . . . . | . . 12 . 14 . | . . . . . . | . 15 . 12 . .", oitava=1, pan=0.5)
    m.voz("chocalho", 0.07, "o.o.o.", pan=-0.5)
    return m


def escola():
    m = Musica(66, 57, "menor", "1 6 3 7 4 1 2 5 1 6 3 7 4 5 1 1", eco=(0.75, 0.34), alvo=0.1)
    m.voz("marimba", 0.55, "8 - - - 5 - - - | 3 - - - . . . . | 5 - 4 - 3 - 2 - | 2 - - - . . . . | 6 - - - 4 - 3 - | 3 - - - 1 - . . | 2 - 3 - 4 - 2 - | 5 - - - - - . . |"
          "8 - 5 - 3 - 2 - | 1 - 1 - . . . . | 5 - 3 - 2 - 1 - | 0 - - - . . . . | 1 - 1 - 2 - 3 - | 5 - - - 4 - 2 - | 1 - - - - - - - | . . . . . . . .", oitava=1, pan=-0.05)
    m.voz("cama", 0.3, "[1 3 5] - - - - - - -", rel=True, oitava=-1).voz("corda", 0.3, "1 . 5 . 8 . 5 .", rel=True, oitava=-1, pan=0.3)
    m.voz("tique", 0.16, "x.o.x.o.", pan=0.5).voz("sopro", 0.13, "5 - - - - - - - | . . . . . . . .", oitava=1, de=8, pan=0.3)
    return m


def perigo():
    m = Musica(108, 50, "frigia", "1 1 2 1 1 1 2 5 6 6 4 4 2 2 5 5", eco=(0.5, 0.24))
    m.voz("baixo", 0.85, "1 . 1 1 . 1 1 .", rel=True, oitava=-1).voz("pulso", 0.24, "1 1 1 1 1 1 1 1 | 1 1 1 1 1 1 2 2", oitava=1, curto=0.35, pan=0.35)
    m.voz("regua", 0.55, "1 . . . . . . . | . . . . . . . . | 2 . . . . . . . | . . . . 1 . . .", oitava=0, pan=-0.25)
    m.voz("cama", 0.24, "[1 3 5] - - - - - - -", rel=True, oitava=0).voz("coro", 0.22, "1 - - - - - - - | b3 - - - 2 - - -", oitava=1, de=8)
    m.voz("lapis", 0.5, "x.xx.xx. | x.xx.xxx", pan=0.2).voz("surdo", 0.8, "x.....x. | x...x...").voz("tique", 0.2, "xxxxxxxx", pan=-0.5)
    return m


def luta():
    m = Musica(134, 57, "nordestina", "1 1 1 2 1 2 2 1 6 5 6 5 2 2 5 1", eco=(0.28, 0.14), alvo=0.14)
    a = "1 1 2 3 5 . 4 3 | 5 4 3 2 3 - - . | 1 1 2 3 5 . 6 5 | 7 6 5 4 6 - - . | 8 . 8 7 . 6 5 . | 7 . 7 6 . 5 4 . | 6 5 4 3 5 4 3 2 | 1 . 1 . 1 - . ."
    b = "3 - 3 4 3 - 1 . | 2 - 2 3 2 - 0 . | 3 - 3 4 3 - 1 . | 2 3 4 5 7 - 5 . | 6 . 6 4 . 6 8 . | 9 . 8 . 6 . 4 . | 5 5 7 5 4 4 3 2 | 1 1 2 3 5 - 8 -"
    m.voz("sanfona", 0.55, a + " | " + b, oitava=1, pan=-0.1, curto=0.85).voz("viola", 0.35, a, oitava=1, pan=0.3, ate=8)
    m.voz("sanfona", 0.2, ". [3 5] . [3 5] [3 5] . [3 5] .", rel=True, oitava=0, pan=0.4, curto=0.4)
    m.voz("baixo", 0.9, "1 . . 1 . . 5 .", rel=True, oitava=-1).voz("bumbo", 0.9, "x..x..o. | x..x..xo").voz("caixa", 0.28, "....x..o | ....x.oo", pan=0.1)
    m.voz("triabafado", 0.3, "xo.xxo.x", pan=0.45).voz("triangulo", 0.2, "..x...x.", pan=0.45).voz("pandeiro", 0.2, "xoxoxoxo", pan=-0.4)
    return m


def chefe():
    m = Musica(148, 52, "harmonica", "1 1 4 5 1 1 6 5 4 4 1 1 2 5 1 5", eco=(0.42, 0.2), alvo=0.145)
    m.voz("pulso", 0.42, "1 . 2 . 3 . 4 . | 5 - - - 5 . . . | 4 . 5 . 6 . 7 . | 8 - - - 7 . 5 . | 1 . 2 . 3 . 4 . | 5 - - - 8 . . . | 6 . 8 . 10 . 8 . | 7 - 6 - 5 - . .", oitava=1, ate=8, pan=-0.1, curto=0.9)
    m.voz("sanfona", 0.42, "1 1 2 3 5 - 8 - | 6 - 4 - 6 - - . | 1 1 2 3 5 - 8 - | 5 - 3 - 1 - - . | 4 4 5 6 8 - 9 - | 7 - 9 - 11 - 9 - | 8 - 7 - 8 - 5 - | 7 - - - - - . .", oitava=1, de=8, pan=0.1)
    m.voz("orgao", 0.3, "[1 3 5] . . [1 3 5] . . [1 3 5] .", rel=True, oitava=0, pan=0.25, curto=0.6).voz("coro", 0.26, "1 - - - - - - -", rel=True, oitava=1, pan=-0.2)
    m.voz("baixo", 0.95, "1 1 . 1 1 . 1 5", rel=True, oitava=-1).voz("surdo", 0.9, "x...x... | x...x.xx").voz("caixa", 0.45, "..x..ox. | ..x.xoxo", pan=0.1)
    m.voz("lapis", 0.35, "xoxxoxxo", pan=0.4).voz("regua", 0.4, "1 . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . 5 . . .", oitava=-1, pan=-0.35).voz("prato", 0.3, "x....... | ........ | ........ | ........")
    return m


# ---------- ato 1: Desparelha ----------
def estrada():
    m = Musica(106, 62, "mixolidia", "1 7 4 1 1 7 4 5 4 1 7 1 4 1 5 1", eco=(0.4, 0.2), balanco=0.1)
    m.voz("sopro", 0.4, "1 1 2 3 5 - - . | 4 - 2 - 0 - - . | 1 1 2 4 6 - 5 4 | 3 - - - . . . . | 1 1 2 3 5 - 8 - | 7 - 9 - 7 - 5 . | 6 6 5 4 6 - 8 - | 9 - - - . . . . |"
          "8 - 6 - 4 - 6 8 | 5 - 3 - 1 - . . | 7 - 5 - 4 - 2 4 | 3 - - - 5 - . . | 6 6 8 6 5 - 4 - | 3 3 5 3 2 - 1 - | 2 - 2 3 4 - 2 - | 1 - - - - . . .", oitava=1, pan=0.12)
    m.voz("viola", 0.42, "1 5 8 5 10 8 5 8", rel=True, pan=-0.25).voz("corda", 0.24, ". . [5 8] . . . [5 8] .", rel=True, pan=0.4, curto=0.5)
    m.voz("baixo", 0.75, "1 . . 5 1 . 5 .", rel=True, oitava=-1).voz("chocalho", 0.22, "xoxoxoxo", pan=0.4).voz("mesa", 0.45, "x...x..o").voz("palma", 0.16, "..x...x.", pan=-0.4)
    return m


def desparelha(): # cinco por quatro: os graus são 1 3 5 7 9
    m = Musica(158, 60, "mixolidia", "1 1 7 1 1 1 7 5 4 4 1 1 7 5 1 1", tempos=5, eco=(0.3, 0.15))
    a = "1 . 3 . 5 . 7 . 9 . | 8 . 7 5 . . 3 - - . | 2 . 4 . 7 . 9 . 11 . | 10 . 8 5 . . 5 - - . | 1 . 3 . 5 . 7 . 9 . | 8 . 9 10 . . 8 - - . | 7 . 9 . 7 . 4 . 2 . | 5 - - - 4 . 2 . . ."
    b = "6 6 6 8 . . 6 . 4 . | 6 6 6 8 . . 11 - - . | 5 5 5 8 . . 5 . 3 . | 5 5 5 8 . . 10 - - . | 9 . 7 . 4 . 7 . 9 . | 7 . 5 . 2 . 5 . 7 . | 8 . 1 1 2 3 5 . 8 . | 8 - - - . . . . . ."
    m.voz("sanfona", 0.5, a + " | " + b, oitava=1, pan=-0.12, curto=0.8).voz("marimba", 0.4, a, oitava=1, ate=8, pan=0.3)
    m.voz("viola", 0.36, "1 . [3 5] 1 . [3 5] 1 . [3 5] .", rel=True, pan=0.35, curto=0.6)
    m.voz("baixo", 0.85, "1 . . 5 . . 1 . 5 .", rel=True, oitava=-1).voz("bumbo", 0.75, "x..x..x...").voz("palma", 0.26, "......x.x. | ......x.xx", pan=-0.3)
    m.voz("pandeiro", 0.2, "xoxxoxxoxo", pan=0.45).voz("lapis", 0.3, "o.xo.xo.x.", pan=-0.45)
    return m


def taverna():
    m = Musica(124, 58, "dorica", "1 4 1 5 1 4 7 1 3 7 4 1 4 1 5 1", tempos=5, eco=(0.35, 0.2), alvo=0.11)
    m.voz("clarinete", 0.42, "5 - 5 4 3 - 1 - . . | 4 - 6 - 8 - 6 - . . | 5 - 5 4 3 - 1 - 2 3 | 2 - - - . . . . . . | 5 - 5 4 3 - 5 - 8 - | 9 - 8 - 6 - 4 - . . | 7 - 5 - 4 - 2 - 4 - | 3 - - - . . . . . . |"
          "10 - 9 - 7 - 5 - . . | 9 - 7 - 4 - 2 - . . | 8 - 6 - 4 - 6 8 - . | 8 - - - 7 - 5 - . . | 6 6 8 6 4 - 6 - 4 - | 5 5 8 5 3 - 5 - 3 - | 2 - 3 - 4 - 5 - 7 - | 8 - - - 1 . . . . .", oitava=1, curto=0.9)
    m.voz("corda", 0.4, "1 . [5 10] . 1 . [5 10] . [5 10] .", rel=True, oitava=-1, pan=0.3, curto=0.6).voz("baixo", 0.6, "1 - - . 5 - 1 - . .", rel=True, oitava=-1)
    m.voz("sanfona", 0.14, "[1 3 5] - - - - - - - - -", rel=True, oitava=1, pan=-0.35).voz("lapis", 0.22, "x..o..x.o.", pan=0.4).voz("chocalho", 0.12, "o.o.o.o.oo", pan=-0.4)
    return m


def porao():
    m = Musica(72, 45, "frigia", "1 1 2 1 1 1 6 5 4 4 2 2 1 1 5 1", eco=(0.95, 0.5), alvo=0.09)
    m.voz("cama", 0.32, "[1 5] - - - - - - -", rel=True, oitava=0).voz("baixo", 0.55, "1 - - . . . . . | . . . . 1 - . .", rel=True, oitava=-1)
    m.voz("caixinha", 0.22, ". . 12 . . . . . | . . . . . 8 . . | . 15 . . . . 12 . | . . . . . . . .", oitava=2, pan=0.5).voz("marimba", 0.3, ". . . . 8 . 5 . | . . . . . . . . | . . 6 . 5 . 1 . | . . . . . . . .", oitava=1, pan=-0.4)
    m.voz("sopro", 0.16, "1 - - - 1 - - - | 2 - - - 3 - - - | 5 - - - - - - - | . . . . . . . .", oitava=2, de=4, ate=8).voz("sopro", 0.16, "8 - - - 5 - - - | 3 - - - 2 - - - | 1 - - - - - - - | . . . . . . . .", oitava=1, de=12)
    m.voz("lapis", 0.2, "x.......|...o....|.....x..|......o.", pan=0.6).voz("mesa", 0.2, "........|x.......", pan=-0.6)
    return m


def somados(): # duas vozes que andam juntas
    m = Musica(66, 60, "maior", "1 5 6 4 1 5 4 5 6 3 4 1 2 5 1 1", tempos=3, eco=(0.8, 0.36), alvo=0.105)
    t = "1 1 2 3 5 - | 5 - 4 - 2 - | 1 1 2 3 8 - | 6 - - - . . | 5 5 6 8 10 - | 9 - 7 - 5 - | 6 - 5 - 4 - | 5 - - - - . | 8 - 8 7 6 - | 7 - 5 - 3 - | 6 - 6 5 4 - | 5 - 3 - 1 - | 2 2 3 4 6 - | 5 - 4 - 2 - | 1 - - - - - | . . . . . ."
    m.voz("sopro", 0.3, t, oitava=1, pan=-0.2).voz("clarinete", 0.24, t, oitava=0, pan=0.2).voz("coro", 0.3, "[1 3 5] - - - - -", rel=True, oitava=0)
    m.voz("corda", 0.36, "1 5 8 10 8 5", rel=True, oitava=-1, pan=0.3).voz("caixinha", 0.12, ". . . . 15 . | . . . . . . | . . 12 . . . | . . . . . .", oitava=1, pan=0.5)
    return m


def torre(): # treze casas por compasso
    m = Musica(150, 57, "menor", "1 1 6 6 4 4 5 5 1 1 3 3 4 5 1 1", tempos=6.5, eco=(0.45, 0.24), alvo=0.115)
    m.voz("marimba", 0.5, "1 . 3 . 5 . 8 . 5 . 3 . 5 | 1 . 3 . 5 . 9 . 5 . 3 . 5", rel=True, oitava=0, pan=-0.2)
    m.voz("caixinha", 0.26, "5 - - - - - 8 - - - - - . | 7 - - - - - 5 - - - - - . | 6 - - - - - 10 - - - 9 - 8 | 6 - - - - - - - - - . . . | 4 - - - - - 6 - - - 8 - 9 | 8 - - - - - 6 - - - - - . | 7 - - - - - 9 - - - 7 - 5 | 7 - - - - - - - - - . . .", oitava=1, pan=0.25)
    m.voz("baixo", 0.7, "1 - . . . . 5 - . . 1 . .", rel=True, oitava=-1).voz("tique", 0.5, "x.o.x.o.x.o.o", pan=0.5).voz("lapis", 0.26, "..x...x...x..", pan=-0.5)
    m.voz("sino", 0.16, "1 . . . . . . . . . . . . | . . . . . . . . . . . . . | . . . . . . . . . . . . . | . . . . . . . . . . . . .", rel=True, oitava=0)
    return m


def onze(): # onze casas: dois lados que não se olham
    m = Musica(178, 53, "harmonica", "1 1 4 5 1 1 6 5 4 4 1 1 2 5 1 5", tempos=5.5, eco=(0.38, 0.18), alvo=0.145)
    m.voz("sanfona", 0.5, "1 . 1 . 3 2 1 . 5 - . | 4 . 4 . 3 2 1 . 2 - . | 4 . 4 . 6 5 4 . 8 - . | 7 . 5 . 4 3 2 . 5 - . | 1 . 1 . 3 2 1 . 5 - . | 8 . 8 . 7 6 5 . 3 - . | 6 . 8 . 6 5 4 . 6 - . | 7 - - - 5 . 2 . 7 . . |"
          "11 - 10 - 9 8 6 . 4 - . | 8 - 6 - 4 5 6 . 8 - . | 10 - 9 - 8 7 5 . 3 - . | 5 - 8 - 5 4 3 . 1 - . | 2 . 4 . 6 . 9 . 8 6 4 | 5 . 7 . 9 . 11 . 9 7 5 | 1 1 2 3 5 . 8 - - - . | 7 - - - - . 5 . 7 . .", oitava=1, pan=-0.1, curto=0.85)
    m.voz("pulso", 0.2, "1 . 5 . 1 . 5 1 . 5 .", rel=True, oitava=1, pan=0.35, curto=0.5).voz("orgao", 0.22, "[1 3 5] . . . [1 3 5] . . [1 3 5] . . .", rel=True, pan=-0.35, curto=0.7)
    m.voz("baixo", 0.95, "1 . 1 . 5 . . 1 . 5 .", rel=True, oitava=-1).voz("surdo", 0.85, "x...x..x...").voz("caixa", 0.38, "..x...x..x. | ..x...x..xo", pan=0.1)
    m.voz("tamborim", 0.25, "x.xx.x.xx.x", pan=0.45).voz("pandeiro", 0.18, "xoxoxoxxoxo", pan=-0.45).voz("prato", 0.25, "x.......... | ........... | ........... | ...........")
    return m


def valsa():
    m = Musica(132, 62, "maior", "1 1 5 5 5 5 1 1 1 1 4 4 2 5 1 1 4 4 1 1 2 5 1 1 4 4 1 6 2 5 1 1", tempos=3, eco=(0.55, 0.28), alvo=0.12)
    m.voz("viola", 0.8, "1 1 2 | 3 - 5 | 5 - - | 4 - . | 2 2 4 | 5 - 7 | 7 - - | 5 - . | 1 1 2 | 3 - 5 | 8 - - | 6 - . | 4 - 6 | 7 - 5 | 8 - - | - - . |"
          "10 - 8 | 6 - - | 9 - 8 | 5 - - | 6 - 4 | 2 - 4 | 3 - - | - - . | 8 8 9 | 10 - 8 | 5 5 6 | 8 - 6 | 4 - 6 | 7 - 9 | 8 - - | - - .", passos=1, oitava=1)
    m.voz("corda", 0.42, ". [3 5] [3 5]", passos=1, rel=True, oitava=0, pan=0.3, curto=0.6).voz("baixo", 0.6, "1 - . | 5 - .", passos=1, rel=True, oitava=-1)
    m.voz("sanfona", 0.2, "[1 3 5] - -", passos=1, rel=True, oitava=1, pan=-0.35, de=16).voz("palma", 0.14, "... | ..x", passos=1, pan=-0.4).voz("caixinha", 0.14, ". . . | . . 12 | . . . | . 15 .", passos=1, oitava=1, pan=0.5, de=16)
    return m


def fuga(): # frevo de quem deve
    m = Musica(168, 57, "harmonica", "1 1 5 5 1 1 5 1 4 4 1 1 2 5 1 5", tempos=4, eco=(0.3, 0.14), alvo=0.14)
    m.voz("clarinete", 0.46, "1 2 3 5 4 3 2 3 | 1 . 5 . 8 . 5 . | 7 6 5 4 5 4 2 4 | 5 . 2 . 7 . . . | 1 2 3 5 4 3 2 3 | 5 . 8 . 10 . 8 . | 9 8 7 5 4 2 7 9 | 8 . . 8 8 . . . |"
          "11 10 9 8 6 8 9 10 | 11 . 8 . 6 . 4 . | 10 9 8 7 5 7 8 9 | 10 . 8 . 5 . 3 . | 6 . 6 5 4 . 4 3 | 2 4 7 9 11 9 7 5 | 8 7 8 5 3 5 1 3 | 5 . 7 . 5 . . .", oitava=1, pan=-0.15, curto=0.7)
    m.voz("sanfona", 0.3, ". [3 5] . [3 5] . [3 5] . [3 5]", rel=True, oitava=1, pan=0.3, curto=0.5)
    m.voz("sopro", 0.2, "8 - - - 5 - - - | 8 - - - 10 - - - | 7 - - - 9 - - - | 7 - - - 5 - 2 - ", oitava=1, pan=0.4, de=8)
    m.voz("baixo", 0.95, "1 . 5 . 1 . 5 5", rel=True, oitava=-1).voz("surdo", 0.8, "x...x..x")
    m.voz("caixa", 0.42, "x.xxx.xx | x.xxxoxx", pan=0.1).voz("pandeiro", 0.2, "xoxxxoxx", pan=-0.45).voz("tamborim", 0.24, "x.x.xx.x", pan=0.45)
    m.voz("prato", 0.24, "x....... | ........ | ........ | ........")
    return m


# ---------- ato 2: Parelha ----------
def _avesso(texto, eixo): # a mesma melodia vista no espelho: o que sobe desce
    return re.sub(r"-?\d+", lambda q: str(2 * eixo - int(q[0])), texto)


def parelha(): # minueto em dobro: a segunda voz é a primeira no espelho
    m = Musica(116, 62, "maior", "1 1 4 5 1 6 2 5 4 4 1 1 2 5 1 1", eco=(0.36, 0.18), alvo=0.125)
    a = "2 - 4 6 8 - 6 . | 8 - 6 4 2 - . . | 4 - 6 8 10 - 8 . | 9 - 7 5 2 - . . | 2 - 4 6 8 - 10 . | 8 6 8 6 4 - 3 . | 4 4 6 6 8 8 6 4 | 5 - - . 2 . 2 . |"
    a += "6 6 8 8 6 - 4 . | 8 8 10 10 8 - 6 . | 5 5 8 8 5 - 3 . | 3 3 5 5 3 - 1 . | 2 4 6 8 6 4 6 8 | 9 7 5 7 9 - 7 . | 8 - 6 - 8 - . . | 8 . 8 . . . . ."
    m.voz("viola", 0.55, a, oitava=0, pan=-0.45).voz("caixinha", 0.24, a, oitava=1, pan=-0.3, de=8)
    m.voz("marimba", 0.42, _avesso(a, 6), oitava=0, pan=0.45, curto=0.9)
    m.voz("corda", 0.34, "1 . 5 3 1 . 5 3", rel=True, oitava=-1, pan=0.15).voz("baixo", 0.66, "1 . 1 . 5 . 5 .", rel=True, oitava=-1)
    m.voz("lapis", 0.3, "x.x.x.xx", pan=-0.4).voz("lapis", 0.3, "x.x.x.xx", pan=0.4).voz("palma", 0.14, "..x...x.").voz("triangulo", 0.12, "x...x...", pan=0.3)
    return m


# O tema da Vezes e do Dividido: um pergunta, o outro responde. Na fogueira ninguém responde.
DELA = "5 - - 4 3 2 1 3 | . . . . . . . . | 7 - - 5 4 3 2 4 | . . . . . . . . | 5 - - 4 3 2 1 3 | . . . . . . . . | 5 - 7 - 9 - 8 7 | . . . . . . . ."
DELE = ". . . . . . . . | 4 - - 3 2 - 1 2 | . . . . . . . . | 3 - - 2 1 - - . | . . . . . . . . | 6 - - 8 7 6 5 4 | . . . . . . . . | 8 - - - - - . ."
JUNTOS = "8 - - 6 8 - 10 - | 9 - - 7 9 - 11 - | 10 - - 8 7 - 5 - | 6 - - - - - . . | 6 - 8 - 11 - 10 8 | 7 - 9 - 8 7 5 4 | 3 - - 2 1 - - - | - - . . . . . ."


def motel(): # bolero de quarto alugado
    m = Musica(96, 57, "harmonica", "1 4 5 1 1 4 5 1 6 7 3 6 4 5 1 5", eco=(0.5, 0.26), alvo=0.12, balanco=0.06)
    m.voz("clarinete", 0.42, DELA, oitava=1, pan=-0.3, ate=8).voz("sopro", 0.4, DELE, oitava=0, pan=0.3, ate=8)
    m.voz("clarinete", 0.36, JUNTOS, oitava=1, pan=-0.25, de=8).voz("sopro", 0.34, re.sub(r"\d+", lambda q: str(int(q[0]) - 2), JUNTOS), oitava=1, pan=0.25, de=8)
    m.voz("orgao", 0.2, "[1 3 5] - - . [1 3 5] - [1 3 5] .", rel=True, oitava=0, pan=0.3).voz("corda", 0.34, "1 . 5 8 . 5 8 5", rel=True, oitava=-1, pan=-0.35)
    m.voz("baixo", 0.75, "1 - . 5 1 - 5 .", rel=True, oitava=-1).voz("mesa", 0.32, "x..x..x.", pan=0.2).voz("tamborim", 0.2, "..x..xx.", pan=-0.4).voz("chocalho", 0.18, "xoxxxoxx", pan=0.45)
    return m


def cartorio(): # música de esperar
    m = Musica(92, 60, "maior", "1 1 2 5 1 6 2 5 4 4 3 6 2 5 1 5", eco=(0.3, 0.16), alvo=0.095, balanco=0.1)
    m.voz("marimba", 0.4, "3 - 5 . . 5 6 5 | 3 - - . . . . . | 4 - 6 . . 6 8 6 | 5 - - . . . . . | 3 - 5 . . 5 6 5 | 8 - - . 6 - . . | 4 . 4 . 6 5 4 2 | 2 - - . . . . . |"
          "6 - 8 . . 8 9 8 | 6 - - . . . . . | 5 - 7 . . 7 8 7 | 6 - - . 3 - . . | 4 . 4 . 6 5 4 2 | 5 . 5 . 7 6 5 4 | 1 - - - . . . . | . . . . . . . .", oitava=1, pan=-0.1)
    m.voz("orgao", 0.18, ". [3 5 7] . . [3 5 7] . . .", rel=True, oitava=0, pan=0.3, curto=0.6).voz("baixo", 0.6, "1 - . 5 5 - . 1", rel=True, oitava=-1)
    m.voz("lapis", 0.34, "xx.x.xx. | x.xxxx.. | xx.x.xx. | x.xxxxxx", passos=2, pan=0.45).voz("mesa", 0.4, "........ | ........ | ........ | ......x.", pan=-0.3).voz("tique", 0.22, "x.x.x.x.", pan=-0.5)
    m.voz("sino", 0.1, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . 12 .", oitava=0, pan=0.4)
    return m


def avulsos(): # cada um toca sozinho; só no fim percebem que era a mesma música
    m = Musica(76, 55, "menor", "1 1 6 6 4 4 5 5 1 1 3 3 4 5 1 1", eco=(0.85, 0.42), alvo=0.095)
    t = ["1 - 1 - 2 - 3 - | 5 - - - . . . .", "8 - 7 - 5 - 3 - | 4 - - - . . . .", "4 - 4 - 5 - 6 - | 8 - - - . . . .", "7 - 5 - 4 - 2 - | 5 - - - . . . ."]
    for i, (inst, v, pan) in enumerate((("sopro", 0.34, -0.5), ("clarinete", 0.3, 0.5), ("marimba", 0.5, -0.2), ("caixinha", 0.36, 0.25))): m.voz(inst, v, t[i], oitava=1, pan=pan, de=i * 2, ate=i * 2 + 2)
    fim = "8 - 7 - 5 - 3 - | 5 - - - 3 - 2 - | 3 - 5 - 7 - 10 - | 9 - 8 - 7 - 5 - | 6 - 4 - 6 - 8 - | 7 - 5 - 2 - 7 - | 8 - - - - - - - | . . . . . . . ."
    m.voz("sopro", 0.24, fim, oitava=1, pan=-0.4, de=8).voz("clarinete", 0.2, re.sub(r"\d+", lambda q: str(int(q[0]) - 2), fim), oitava=1, pan=0.4, de=8).voz("marimba", 0.26, "1 . 5 . 8 . 5 .", rel=True, oitava=0, pan=0.1, de=8)
    m.voz("cama", 0.26, "[1 5] - - - - - - -", rel=True, oitava=0).voz("baixo", 0.45, "1 - - - . . . .", rel=True, oitava=-1).voz("mesa", 0.16, "x....... | ........", pan=-0.6).voz("lapis", 0.14, "......x. | ...x....", pan=0.6)
    return m


def palacio(): # um palíndromo: do meio em diante a música volta nota por nota
    m = Musica(84, 64, "lidia", "1 2 6 4 1 5 2 1 1 2 5 1 4 6 2 1", eco=(0.8, 0.4), alvo=0.1)
    ida = "1 . 1 . 2 . 3 . | 5 . . 8 . . 9 . | 8 . 6 . 3 . 6 . | 8 . . 6 . . 4 . | 5 . 5 . 8 . 10 . | 9 . . 7 . . 5 . | 6 . 4 . 2 . 4 . | 5 . . 3 . . 1 ."
    volta = " | ".join(" ".join(reversed(c.split())) for c in reversed(ida.split("|")))
    m.voz("caixinha", 0.4, ida + " | " + volta, oitava=1, pan=-0.45).voz("caixinha", 0.22, volta + " | " + ida, oitava=0, pan=0.45)
    m.voz("cama", 0.24, "[1 5 9] - - - - - - -", rel=True, oitava=-1).voz("baixo", 0.4, "1 - - - - - . .", rel=True, oitava=-2)
    m.voz("corda", 0.26, "1 5 8 12 12 8 5 1", rel=True, oitava=-1, pan=0.2).voz("sopro", 0.13, "5 - - - 6 - - - | 5 - - - - - - -", oitava=1, de=4, ate=12, pan=0.1).voz("triangulo", 0.07, "x......x", pan=-0.5)
    return m


def carcereiro(): # chaves e passos
    m = Musica(126, 50, "dorica", "1 1 4 1 1 1 5 1 4 4 6 6 2 5 1 5", eco=(0.4, 0.2), alvo=0.14)
    m.voz("sanfona", 0.46, "1 . 1 3 . 4 5 . | 5 4 3 1 . . . . | 4 . 4 6 . 7 8 . | 8 7 5 3 . . . . | 1 . 1 3 . 4 5 . | 8 . 7 . 5 . 4 . | 5 5 6 6 7 7 9 9 | 8 - - . . . . . |"
          "8 . 8 6 . 6 4 . | 6 8 10 8 6 . . . | 10 . 10 8 . 8 6 . | 8 6 5 3 1 . . . | 2 4 6 8 9 8 6 4 | 5 7 9 11 9 7 5 4 | 3 . 1 . 3 . 5 . | 7 . . 7 7 . . .", oitava=1, pan=-0.1, curto=0.8)
    m.voz("baixo", 0.95, "1 . 1 . 1 . b3 4", rel=True, oitava=-1).voz("pulso", 0.24, "1 . . 1 . . 1 .", rel=True, oitava=1, pan=0.35, curto=0.5)
    m.voz("surdo", 0.95, "x...x..."). voz("caixa", 0.36, "..x...x. | ..x..xxo", pan=0.1).voz("triangulo", 0.26, "..xx..x. | .x..xx.x", pan=0.45).voz("triabafado", 0.26, "xx.xx.xx", pan=-0.45).voz("mesa", 0.5, "x..x..x.", pan=-0.2)
    return m


def prefeito(): # cânone: o irmão repete tudo um compasso depois, ao contrário
    m = Musica(144, 54, "harmonica", "1 1 5 5 1 1 5 1 4 4 1 1 5 5 1 1", eco=(0.45, 0.22), alvo=0.14)
    a = "8 . 6 . 4 . 2 . | 3 - 5 - 8 - . . | 7 . 5 . 4 . 2 . | 4 - 5 - 7 - . . | 8 8 6 6 4 4 2 2 | 3 5 8 10 8 5 3 . | 9 . 7 . 5 . 7 . | 8 - - . 8 . . . |"
    a += "11 - 10 8 6 - 4 . | 8 6 4 6 8 - . . | 10 - 9 8 5 - 3 . | 5 3 1 3 5 - . . | 7 9 11 9 7 5 4 2 | 5 7 9 7 5 4 2 0 | 1 1 2 3 5 - 8 - | 8 . . 8 8 . . ."
    cs = [c.strip() for c in _avesso(a, 6).split("|")]; atraso = " | ".join(cs[-1:] + cs[:-1])
    m.voz("sanfona", 0.5, a, oitava=1, pan=-0.6, curto=0.85).voz("orgao", 0.34, atraso, oitava=1, pan=0.6, curto=0.85)
    m.voz("coro", 0.2, "1 - - - 5 - - -", rel=True, oitava=1, de=8).voz("baixo", 0.95, "1 . 1 1 . 1 5 .", rel=True, oitava=-1).voz("pulso", 0.18, "1 5 1 5 1 5 1 5", rel=True, oitava=1, curto=0.4)
    m.voz("surdo", 0.9, "x..x..x. | x..x.xx.").voz("caixa", 0.4, "..x...x. | ..x..xxx").voz("lapis", 0.3, "xoxoxoxo", pan=-0.5).voz("lapis", 0.3, "oxoxoxox", pan=0.5).voz("prato", 0.28, "x....... | ........ | ........ | ........")
    return m


def corrida(): # galope em cima de um colchão
    m = Musica(184, 60, "mixolidia", "1 1 4 1 5 4 1 5 1 1 4 1 7 5 1 1", eco=(0.24, 0.12), alvo=0.145)
    m.voz("sanfona", 0.5, "5 . 5 5 6 . 5 . | 3 . 1 . 3 . 5 . | 8 . 8 8 9 . 8 . | 5 . 3 . 5 - . . | 9 . 9 9 11 . 9 . | 8 . 6 . 4 . 6 . | 5 5 3 3 1 1 3 3 | 2 . 5 . 5 . . . |"
          "10 . 10 9 8 . 5 . | 10 . 10 9 8 . 5 . | 11 . 11 10 8 . 6 . | 10 9 8 7 5 . 3 . | 7 . 9 . 7 . 4 . | 5 . 7 . 9 . 11 . | 1 1 2 3 5 . 8 . | 8 . 8 . 8 . . .", oitava=1, pan=-0.12, curto=0.75)
    m.voz("viola", 0.4, "[1 5] . [3 8] [3 8] [1 5] . [3 8] .", rel=True, oitava=0, pan=0.35, curto=0.5).voz("sopro", 0.24, "8 - - - 10 - - - | 9 - - - 8 - - -", oitava=1, de=8, pan=0.3)
    m.voz("baixo", 0.95, "1 . 5 . 1 . 5 .", rel=True, oitava=-1).voz("bumbo", 0.8, "x...x...").voz("caixa", 0.38, "..x.oxx. | ..x.oxxo").voz("triabafado", 0.3, "xoxxxoxx", pan=0.45).voz("mesa", 0.4, "x.xxx.xx", pan=-0.4).voz("tamborim", 0.2, "x..x..x.", pan=-0.3)
    return m


def fogueira(): # o tema do motel com uma voz só
    m = Musica(72, 57, "menor", "1 4 5 1 1 4 7 1 6 4 1 5 6 5 1 1", eco=(0.7, 0.36), alvo=0.095)
    m.voz("clarinete", 0.34, DELA, oitava=0, pan=-0.2, ate=8)
    m.voz("sopro", 0.24, "8 - - 6 4 - 6 - | 6 - - - . . . . | 5 - - 3 1 - 3 - | 2 - - - . . . . | 6 - - 5 3 - 1 - | 2 - - 4 5 - 7 - | 8 - - - - - - - | . . . . . . . .", oitava=0, pan=-0.2, de=8)
    m.voz("corda", 0.42, "1 . 5 8 10 8 5 .", rel=True, oitava=-1, pan=0.2).voz("cama", 0.16, "[1 5 10] - - - - - - -", rel=True, oitava=-1).voz("baixo", 0.4, "1 - - - . . . .", rel=True, oitava=-1)
    m.voz("caixinha", 0.1, ". . . . . . . . | . . . . 12 . . . | . . . . . . . . | . . 15 . . . . .", oitava=1, pan=0.5).voz("chocalho", 0.05, "o...o...", pan=-0.5)
    return m


# ---------- ato 3: O Crivo. Os primos são 2 3 5 7. A bateria do Pátio só bate nas casas primas do compasso: 2, 3, 5, 7, 11 e 13. ----------
CRIVADO = ".xx.x.x...x.x..."


def baixa(): # samba de quem não foi convidado
    m = Musica(98, 57, "harmonica", "1 1 4 5 1 6 5 1 4 1 5 1 4 1 2/5 1", eco=(0.35, 0.18))
    m.voz("clarinete", 0.4, "5 - . 5 6 5 3 . | 1 - - . . 1 2 3 | 4 - . 4 6 8 6 . | 5 - - - . . . . | 5 - . 5 8 7 5 . | 6 - - 4 3 . 1 . | 2 . 4 . 7 . 5 . | 1 - - - . . . .", oitava=1, pan=-0.1, curto=0.9, ate=8)
    m.voz("viola", 0.5, "8 . 8 6 . 4 6 . | 8 - 5 - 3 - . . | 7 . 7 5 . 4 2 . | 3 - 5 - 8 - . . | 9 . 8 6 . 4 6 . | 8 . 5 3 . 1 3 . | 4 . 4 6 5 . 4 2 | 1 - - - . . . .", oitava=1, pan=0.1, de=8)
    m.voz("corda", 0.4, "[1 5] . . [3 8] . . [1 5] . [3 8] . . [1 5] . [3 8] . . | [1 5] . . [3 8] . [1 5] . . [3 8] . . [1 5] . . [3 8] .", passos=4, rel=True, pan=0.35, curto=0.5)
    m.voz("baixo", 0.75, "1 . . 1 5 . . 5", rel=True, oitava=-1).voz("surdo", 0.8, ". . x . . . x o".replace(" ", "")).voz("tamborim", 0.3, "x.x.xx.x.x.xx.x. | x.x.xx.x.xx.x.xx", passos=4, pan=0.45)
    m.voz("pandeiro", 0.17, "xooxxooxxooxxoox", passos=4, pan=-0.45).voz("chocalho", 0.12, "xoxoxoxo", pan=-0.2).voz("mesa", 0.3, "..x...x. | ..x..xx.", pan=0.2)
    return m


def crivo(): # a cidade de noite: tango que anda encostado na parede
    m = Musica(84, 50, "harmonica", "1 1 4 5 1 6 2/5 1 4 4 1 1 6 4 5 1", eco=(0.6, 0.3), alvo=0.115)
    m.voz("sanfona", 0.36, "2 3 5 7 - - . . | 8 - - 7 5 - - . | 6 - 4 . 2 - 4 . | 5 - - - - - . . | 2 3 5 7 - - . . | 10 - - 8 6 - - . | 4 . 6 . 7 . 5 . | 1 - - - - - . . |"
          "4 6 8 11 - - . . | 10 - - 8 6 - - . | 3 5 8 10 - - . . | 9 - - 8 5 - - . | 6 8 10 13 - - . . | 11 - 10 - 8 - 6 - | 7 - 5 - 4 - 2 - | 1 - - - . . . .", oitava=1, pan=-0.1)
    m.voz("piano", 0.4, "1 . . [5 8 10] . . [5 8 10] .", rel=True, oitava=0, pan=0.3, curto=0.6).voz("baixo", 0.7, "1 - . 1 . . 5 .", rel=True, oitava=-1)
    m.voz("vassourinha", 0.22, "..x...x. | ..x...xo", pan=0.2).voz("tique", 0.14, CRIVADO, passos=4, pan=-0.45).voz("bumbo", 0.4, "x..o..x.")
    m.voz("cama", 0.1, "[1 5 10] - - - - - - -", rel=True, oitava=0, de=8)
    return m


def arquivo(): # quase nada, em ordem
    m = Musica(62, 60, "dorica", "1 4 1 5 6 4 5 1 1 4 6 5 4 5 1 1", eco=(0.7, 0.34), alvo=0.085)
    m.voz("piano", 0.42, "2 - 3 - 5 - 7 - | . . . . . . . . | 7 - 5 - 3 - 2 - | . . . . . . . . | 2 - 3 - 5 - 7 - | 11 - - - . . 13 - | 12 - 9 - 7 - 5 - | 8 - - - . . . .", oitava=0, pan=-0.15)
    m.voz("caixinha", 0.16, ". . . . . . . . | . . 12 . . . 10 . | . . . . . . . . | . . 9 . . . 7 .", oitava=0, pan=0.4)
    m.voz("cama", 0.16, "[1 5 9] - - - - - - -", rel=True, oitava=-1).voz("baixo", 0.36, "1 - - - . . . .", rel=True, oitava=-1).voz("tique", 0.12, "x...o...", pan=0.5).voz("lapis", 0.1, "........ | .....oo. | ........ | ...oooo.", pan=-0.5)
    return m


def cassino(): # quem toca bateria aqui toca em sete
    m = Musica(168, 53, "dorica", "1 1 4 1 6 5 1 5 4 4 1 1 2 5 1 1", tempos=7, eco=(0.3, 0.16), alvo=0.12, balanco=0.26)
    m.voz("trompete", 0.42, "2 - 3 - 5 - 7 - - - . . . . | 8 - 7 5 . 5 3 - - - . . . . | 4 - 6 - 8 - 11 - - - 10 - 8 - | 7 - 5 - - - . . . . . . . . | 6 - 8 - 10 - 8 - 6 - 5 - 3 - | 4 . 4 . 5 - 7 - - - . . . . | 8 - 5 . 3 - 1 - - - . . . . | . . . . . . . . 2 3 5 7 9 11 |"
          "13 - 11 - 8 - 6 - - - . . . . | 11 - 8 - 6 - 4 - - - . . . . | 10 - 8 - 5 - 3 - - - . . . . | . . 1 2 3 5 8 - - - 7 - 5 - | 6 - 4 - 2 - 4 - 6 - 8 - 9 - | 7 . 7 . 9 - 11 - - - 9 - 7 - | 8 - - - - - - - . . . . . . | . . . . . . . . . . . . . .", oitava=1, pan=-0.15, curto=0.9)
    m.voz("piano", 0.38, ". . [3 7 9] . . . [3 7 9] . . [3 7 9] . . [3 7 9] . | [3 7 9] . . . [3 7 9] . . . . [3 7 9] . . . .", rel=True, oitava=0, pan=0.35, curto=0.5)
    m.voz("baixo", 0.8, "1 3 5 6 8 6 5 | 1 5 3 1 -1 0 2", passos=1, rel=True, oitava=-1, curto=0.9)
    m.voz("vassourinha", 0.26, "x.x.xox.x.x.xo", pan=0.15).voz("bumbo", 0.5, "x.....x...x...").voz("caixa", 0.26, "....x.......x. | ....x...o...x.", pan=-0.1).voz("triabafado", 0.2, "..x...x...x..x", pan=0.45)
    return m


def cela(): # três por quatro, de costas para a porta
    m = Musica(70, 55, "menor", "1 6 4 5 1 3 7 5 6 4 1 5 6 5 1 1", tempos=3, eco=(0.7, 0.34), alvo=0.09)
    m.voz("viola", 0.42, "5 - - - 3 - | 1 - - - . . | 6 - - 5 4 - | 2 - - - . . | 5 - - - 8 - | 7 - 5 - 3 - | 4 - - - 2 - | 5 - - - . . |"
          "8 - - - 6 - | 6 - 4 - . . | 5 - - - 3 - | 2 - - - . . | 1 - 1 - 2 - | 3 - 5 - 4 - | 1 - - - - - | . . . . . .", oitava=1, pan=0.1)
    m.voz("corda", 0.4, "1 . 5 8 10 8", rel=True, oitava=-1, pan=-0.25).voz("cama", 0.14, "[1 5 10] - - - - -", rel=True, oitava=-1).voz("mesa", 0.07, "x..... | ......", pan=0.5)
    return m


def patio(): # o chão que conta
    m = Musica(126, 48, "frigia", "1 1 1 1 2 2 1 1 4 4 2 2 1 1 5 5", eco=(0.5, 0.24), alvo=0.125)
    m.voz("pulso", 0.3, "1 . 1 . 1 . 1 1 | 1 . 1 . 3 . 2 .", rel=True, oitava=1, pan=-0.3, curto=0.5)
    m.voz("regua", 0.34, ". 2 3 . 5 . 7 . . . 11 . 13 . . . | . . . . . . . . . . . . . . . . | . 2 3 . 5 . 7 . . . 6 . 5 . . . | . . . . . . . . . . . . . . . .", passos=4, oitava=1, pan=0.3)
    m.voz("coro", 0.2, "8 - - - - - - - | 7 - - - - - - - | 6 - - - - - - - | 5 - - - 4 - 2 -", oitava=0, de=8)
    m.voz("baixo", 0.9, "1 . . 1 . . 1 .", rel=True, oitava=0).voz("surdo", 0.9, "x..x..x. | x..x..xx").voz("caixa", 0.42, CRIVADO, passos=4, pan=0.1).voz("tamborim", 0.24, CRIVADO, passos=4, pan=-0.45)
    m.voz("tique", 0.2, "xoxoxoxo", pan=0.45).voz("prato", 0.22, "x....... | ........ | ........ | ........")
    return m


def ninar(): # sete notas em treze tempos: nunca acerta, e por isso ninguém esquece
    m = Musica(108, 60, "maior", "1 4 6 5 1 4 5 1", tempos=13, eco=(0.6, 0.32), alvo=0.08)
    m.voz("caixinha", 0.4, "5 - 3 - 5 6 - 5 - 3 - 1 - | 4 - 6 - 8 6 - 5 - 4 - 2 - | 3 - 5 - 8 7 - 6 - 5 - 3 - | 4 - 2 - 5 4 - 2 - 0 - 2 - |"
          "5 - 3 - 5 6 - 5 - 3 - 1 - | 4 - 6 - 8 10 - 9 - 8 - 6 - | 5 - 7 - 9 8 - 7 - 5 - 4 - | 3 - 2 - 1 1 - - - - - - -", passos=1, oitava=0, pan=0.1)
    m.voz("coro", 0.12, "3 - - - - - - 5 - - - - - | 4 - - - - - - 6 - - - - - | 3 - - - - - - 1 - - - - - | 2 - - - - - - 0 - - - - -", passos=1, oitava=0, pan=-0.2)
    m.voz("corda", 0.32, "1 . . 5 . . 8 . . 5 . . .", passos=1, rel=True, oitava=-1, pan=-0.3)
    return m


def familia(): # os capangas: dois, três, cinco, sete, e a faca
    m = Musica(148, 52, "harmonica", "1 1 4 1 5 5 1 5 1 6 4 1 2 5 1 1", eco=(0.35, 0.16), alvo=0.145)
    m.voz("sanfona", 0.46, "2 3 5 7 . 7 8 . | 5 . 3 . 1 - . . | 4 6 8 11 . 11 10 . | 8 . 5 . 3 - . . | 9 . 7 . 5 7 9 . | 11 . 9 . 7 - . . | 2 3 5 7 . 7 8 . | 8 8 7 7 5 5 4 2 |"
          "10 - - 8 5 - 8 . | 10 - - 8 6 - 8 . | 11 - - 10 8 - 6 . | 8 - 5 - 3 - . . | 4 6 9 8 6 4 2 . | 5 7 9 11 9 7 5 . | 1 1 2 3 5 . 8 . | 8 . 5 . 1 . . .", oitava=1, pan=-0.15, curto=0.85)
    m.voz("piano", 0.42, "[1 3 5] . [1 3 5] . [1 3 5] . [1 3 5] [1 3 5]", rel=True, oitava=0, pan=0.3, curto=0.35).voz("baixo", 0.95, "1 . 1 . 5 . 5 7", rel=True, oitava=-1)
    m.voz("bumbo", 0.75, "x.x.x.x.").voz("caixa", 0.42, "..x...xo | ..x..xx.", pan=0.1).voz("mesa", 0.35, "...x..x.", pan=-0.4).voz("tique", 0.16, CRIVADO, passos=4, pan=0.45).voz("prato", 0.25, "x....... | ........ | ........ | ........")
    return m


def noventaum(): # o mais puro dos puros. A cantiga da caixa de sapato está escondida no meio, e ele não reparou
    m = Musica(156, 50, "harmonica", "1 1 5 1 4 4 5 5 1 6 4 5 1 4 5 1", eco=(0.4, 0.18), alvo=0.15)
    a = "2 3 5 7 9 . 7 . | 8 . 5 . 3 . 1 . | 2 4 5 7 9 . 11 . | 10 - 8 - 5 - . . | 4 6 8 11 13 . 11 . | 10 . 8 . 6 . 4 . | 7 9 11 9 7 5 4 2 | 5 . 5 . 5 5 . ."
    m.voz("trompete", 0.4, a, oitava=1, pan=-0.2, curto=0.8, ate=8).voz("orgao", 0.26, a, oitava=0, pan=0.25, curto=0.7, ate=8)
    m.voz("caixinha", 0.44, "5 - - 3 - - 5 - | 6 - - 5 - - 3 - | 1 - - - 4 - - 6 | - - 8 - 7 - 5 - | 5 - - 3 - - 5 - | 6 - - 8 - - 6 - | 5 - 4 - 2 - 0 - | 1 - - - . . . .", oitava=1, de=8)
    m.voz("coro", 0.18, "[1 5] - - - - - - -", rel=True, oitava=0, de=8)
    m.voz("pulso", 0.2, "1 1 5 1 1 5 1 5", rel=True, oitava=1, pan=0.4, curto=0.4).voz("baixo", 1.0, "1 1 . 1 . 1 5 7", rel=True, oitava=-1)
    m.voz("surdo", 0.95, "x..x..x. | x..x.xxx").voz("caixa", 0.46, CRIVADO, passos=4, pan=0.1).voz("tamborim", 0.24, "x.xx.xx.", pan=-0.45).voz("prato", 0.32, "x....... | ........ | ....x... | ........")
    return m


def torre97(): # caixinha de música com a corda quase no fim
    m = Musica(104, 58, "harmonica", "1 1 4 5 1 6 5 1 4 4 1 1 2 5 1 1", tempos=3, eco=(0.6, 0.3), alvo=0.09)
    m.voz("caixinha", 0.42, "8 - 7 8 5 - | 3 - - - . . | 6 - 5 6 4 - | 2 - - - . . | 8 - 7 8 10 - | 9 - 8 - 6 - | 7 - 5 - 4 - | 3 - - - . . |"
          "11 - 10 11 8 - | 6 - - - . . | 10 - 9 10 8 - | 5 - - - . . | 6 - 8 - 9 - | 7 - 9 - 11 - | 8 - - - - - | . . . . . .", oitava=1, pan=0.1)
    m.voz("piano", 0.28, "1 . [5 8] . [5 8] .", rel=True, oitava=0, pan=-0.3, curto=0.6).voz("cama", 0.1, "[1 5] - - - - -", rel=True, oitava=0).voz("tique", 0.16, "x.o.o.", pan=0.5)
    return m


def madrinha(): # a mesma caixinha, com pressa e agulha
    m = Musica(186, 58, "harmonica", "1 1 4 5 1 6 5 1 4 4 1 1 2 5 1 1 6 6 1 1 5 5 1 1 4 4 1 1 2 5 1 5", tempos=3, eco=(0.45, 0.2), alvo=0.145)
    a = "8 . 7 8 5 . | 3 . 5 . 8 . | 6 . 5 6 4 . | 2 . 4 . 7 . | 8 . 7 8 10 . | 9 . 8 . 6 . | 7 9 7 5 4 2 | 3 . 1 . . . | 11 . 10 11 8 . | 6 . 8 . 11 . | 10 . 9 10 8 . | 5 . 8 . 10 . | 6 8 9 8 6 4 | 7 9 11 9 7 5 | 8 . 8 . 8 . | 8 . . . . ."
    b = "13 - - 10 8 - | 13 - - - 12 - | 12 - - 10 8 - | 5 - - - . . | 11 - - 9 7 - | 11 - - - 12 - | 10 - - 8 5 - | 3 - - - . . | 4 6 8 11 8 6 | 4 6 8 11 13 11 | 3 5 8 10 8 5 | 3 5 8 10 12 10 | 2 4 6 9 6 4 | 5 7 9 11 9 7 | 8 - - - - - | 7 9 11 9 7 5"
    m.voz("caixinha", 0.5, a, oitava=1, pan=0.1, ate=16).voz("sanfona", 0.4, b, oitava=0, pan=-0.15, de=16, curto=0.9).voz("caixinha", 0.24, "8 . 10 . 12 . | 12 . 10 . 8 .", rel=True, oitava=1, pan=0.4, de=16)
    m.voz("orgao", 0.24, ". . [3 5 8] . [3 5 8] .", rel=True, oitava=0, pan=-0.35, curto=0.5).voz("baixo", 0.95, "1 . . . 5 . | 1 . 5 . 3 .", rel=True, oitava=-1).voz("coro", 0.15, "[1 5] - - - - -", rel=True, oitava=0, de=16)
    m.voz("surdo", 0.85, "x..... | x...x.").voz("caixa", 0.34, "..x.x. | ..x.xo", pan=0.1).voz("tique", 0.3, "xoxoxo", pan=0.5).voz("tique", 0.22, "ox.xox", pan=-0.5).voz("prato", 0.26, "x..... | ...... | ...... | ......")
    return m


def quinteto(): # cinco homens de paetê, cada um a uma sexta do outro
    m = Musica(76, 57, "maior", "1 6 4 5 1 6 2/5 1 4 5 3 6 2 5 1 1", eco=(0.55, 0.28), alvo=0.115, balanco=0.18)
    a = "5 - 3 - 5 - 8 - | 8 - 6 - 3 - . . | 6 - 4 - 6 - 8 - | 7 - 5 - 2 - . . | 5 - 3 - 5 - 10 - | 10 - 8 - 6 - . . | 9 - 8 - 7 - 6 - | 5 - - - - - . . |"
    a += "8 - 6 - 8 - 11 - | 9 - 7 - 9 - . . | 10 - 7 - 5 - 7 - | 8 - 6 - 3 - . . | 6 - 8 - 9 - 11 - | 9 - 7 - 5 - 7 - | 8 - - - - - - - | . . . . . . . ."
    baixa6 = " | ".join(" ".join(str(int(x) - 5) if x not in "-." else x for x in c.split()) for c in a.split("|"))
    m.voz("coro", 0.3, a, oitava=1, pan=0.2, curto=0.95).voz("coro", 0.28, baixa6, oitava=1, pan=-0.2, curto=0.95).voz("trompete", 0.2, ". . . . . . . . | . . . . 8 10 12 - | . . . . . . . . | . . . . 12 11 9 7", oitava=0, pan=0.4)
    m.voz("piano", 0.36, "[1 3 5] . . [1 3 5] . [1 3 5] . .", rel=True, oitava=0, pan=-0.35, curto=0.6).voz("baixo", 0.7, "1 - . 5 8 - 5 .", rel=True, oitava=-1)
    m.voz("bumbo", 0.5, "x..xx...").voz("vassourinha", 0.28, "..x...x.", pan=0.1).voz("palma", 0.16, "..x...x.", pan=0.3).voz("chocalho", 0.14, "xoxoxoxo", pan=-0.4)
    return m


def amanhecer(): # o muro ficando baixo
    m = Musica(80, 60, "maior", "1 5 6 4 1 5 4 5 6 3 4 1 2 5 1 1", eco=(0.6, 0.3), alvo=0.11)
    m.voz("viola", 0.55, "1 1 2 3 5 - - - | 7 - 5 - 2 - . . | 3 3 5 6 8 - - - | 6 - 5 - 4 - . . | 1 1 2 3 5 - 8 - | 9 - 7 - 5 - . . | 8 - 6 - 4 - 6 - | 5 - - - . . . . |"
          "10 - 8 - 6 - 8 - | 7 - 5 - 3 - . . | 6 - 8 - 11 - 8 - | 10 - - - 8 - . . | 4 - 6 - 9 - 8 - | 7 - 9 - 11 - 9 - | 8 - - - - - - - | . . . . . . . .", oitava=1, pan=-0.1)
    m.voz("sopro", 0.24, "5 - - - 3 - - - | 2 - - - . . . . | 1 - - - 3 - - - | 4 - - - . . . .", oitava=1, pan=0.3, de=8).voz("corda", 0.42, "1 . 5 8 10 8 5 .", rel=True, oitava=-1, pan=0.3)
    m.voz("cama", 0.18, "[1 5 10] - - - - - - -", rel=True, oitava=-1).voz("baixo", 0.5, "1 - - - 5 - 1 .", rel=True, oitava=-1).voz("mesa", 0.1, "x...o... | x...o.o.", pan=0.4, de=4).voz("chocalho", 0.09, "o.o.o.oo", pan=-0.4, de=8)
    return m


def dueto(): # o pai conta cinco, o filho conta sete. De trinta e cinco em trinta e cinco, os dois caem juntos
    m = Musica(172, 57, "mixolidia", "1 4 6 5", tempos=35, eco=(0.4, 0.2), alvo=0.13)
    m.voz("viola", 0.62, " ".join(["1 3 5 9 7"] * 7), passos=1, rel=True, oitava=0, pan=-0.35).voz("viola", 0.4, " ".join(["8 . . 5 ."] * 7), passos=1, rel=True, oitava=0, pan=-0.35, de=2)
    m.voz("marimba", 0.46, " ".join(["8 . 5 . 6 5 ."] * 5), passos=1, rel=True, oitava=1, pan=0.35).voz("caixa", 0.4, "x.o.xo." * 5, passos=1, pan=0.35).voz("bumbo", 0.7, "x...x.." * 5, passos=1, pan=0.15)
    junto = "x" + "." * 34
    m.voz("surdo", 1.0, junto, passos=1).voz("prato", 0.5, junto, passos=1).voz("palma", 0.5, junto, passos=1).voz("sino", 0.3, "[1 5 8 10] - - - " + ". " * 31, passos=1, rel=True, oitava=1)
    m.voz("cama", 0.14, "[1 5 10] " + "- " * 34, passos=1, rel=True, oitava=0, de=1).voz("baixo", 0.6, " ".join(["1 . . 5 ."] * 7), passos=1, rel=True, oitava=-1)
    return m


def ponteio(): # o Cinco sozinho no meio da rua: os graus dele (1 3 5 7 9) e, sem ele reparar, o tema dela. Toca por cima da música do lugar
    m = Musica(158, 60, "mixolidia", "1 4 1 5", tempos=5, eco=(0.3, 0.12), alvo=0.11)
    m.voz("viola", 0.8, "1 . 3 . 5 . 7 . 9 . | 8 . 6 4 . . 6 - - . | 1 1 2 3 5 . 8 . 7 . | 5 . 9 7 . . 5 - - .", oitava=1, curto=0.9)
    m.voz("viola", 0.45, "1 . [3 5] 1 . [3 5] 1 . [3 5] .", rel=True, pan=0.2, curto=0.6).voz("mesa", 0.3, "x..o..x.o.", pan=-0.2)
    return m


TODAS = {f.__name__: f for f in (titulo, casa, vila, pomar, escola, perigo, luta, chefe, estrada, desparelha, taverna, porao, somados, torre, onze, valsa, fuga,
                                 parelha, motel, cartorio, avulsos, palacio, carcereiro, prefeito, corrida, fogueira,
                                 baixa, crivo, arquivo, cassino, cela, patio, ninar, familia, noventaum, torre97, madrinha, quinteto, amanhecer, dueto, ponteio)}

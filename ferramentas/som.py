#!/usr/bin/env python3
"""Gera toda a música e todos os efeitos do jogo, do zero, só com numpy.

    python3 ferramentas/som.py            refaz tudo
    python3 ferramentas/som.py vila luta  refaz só essas músicas
    python3 ferramentas/som.py efeitos    refaz só os efeitos

As partituras ficam em musicas.py. Aqui ficam os instrumentos, a sala (eco) e os efeitos.
O laço das músicas não tem emenda: tudo que passa do fim entra de volta pelo começo.
"""
import subprocess, sys, wave
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np

SR = 44100
SAIDA = Path(__file__).resolve().parent.parent / "jogo" / "som"
TAU = 2 * np.pi


def tempo(s): return np.arange(int(s * SR)) / SR
def hz(midi): return 440.0 * 2 ** ((midi - 69) / 12)
def seno(f, t): return np.sin(TAU * f * t)
def sorteio(semente=0): return np.random.default_rng(semente)


def envelope(n, ataque=0.005, solta=0.05):
    """Sobe no ataque, desce na solta, 1 no meio."""
    e = np.ones(n); a = min(n, max(1, int(ataque * SR))); s = min(n, max(1, int(solta * SR)))
    e[:a] *= np.linspace(0, 1, a); e[-s:] *= np.linspace(1, 0, s) ** 1.5
    return e


def filtro(x, baixo=0.0, alto=1e9, ordem=2):
    """Passa-banda suave no espectro."""
    n = 1 << int(np.ceil(np.log2(len(x) + 1))); X = np.fft.rfft(x, n); f = np.fft.rfftfreq(n, 1 / SR)
    g = 1 / np.sqrt(1 + (f / alto) ** (2 * ordem))
    if baixo > 0: g = g / np.sqrt(1 + (baixo / np.maximum(f, 1e-3)) ** (2 * ordem))
    return np.fft.irfft(X * g, n)[:len(x)]


# ---------- instrumentos: (frequência, duração em s) → onda ----------
def marimba(f, d):
    t = tempo(min(1.6, 0.35 + 90 / f)); k = 5.0 * (f / 300) ** 0.45
    x = seno(f, t) * np.exp(-k * t) + 0.32 * seno(3.93 * f, t) * np.exp(-k * 3.2 * t) + 0.1 * seno(9.4 * f, t) * np.exp(-k * 9 * t)
    return x * envelope(len(x), 0.002, 0.05)


def caixinha(f, d):
    t = tempo(1.9); x = seno(f, t) * np.exp(-2.6 * t) + 0.4 * seno(2.76 * f, t) * np.exp(-5 * t) + 0.16 * seno(5.4 * f, t) * np.exp(-9 * t)
    return x * envelope(len(x), 0.001, 0.1)


def corda(f, d, brilho=0.5, vida=0.996):
    """Corda beliscada (Karplus-Strong), um período por vez."""
    n = max(8, int(SR / f)); q = int((d + 0.5) * f) + 2; r = sorteio(int(f * 10))
    p = r.uniform(-1, 1, n); p = brilho * p + (1 - brilho) * np.convolve(np.r_[p, p, p], np.ones(9) / 9, "same")[n:2 * n]; p -= p.mean()
    s = np.empty(q * n)
    for i in range(q): s[i * n:(i + 1) * n] = p; p = vida * (0.5 * p + 0.5 * np.roll(p, 1))
    # o período inteiro e o meio atraso do filtro desafinam a corda: estica de volta
    m = int(len(s) * (SR / f) / (n + 0.5)); x = np.interp(np.linspace(0, len(s) - 1, m), np.arange(len(s)), s)
    n2 = min(len(x), int((d + 0.45) * SR)); return x[:n2] * envelope(n2, 0.001, 0.4) * 0.9


def viola(f, d): # cordas em pares, como a viola caipira
    a = corda(f, d, 0.75, 0.997); b = corda(f * 1.0035, d, 0.75, 0.997); n = min(len(a), len(b)); return 0.6 * (a[:n] + b[:n])


def baixo(f, d):
    t = tempo(d + 0.12); x = seno(f, t) + 0.35 * seno(2 * f, t) * np.exp(-5 * t) + 0.12 * seno(3 * f, t) * np.exp(-8 * t)
    return np.tanh(1.5 * x) * 0.75 * np.exp(-0.9 * t) * envelope(len(t), 0.006, 0.12)


def sopro(f, d):
    t = tempo(d + 0.1); v = 1 + 0.0045 * np.sin(TAU * 5.1 * t) * np.clip(t * 3 - 0.5, 0, 1); fase = TAU * f * np.cumsum(v) / SR
    x = np.sin(fase) + 0.22 * np.sin(2 * fase) + 0.12 * np.sin(3 * fase) + 0.03 * np.sin(5 * fase)
    ar = filtro(sorteio(3).normal(0, 1, len(t)), f, f * 3) * 0.05
    return (x + ar) * envelope(len(t), 0.045, 0.1) * 0.8


def clarinete(f, d):
    t = tempo(d + 0.08); v = 1 + 0.003 * np.sin(TAU * 4.6 * t); fase = TAU * f * np.cumsum(v) / SR
    x = sum(np.sin(k * fase) / k ** 1.25 for k in (1, 3, 5, 7, 9) if k * f < SR / 2.5)
    return x * envelope(len(t), 0.03, 0.08) * 0.7


def sanfona(f, d):
    t = tempo(d + 0.07); x = 0
    for des, g in ((1.0, 1.0), (1.0058, 0.8)):
        x = x + g * sum(np.sin(TAU * k * f * des * t) * (0.85 ** k) / k ** 0.55 for k in range(1, 12) if k * f < SR / 2.5)
    return x * envelope(len(t), 0.02, 0.07) * (1 + 0.08 * np.sin(TAU * 5.5 * t)) * 0.33


def orgao(f, d):
    t = tempo(d + 0.1); return sum(g * seno(k * f, t) for k, g in ((0.5, 0.5), (1, 1), (2, 0.6), (3, 0.25), (4, 0.3), (6, 0.12)) if k * f < SR / 2.5) * envelope(len(t), 0.02, 0.1) * 0.5


def piano(f, d): # de salão, um pouco desafinado
    t = tempo(max(d, 0.25) + 0.25); x = sum(a * seno(f * k * (1 + 0.0004 * k * k), t) * np.exp(-(1.6 + 0.9 * k) * t) for k, a in ((1, 1), (2, 0.6), (3, 0.34), (4, 0.2), (5, 0.12), (7, 0.05)))
    return (x + 0.45 * seno(f * 1.004, t) * np.exp(-3 * t)) * envelope(len(t), 0.002, 0.2) * 0.62


def trompete(f, d): # com surdina
    t = tempo(d + 0.06); v = 1 + 0.006 * seno(5.4, t) * np.clip((t - 0.18) * 5, 0, 1); fase = TAU * f * np.cumsum(v) / SR
    x = sum(np.sin(fase * k) * a for k, a in ((1, 0.45), (2, 0.6), (3, 0.8), (4, 0.62), (5, 0.45), (6, 0.32), (8, 0.18)))
    return filtro(x, 350, 5200) * envelope(len(t), 0.03, 0.07) * 0.4


def cama(f, d): # notas longas de fundo
    t = tempo(d + 0.7); x = 0
    for des in (0.996, 1.0, 1.0045): x = x + sum(np.sin(TAU * k * f * des * t + k) / k ** 1.7 for k in range(1, 8) if k * f < SR / 2.5)
    return x * envelope(len(t), min(0.45, d * 0.5), 0.7) * 0.32


def coro(f, d):
    t = tempo(d + 0.5); x = 0; r = sorteio(7)
    for _ in range(5):
        fase = TAU * f * np.cumsum(1 + 0.004 * np.sin(TAU * r.uniform(4, 6) * t + r.uniform(0, 6)) + r.uniform(-0.004, 0.004)) / SR
        for k in range(1, 14):
            h = k * f
            if h > 5000: break
            x = x + np.sin(k * fase) * (np.exp(-((h - 420) / 220) ** 2) + 0.55 * np.exp(-((h - 900) / 260) ** 2) + 0.09 * np.exp(-((h - 2700) / 500) ** 2) + 0.05)
    return x * envelope(len(t), min(0.18, d * 0.5), 0.5) * 0.24


def pulso(f, d): # a voz seca das máquinas da Régua
    t = tempo(d + 0.03); x = sum(np.sin(TAU * k * f * t) * np.sin(np.pi * k * 0.25) / k for k in range(1, 24) if k * f < SR / 2.5)
    return x * envelope(len(t), 0.003, 0.03) * np.exp(-1.2 * t) * 0.8


def regua(f, d): # régua presa na mesa: a vibração sobe conforme encurta
    t = tempo(0.7); fase = TAU * np.cumsum(f * (1 + 0.55 * t)) / SR; x = np.sin(fase) + 0.5 * np.sin(2.0 * fase) + 0.3 * np.sin(5.4 * fase) * np.exp(-9 * t)
    return x * (0.65 + 0.35 * np.sign(np.sin(fase * 0.5))) * np.exp(-6.5 * t) * envelope(len(t), 0.002, 0.1)


def sino(f, d):
    t = tempo(3.2); return sum(g * seno(k * f, t) * np.exp(-q * t) for k, g, q in ((0.5, 0.4, 0.8), (1, 1, 1.2), (1.19, 0.5, 1.6), (1.56, 0.35, 2), (2.0, 0.5, 2.4), (2.74, 0.3, 3.4), (3.76, 0.2, 5))) * envelope(len(t), 0.002, 0.3) * 0.5


# ---------- percussão ----------
def _ruido(d, lo, hi, k, sem=1): t = tempo(d); return filtro(sorteio(sem).normal(0, 1, len(t)), lo, hi) * np.exp(-k * t) * envelope(len(t), 0.0008, 0.01)
def bumbo(f, d): t = tempo(0.32); return np.sin(TAU * np.cumsum(48 + 95 * np.exp(-34 * t)) / SR) * np.exp(-9 * t) * 1.25 + 0.25 * np.pad(_ruido(0.02, 800, 5000, 150), (0, len(t) - int(0.02 * SR)))
def surdo(f, d): t = tempo(0.6); return np.sin(TAU * np.cumsum(62 + 30 * np.exp(-22 * t)) / SR) * np.exp(-5 * t) * 1.2
def caixa(f, d): t = tempo(0.2); return _ruido(0.2, 900, 9000, 19) * 1.5 + 0.55 * seno(185, t) * np.exp(-26 * t)
def lapis(f, d): t = tempo(0.07); return _ruido(0.07, 1400, 6500, 85, 4) * 1.7 + 0.5 * seno(1750, t) * np.exp(-95 * t)
def mesa(f, d): t = tempo(0.13); return _ruido(0.13, 160, 1300, 45, 5) * 1.8 + 0.6 * seno(210, t) * np.exp(-42 * t)
def chocalho(f, d): t = tempo(0.09); return _ruido(0.09, 5200, 13000, 30, 6) * np.sin(np.pi * np.clip(t / 0.09, 0, 1)) ** 0.7 * 1.5
def triangulo(f, d): t = tempo(0.55); return (seno(4100, t) + 0.7 * seno(6630, t) + 0.5 * seno(9200, t)) * np.exp(-8 * t) * 0.4
def triabafado(f, d): t = tempo(0.06); return (seno(4100, t) + 0.7 * seno(6630, t)) * np.exp(-65 * t) * 0.5
def palma(f, d):
    x = np.zeros(int(0.2 * SR))
    for i, a in enumerate((0, 0.011, 0.021)): y = _ruido(0.17, 900, 5200, 26 if i == 2 else 90, 10 + i); k = int(a * SR); x[k:k + len(y)] += y[:len(x) - k]
    return x * 1.2
def pandeiro(f, d): t = tempo(0.16); return _ruido(0.16, 5500, 14000, 22, 8) + 0.35 * seno(7300, t) * np.exp(-24 * t)
def tamborim(f, d): t = tempo(0.1); return seno(680, t) * np.exp(-42 * t) * 0.9 + _ruido(0.1, 1500, 7000, 60, 9)
def prato(f, d): return _ruido(1.5, 3500, 15000, 3.1, 12) * 0.9
def vassourinha(f, d): t = tempo(0.24); return _ruido(0.24, 2600, 9500, 11, 14) * np.sin(np.pi * np.clip(t / 0.24, 0, 1)) ** 0.5 * 1.2
def tique(f, d): t = tempo(0.03); return seno(2500, t) * np.exp(-170 * t) + 0.5 * seno(5100, t) * np.exp(-260 * t)


PERCUSSAO = {"bumbo", "surdo", "caixa", "lapis", "mesa", "chocalho", "triangulo", "triabafado", "palma", "pandeiro", "tamborim", "prato", "tique", "vassourinha"}


# ---------- sala ----------
def eco(x, tamanho=0.5, quanto=0.2, circular=True):
    """Reverberação por convolução com ruído que morre. Circular: o rabo volta para o começo do laço."""
    n = len(x); m = int(SR * (0.4 + 2.4 * tamanho)); t = np.arange(m) / SR; out = np.empty_like(x)
    for c in range(2):
        r = filtro(sorteio(40 + c).normal(0, 1, m) * np.exp(-t * (6.9 / (0.4 + 2.2 * tamanho))), 180, 5200); r /= np.sqrt((r ** 2).sum()); r = np.r_[np.zeros(int(0.012 * SR)), r]
        if circular:
            k = np.zeros(n); q = min(n, len(r)); k[:q] = r[:q]
            y = np.fft.irfft(np.fft.rfft(x[:, c]) * np.fft.rfft(k), n)
        else:
            N = 1 << int(np.ceil(np.log2(n + len(r)))); y = np.fft.irfft(np.fft.rfft(x[:, c], N) * np.fft.rfft(r, N), N)[:n]
        out[:, c] = x[:, c] + quanto * y
    return out


def fechar(x, alvo=0.13):
    """Acerta o volume pela energia média e amacia os picos."""
    e = np.sqrt((x ** 2).mean()); x = x * (alvo / max(e, 1e-6)); return np.tanh(x * 1.1) / 1.1 * 0.96


def gravar_wav(nome, x, sr=SR):
    y = (np.clip(x, -1, 1) * 32767).astype("<i2")
    with wave.open(str(nome), "wb") as w: w.setnchannels(1 if y.ndim == 1 else 2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(y.tobytes())


def gravar_ogg(nome, x):
    y = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "3", "-map_metadata", "-1", "-bitexact", str(nome)], input=y, check=True)


# ---------- efeitos ----------
def juntar(*partes):
    """partes: (segundo em que entra, onda, volume)"""
    n = max(int(a * SR) + len(x) for a, x, _ in partes); y = np.zeros(n)
    for a, x, v in partes: k = int(a * SR); y[k:k + len(x)] += v * x
    return y
def desliza(f0, f1, d, curva=1.0): t = tempo(d); return np.sin(TAU * np.cumsum(f0 + (f1 - f0) * (t / d) ** curva) / SR)
def notas(inst, lista, passo=0.08, vol=0.6, dur=0.3): return juntar(*[(i * passo, inst(hz(n), dur), vol) for i, n in enumerate(lista) if n])


def efeitos():
    g = sorteio(99)
    def papel(d, k=9, lo=1200, hi=9000, s=20):
        t = tempo(d); grao = np.repeat(sorteio(s).uniform(0.2, 1, int(d * 160) + 2), SR // 160 + 1)[:len(t)]
        return filtro(sorteio(s + 1).normal(0, 1, len(t)), lo, hi) * grao * np.exp(-k * t) * envelope(len(t), 0.006, 0.05)
    E = {}
    E["foco"] = lapis(0, 0) * 0.35
    E["passa"] = juntar((0, lapis(0, 0), 0.4), (0.0, marimba(hz(79), 0.1)[:4000] * envelope(4000, 0.001, 0.05), 0.3))
    E["confirma"] = notas(marimba, [72, 79], 0.055, 0.5)
    E["nao"] = notas(marimba, [55, 54], 0.09, 0.6)
    E["pagina"] = papel(0.32, 8) * 0.8
    E["voz"] = clarinete(hz(67), 0.035) * 0.35
    E["passo"] = mesa(0, 0) * 0.45
    E["encontro"] = juntar((0, papel(0.25, 6, s=24), 0.7), (0.02, regua(hz(45), 0.5), 0.6), (0.16, notas(marimba, [64, 70, 76], 0.05), 0.8), (0.32, prato(0, 0), 0.25))
    E["tremor"] = juntar((0, filtro(g.normal(0, 1, SR), 25, 120) * envelope(SR, 0.08, 0.6) * 2.2, 1.0), (0.05, surdo(0, 0), 0.6), (0.35, surdo(0, 0), 0.5), (0.6, surdo(0, 0), 0.4))
    E["pega"] = notas(marimba, [76, 83], 0.06, 0.55)
    E["rasga"] = juntar((0, papel(0.42, 3.5, 900, 11000, 30), 1.2), (0.25, papel(0.2, 10, 900, 11000, 33), 0.9))
    E["grupo"] = juntar((0, notas(marimba, [60, 60, 62, 64, 67, 72], 0.09, 0.55), 1), (0.45, caixinha(hz(84), 1), 0.25))
    E["missao"] = juntar((0, lapis(0, 0), 0.6), (0.06, notas(caixinha, [79, 84], 0.09, 0.32), 1))
    E["nota"] = juntar((0, papel(0.12, 18, s=36), 0.5), (0.1, papel(0.14, 15, s=38), 0.5), (0.22, lapis(0, 0), 0.4))
    E["vestigio"] = juntar((0, notas(caixinha, [71, 78, 83], 0.07, 0.3), 1), (0, desliza(300, 900, 0.22) * envelope(int(0.22 * SR), 0.05, 0.12), 0.18))
    E["moeda"] = notas(caixinha, [88, 95], 0.05, 0.3)
    E["nivel"] = juntar((0, notas(marimba, [60, 64, 67, 72, 76, 79, 84], 0.07, 0.5), 1), (0.42, caixinha(hz(96), 1), 0.22), (0.42, cama(hz(72), 0.5), 0.3))
    E["sinal"] = juntar((0, notas(sino, [60, 67], 0.16, 0.45), 1), (0.32, notas(caixinha, [72, 76, 79, 84], 0.06, 0.28), 1))
    E["mudou"] = juntar((0, desliza(180, 720, 0.5, 2) * envelope(int(0.5 * SR), 0.1, 0.05), 0.28), (0.48, notas(marimba, [60, 67, 74], 0.0, 0.4), 1), (0.48, bumbo(0, 0), 0.6), (0.5, caixinha(hz(86), 1), 0.25))
    E["memoria"] = juntar((0, notas(caixinha, [67, 67, 69, 71, 74, 79], 0.2, 0.3), 1), (0, cama(hz(55), 1.3), 0.35))
    t = tempo(3.9); sobe = np.sin(TAU * np.cumsum(70 * 2 ** (t * 0.85)) / SR) * (t / 3.9) ** 1.6
    E["soma1"] = juntar((0, sobe * envelope(len(t), 0.2, 0.04), 0.35), (0, filtro(g.normal(0, 1, len(t)), 300, 4000) * (t / 3.9) ** 2.5 * envelope(len(t), 0.1, 0.03), 0.5), *[(3.9 - 3.9 * 0.82 ** k, surdo(0, 0), 0.2 + 0.03 * k) for k in range(12)])
    E["soma2"] = juntar((0, bumbo(0, 0), 1.0), (0, prato(0, 0), 0.6), (0, surdo(0, 0), 0.8), (0.02, notas(sino, [60, 67, 72, 76], 0.0, 0.32), 1), (0.05, coro(hz(60), 1.6), 0.5), (0.05, coro(hz(67), 1.6), 0.4))
    E["dorme"] = notas(caixinha, [79, 76, 72, 67], 0.22, 0.3)
    E["lanca"] = juntar((0, filtro(g.normal(0, 1, int(0.3 * SR)), 500, 3500) * np.sin(np.pi * np.linspace(0, 1, int(0.3 * SR))) ** 2, 0.55), (0, desliza(260, 620, 0.28) * envelope(int(0.28 * SR), 0.03, 0.1), 0.2))
    E["acerta"] = juntar((0, mesa(0, 0), 0.9), (0, bumbo(0, 0), 0.65), (0.01, marimba(hz(50), 0.2), 0.5), (0.0, papel(0.1, 30, s=44), 0.6))
    E["cresce"] = juntar((0, desliza(180, 560, 0.3, 1.4) * envelope(int(0.3 * SR), 0.02, 0.1), 0.35), (0.12, notas(marimba, [55, 62, 67], 0.05, 0.45), 1))
    E["resto"] = juntar((0, notas(clarinete, [59, 65, 58], 0.075, 0.35, 0.06), 1), (0.22, lapis(0, 0), 0.6), (0.3, lapis(0, 0), 0.4))
    E["crise"] = juntar((0, desliza(700, 160, 0.55) * (1 + 0.6 * seno(11, tempo(0.55))) * envelope(int(0.55 * SR), 0.01, 0.15), 0.3), (0.0, regua(hz(52), 0.5), 0.4), (0.4, regua(hz(47), 0.5), 0.4))
    E["zerou"] = juntar((0, desliza(520, 60, 0.45, 0.7) * envelope(int(0.45 * SR), 0.005, 0.1), 0.4), (0.42, bumbo(0, 0), 0.7), (0.44, papel(0.3, 12, 500, 5000, 50), 0.5))
    E["igualou"] = juntar((0, notas(caixinha, [72, 72], 0.17, 0.36), 1), (0.34, notas(sino, [60, 64, 67], 0.0, 0.3), 1), (0.34, coro(hz(60), 0.9), 0.35), (0.34, coro(hz(64), 0.9), 0.3))
    E["dano"] = juntar((0, mesa(0, 0), 1.0), (0, bumbo(0, 0), 0.7), (0.0, clarinete(hz(48), 0.07), 0.35))
    E["caiu"] = notas(clarinete, [60, 57, 53, 48], 0.13, 0.4, 0.11)
    E["suga"] = juntar(*[(i * 0.07, desliza(300 + 60 * i, 700 + 60 * i, 0.06) * envelope(int(0.06 * SR), 0.01, 0.02), 0.35) for i in range(5)])
    E["respira"] = juntar((0, filtro(g.normal(0, 1, int(0.55 * SR)), 350, 2200) * np.sin(np.pi * np.linspace(0, 1, int(0.55 * SR))) ** 1.5, 0.45), (0.1, notas(marimba, [67, 72], 0.12, 0.3), 1))
    E["rodada"] = juntar((0, tique(0, 0), 0.4), (0.07, tique(0, 0), 0.3))
    E["foge"] = juntar(*[(i * 0.075, mesa(0, 0), 0.55 - 0.05 * i) for i in range(7)], (0, desliza(500, 1100, 0.4) * envelope(int(0.4 * SR), 0.05, 0.2), 0.12))
    # os que a história pede pelo nome
    E["carimbo"] = juntar((0, mesa(0, 0), 1.0), (0, bumbo(0, 0), 0.8), (0.12, papel(0.1, 25, s=60), 0.3))
    E["porta"] = juntar((0, mesa(0, 0), 0.6), (0.1, desliza(210, 160, 0.16) * envelope(int(0.16 * SR), 0.03, 0.05), 0.12), (0.25, mesa(0, 0), 0.7))
    E["portao"] = juntar((0, notas(regua, [50, 55], 0.09, 0.4), 1), (0.25, papel(0.3, 7, 300, 3000, 62), 0.6), (0.5, mesa(0, 0), 0.7))
    E["sirene"] = juntar(*[(i * 0.28, clarinete(hz(74 if i % 2 else 69), 0.24), 0.35) for i in range(6)])
    E["apito"] = juntar((0, (seno(2300, tempo(0.5)) + seno(2360, tempo(0.5))) * (1 + 0.5 * seno(32, tempo(0.5))) * envelope(int(0.5 * SR), 0.02, 0.08), 0.18))
    td = tempo(1.45); E["derivada"] = juntar((0, sum(seno(f, td) for f in (110, 110.8, 220.4)) * (td / 1.45) ** 3, 0.22), (0, desliza(200, 3800, 1.45, 3) * (td / 1.45) ** 2, 0.12), (1.45, filtro(g.normal(0, 1, int(1.6 * SR)), 60, 3500) * np.exp(-3 * tempo(1.6)), 0.9), (1.45, surdo(0, 0), 0.9), (1.47, desliza(900, 40, 1.4, 0.4) * np.exp(-2 * tempo(1.4)), 0.35))
    E["agua"] = filtro(g.normal(0, 1, int(1.0 * SR)), 250, 1800) * np.sin(np.pi * np.linspace(0, 1, SR)) ** 2 * 0.6
    E["vento"] = filtro(g.normal(0, 1, int(1.8 * SR)), 200, 900) * np.sin(np.pi * np.linspace(0, 1, int(1.8 * SR))) ** 2 * 0.8
    E["sinal_longe"] = notas(sino, [48], 0.1, 0.7)
    # o Crivo
    E["crivo"] = juntar((0, filtro(g.normal(0, 1, int(0.5 * SR)), 180, 2600) * envelope(int(0.5 * SR), 0.3, 0.05), 0.35), (0.42, notas(sino, [43, 50], 0.0, 0.6, 0.9), 1), (0.42, bumbo(0, 0), 0.9), (0.44, caixa(0, 0), 0.4))
    E["cai"] = juntar((0, mesa(0, 0), 0.9), (0.03, papel(0.22, 10, 200, 2500, 70), 0.8), (0.1, desliza(260, 45, 0.4, 0.6) * envelope(int(0.4 * SR), 0.01, 0.15), 0.4))
    E["avisa"] = notas(regua, [62, 62], 0.1, 0.35, 0.12)
    E["vassoura"] = juntar((0, papel(0.3, 5, 1800, 9000, 72), 0.6), (0.42, papel(0.3, 5, 1800, 9000, 74), 0.5))
    E["parede"] = juntar((0, bumbo(0, 0), 1.0), (0, surdo(0, 0), 0.9), (0, papel(0.9, 3, 80, 3000, 76), 1.0), *[(0.25 + 0.11 * i, mesa(0, 0), 0.7 - 0.09 * i) for i in range(6)])
    E["agulha"] = juntar((0, triabafado(0, 0), 0.5), (0.09, triabafado(0, 0), 0.4))
    E["fichas"] = juntar(*[(i * 0.045, lapis(0, 0), 0.5 - 0.04 * i) for i in range(9)])
    # a perseguição: um coração, tum-tum
    E["coracao"] = juntar((0, surdo(0, 0)[: int(0.3 * SR)] * envelope(int(0.3 * SR), 0.004, 0.12), 0.9), (0.15, surdo(0, 0)[: int(0.3 * SR)] * envelope(int(0.3 * SR), 0.004, 0.14), 0.6))
    return E


def fazer_efeitos():
    for nome, x in efeitos().items():
        s = np.stack([x, x], 1); s = np.pad(s, ((0, int(0.18 * SR)), (0, 0))); s = eco(s, 0.12, 0.1, circular=False)[:, 0]
        s *= envelope(len(s), 0.0005, 0.05); pico = np.abs(s).max()
        gravar_wav(SAIDA / f"e_{nome}.wav", s * min(1.0, 0.92 / pico))
    return "efeitos"


def main():
    import musicas
    SAIDA.mkdir(parents=True, exist_ok=True); pedidos = sys.argv[1:] or ["efeitos", *musicas.TODAS]
    with ProcessPoolExecutor(3) as p:
        fs = [p.submit(fazer_efeitos) if n == "efeitos" else p.submit(musicas.fazer, n) for n in pedidos]
        for f in fs: print(f.result(), flush=True)


if __name__ == "__main__": main()

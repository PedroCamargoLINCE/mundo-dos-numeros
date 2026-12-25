#!/usr/bin/env python3
"""Efeitos feitos com instrumento gravado, e o ar de cada lugar. Os que são só ruído e pancada continuam em ferramentas/som.py.

    python3 ferramentas/musica/efeitos.py            tudo
    python3 ferramentas/musica/efeitos.py porta vila só esses (efeito ou lugar)

`passo_papel` e os outros chãos saem todos juntos com `passo`.
Efeito que é nota tem a altura registrada em Som.AFINADOS (jogo/som/som.gd): o jogo o toca na nota do acorde da hora.
"""
import os; os.environ.setdefault("OMP_NUM_THREADS", "1")  # noqa: E702
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
import partitura as Q, som, sintetizador as sint
from partitura import SR, filtro, sala, _amostra
from instrumentos import I, P
from scipy.signal import fftconvolve, resample_poly
SAIDA = Path(__file__).resolve().parent.parent.parent / "jogo" / "som"


def inst(nome, notas, dura=1., forca=90):
    """notas: [(segundo, altura, duração[, força])]"""
    b, bank, prog, _, hp, lp, *_ = I[nome]; T = int((dura + 1.2) * SR); ev = []
    for q in notas: t, h, d = q[:3]; f = q[3] if len(q) > 3 else forca; ev += [(t * SR, "on", h, f), ((t + d) * SR, "off", h, 0)]
    return filtro(sint.tocar(b, bank, prog, ev, T).astype(float), hp, lp).mean(1) * 8
def bate(nome, letra="x", ganho=1.):
    hp, lp, _, L = P[nome]; kit, n, f = L[letra]
    if kit == "som": x = getattr(som, n)(0, 0) * .5
    elif kit == "spi": x = _amostra(n)
    else: x = sint.tocar("ms", 128, kit, [(0, "on", n, f), (.3 * SR, "off", n, 0)], int(1.6 * SR)).astype(float).mean(1) * 6
    return filtro(x[:, None], hp, lp)[:, 0] * ganho
def am(nome, tom=1., ganho=1.):
    x = _amostra(nome) * ganho; n = int(len(x) / tom); return np.interp(np.arange(n) * tom, np.arange(len(x)), x) if tom != 1 else x.copy()
def junta(*partes):
    n = max(int(a * SR) + len(x) for a, x, _ in partes); y = np.zeros(n)
    for a, x, v in partes: k = int(a * SR); y[k:k + len(x)] += v * x
    return y
def molha(x, onde, quanto):
    ir = sala(onde).mean(1); return np.r_[x, np.zeros(len(ir) // 2)] + quanto * fftconvolve(x, ir)[:len(x) + len(ir) // 2]
def acaba(x, pico=.85, corte=48):
    """tira o silêncio do fim e do começo e acerta o pico"""
    e = np.abs(x); m = e.max(); vivo = np.flatnonzero(e > m * 10 ** (-corte / 20)); x = x[max(0, vivo[0] - 30):vivo[-1] + 1]; k = min(len(x) // 3, int(.06 * SR)); x[-k:] *= np.linspace(1, 0, k) ** 2; x[:20] *= np.linspace(0, 1, 20); return x / np.abs(x).max() * pico
def ruido(d, s=0): return np.random.default_rng(s).normal(0, 1, int(d * SR))
def faixa(x, lo, hi): return filtro(x[:, None], lo, hi)[:, 0]
def papel(d, s=0, lo=1200, hi=9000, k=6): t = np.arange(int(d * SR)) / SR; g = np.repeat(np.random.default_rng(s).uniform(.1, 1, int(d * 90) + 2), SR // 90 + 1)[:len(t)]; return faixa(ruido(d, s + 1), lo, hi) * g * np.exp(-k * t) * np.minimum(1, t / .008)


def E_foco(): return bate("lapis", "o") , .4
def E_passa(): return junta((0, bate("lapis"), .5), (.004, inst("marimba", [(0, 79, .1, 60)], .2), .4)), .35
def E_confirma(): return inst("marimba", [(0, 72, .1, 84), (.06, 79, .2, 92)], .5), .5
def E_nao(): return junta((0, inst("fagote", [(0, 46, .09, 90), (.12, 45, .16, 96)], .3), 1.)), .5
def E_pega(): return inst("caixinha", [(0, 76, .1, 90), (.06, 83, .3, 100)], .5), .5
def E_moeda(): return junta((0, inst("carrilhao", [(0, 88, .1, 90), (.055, 95, .4, 100)], .6), 1.), (0, bate("triangulo", "m"), .3)), .42
def E_vestigio(): return molha(inst("vidro", [(0, 71, .5, 80), (.09, 78, .5, 84), (.18, 83, .7, 90)], .9), "igreja", .5), .5
def E_missao(): return junta((0, bate("lapis"), .6), (.07, inst("vibrafone", [(0, 67, .3, 88), (.1, 72, .7, 98)], .8), 1.)), .5
def E_nota(): return junta((0, papel(.14, 5), .3), (.13, papel(.12, 7), .25), (.25, bate("lapis"), .5), (.33, bate("lapis", "o"), .5)), .4
def E_pagina(): return junta((0, papel(.34, 9, 900, 9000, 5), 1.)), .4
def E_grupo(): return junta((0, inst("acordeao", [(0, 60, .1), (.1, 60, .1), (.2, 62, .1), (.3, 64, .1), (.4, 67, .2), (.6, 72, .7, 104)], 1.4), 1.), (0, inst("marimba", [(0, 60, .1), (.1, 60, .1), (.2, 62, .1), (.3, 64, .1), (.4, 67, .2), (.6, 72, .4)], 1.2), .8), (.6, bate("prato", "o"), .3)), .7
def E_nivel(): return junta((0, inst("metais", [(0, 60, .1), (.11, 64, .1), (.22, 67, .1), (.33, 72, .75, 112), (.33, 64, .75, 90), (.33, 67, .75, 90)], 1.3), 1.), (.33, bate("prato"), .4), (0, bate("caixaClara"), .3), (.33, bate("bumbao"), .7), (.33, inst("carrilhao", [(0, 84, .5), (.08, 88, .5), (.16, 91, .6)], .9), .25)), .75
def E_sinal(): return molha(junta((0, inst("sinos", [(0, 60, 2, 96), (.18, 67, 2, 100)], 2.2), 1.), (.36, inst("harpa", [(i * .06, h, .8, 84) for i, h in enumerate((72, 76, 79, 84, 88, 91))], 1.4), .8), (.36, inst("coro", [(0, 60, 1.5), (0, 67, 1.5), (0, 76, 1.5)], 1.8), .6)), "igreja", .35), .75
def E_mudou(): return junta((0, am("ambi_swoosh"), .7), (.45, inst("sinos", [(0, 60, .8), (0, 67, .8)], 1.2), .7), (.45, bate("bumbao"), 1.), (.47, inst("harpa", [(i * .035, h, .5) for i, h in enumerate((60, 64, 67, 72, 76, 79, 84))], .9), .8)), .75
def E_memoria(): return molha(junta((0, inst("assobio", [(0, 72, .24, 70), (.26, 72, .24, 72), (.52, 74, .24, 76), (.78, 76, .24, 80), (1.04, 79, 1.1, 84)], 2.2), .8), (0, inst("piano", [(0, 48, 1.8, 60), (.26, 55, 1.6, 54), (.52, 60, 1.4, 54), (1.04, 64, 1.2, 58)], 2.2), 1.)), "palco", .4), .55
def E_dorme(): return molha(inst("caixinha", [(0, 79, .4, 80), (.26, 76, .4, 74), (.54, 72, .4, 68), (.86, 67, 1., 60)], 1.8), "quarto", .5), .5
def E_acerta(): return junta((0, bate("bumbo"), .9), (0, bate("mesa"), .8), (0, inst("marimba", [(0, 50, .2, 118)], .4), .8), (.004, papel(.1, 31, 900, 9000, 26), .6)), .8
def E_cresce(): return junta((0, inst("clarinete", [(0, 55, .08), (.08, 59, .08), (.16, 62, .08), (.24, 67, .3, 110)], .6), .9), (.24, bate("tom", "x"), .5)), .6
def E_igualou(): return molha(junta((0, inst("sinos", [(0, 72, .3, 84), (.2, 72, .3, 84)], .7), .8), (.4, inst("coro", [(0, 60, 1.2), (0, 64, 1.2), (0, 67, 1.2), (0, 72, 1.2)], 1.6), 1.), (.4, inst("sinos", [(0, 60, 1.5), (0, 72, 1.5)], 1.8), .8)), "igreja", .35), .75
def E_caiu(): return inst("trombone", [(0, 60, .16), (.18, 57, .16), (.36, 53, .16), (.54, 48, .6, 80)], 1.2), .6
def E_encontro(): return junta((0, inst("metais", [(0, 57, .07, 110), (.1, 57, .07, 112), (.2, 60, .5, 122), (.2, 64, .5, 112), (.2, 69, .5, 118)], .9), 1.), (0, bate("caixaClara"), .5), (.1, bate("caixaClara"), .5), (.2, bate("prato"), .5), (.2, bate("bumbao"), .9)), .75
def E_resto(): return junta((0, inst("fagote", [(0, 59, .07), (.08, 65, .07), (.16, 58, .12)], .4), 1.), (.24, bate("bloco"), .5), (.32, bate("bloco", "b"), .4)), .55
def E_zerou(): return junta((0, inst("flauta", [(0, 84, .06), (.05, 79, .06), (.1, 74, .06), (.15, 69, .06), (.2, 62, .3, 60)], .6), .6), (.3, bate("bumbao"), .9), (.32, papel(.4, 51, 500, 5000, 7), .6)), .7
def E_respira(): return junta((0, faixa(ruido(.7, 4), 350, 2400) * np.sin(np.pi * np.linspace(0, 1, int(.7 * SR))) ** 1.6, .16), (.12, inst("harpa", [(0, 67, .5, 70), (.09, 72, .5, 74), (.18, 76, .6, 78)], .9), .8)), .45
def _porta(tom=1.): # trinco, folha de madeira e batente
    r = np.random.default_rng(3); n = int(.32 * SR); t = np.arange(n) / SR; ar = filtro(r.normal(0, 1, (n, 1)), 90, 900)[:, 0] * np.sin(np.pi * t / t[-1]) ** 2
    baque = sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * d) for f, a, d in ((74, 1., 16), (131, .6, 24), (212, .35, 34), (377, .2, 50)))
    x = junta((0, _norm(som.lapis(0, 0)), .35), (.03, _norm(ar), .25), (.2, _norm(baque), 1.), (.2, _norm(som.mesa(0, 0)), .45), (.27, _norm(som.lapis(0, 0)), .3)); k = int(len(x) / tom)
    return np.interp(np.arange(k) * tom, np.arange(len(x)), x)
def E_porta(): return junta((0, _porta(), 1.), (.02, bate("mesa"), .5)), .5
def E_portao(): return junta((0, _porta(.62), 1.), (.5, bate("bumbao", "o"), .8), (.1, inst("contrabaixo", [(0, 28, .5, 90), (.05, 29, .4, 70)], .7), .5)), .7
def E_sirene(): return molha(junta(*[(i * .3, inst("trompete", [(0, 74 if i % 2 else 69, .27, 96)], .4), 1.) for i in range(6)]), "rua", .3), .55
def E_apito(): t = np.arange(int(.5 * SR)) / SR; return molha((np.sin(6.283 * 2350 * t) + np.sin(6.283 * 2410 * t)) * (1 + .6 * np.sin(6.283 * 31 * t)) * np.minimum(1, t / .015) * np.minimum(1, (.5 - t) / .06) + faixa(ruido(.5, 8), 1800, 5000) * .25, "rua", .25), .42
def E_carimbo(): return junta((0, bate("mesa", "X"), 1.), (0, bate("bumbo"), .7), (.11, papel(.12, 61, 1000, 8000, 20), .35)), .7
def E_sinal_longe(): return molha(filtro(inst("sinos", [(0, 48, 2.5, 80)], 2.6)[:, None], None, 1400)[:, 0], "igreja", 1.4), .55
def E_parede(): return junta((0, am("misc_cineboom", 1.3), .9), (0, bate("bumbao", "X"), 1.), (0, papel(1.1, 77, 90, 3500, 3), .7), *[(.28 + .1 * i, bate("mesa"), .6 - .07 * i) for i in range(7)]), .9
def E_tremor(): return junta((0, faixa(ruido(1.3, 9), 28, 110) * np.minimum(1, np.arange(int(1.3 * SR)) / 3000) * np.exp(-1.6 * np.arange(int(1.3 * SR)) / SR), 1.4), *[(a, bate("bumbao", "o"), .6) for a in (.05, .34, .62)]), .85
def E_foge(): return junta(*[(i * .075, bate("bloco", "x" if i % 2 else "b"), .7 - .06 * i) for i in range(8)]), .5
def E_fichas(): return junta(*[(i * .047 + (i % 3) * .006, bate("aro"), .6 - .045 * i) for i in range(9)]), .45
def E_crise(): return junta((0, inst("havaiana", [(0, 70, .15), (.1, 69, .15), (.2, 67, .15), (.3, 64, .15), (.4, 60, .3)], .8), .8), (0, inst("tremulo", [(0, 52, .7), (0, 58, .7)], .9), .7)), .6
def E_suga(): return junta((0, am("perc_swash", 1.4), .8), (.05, inst("ocarina", [(i * .05, 72 + 2 * i, .05, 70) for i in range(6)], .4), .4)), .5
def E_lanca(): return am("perc_swash", 1.25), .4
def E_voz(): x = inst("clarinete", [(0, 67, .05, 88)], .12)[int(.012 * SR):int(.1 * SR)]; return x * np.minimum(1, np.linspace(6, 0, len(x))) , .3
# ---- pedidos da história para o ato 4
def _batidas(corte, sala_, q, forte): return molha(filtro(junta(*[(i * .62, junta((0, bate("bumbo", "o"), .8), (0, bate("mesa"), .9), (.002, bate("bloco", "b"), .25)), 1. - .07 * i) for i in range(3)])[:, None], None, corte)[:, 0], sala_, q), forte
def E_batidasCima(): return _batidas(900, "quarto", .9, .5)
def E_batidasBaixo(): x, _ = _batidas(1900, "porao", .45, .8); return np.interp(np.arange(int(len(x) * 1.28)) / 1.28, np.arange(len(x)), x), .8
def E_martelo(): return molha(junta((0, bate("bloco", "x"), .7), (0, bate("mesa", "X"), 1.), (0, bate("aro"), .6)), "salao", .35), .85
def E_geloRacha():
    r = np.random.default_rng(6); x = junta((0, bate("claves"), .8), *[(float(t), am("elec_tick", float(r.uniform(.5, 1.6))), float(r.uniform(.2, .7))) for t in np.sort(r.uniform(0, .55, 14) ** 1.6)], (.1, papel(.5, 91, 2500, 12000, 6), .35), (.02, bate("bumbao", "g"), .5)); return molha(x, "gelo", .3), .8
def E_baixa(): x, _ = E_carimbo(); return junta((0, x, 1.), (.2, inst("carrilhao", [(0, 84, .3), (.07, 88, .3), (.14, 91, .5)], .7), .5)), .75
def E_juros(): return junta(*[(i * .085, inst("carrilhao", [(0, 76 + 2 * i, .2, 74 + 5 * i)], .3), .8) for i in range(6)], (.5, bate("agogo"), .4)), .5
def E_gemido(): return molha(inst("violoncelo", [(0, 38, 1.6, 60), (.4, 39, 1.2, 60)], 1.9), "porao", .8), .5
# ---- cada conta tem o seu som, e todos cabem no acorde da hora
def E_conta_mais(): return junta((0, inst("marimba", [(0, 60, .12, 90)], .3), .7), (0, inst("marimba", [(0, 64, .12, 90)], .3), .7), (.09, inst("vibrafone", [(0, 67, .5, 100), (0, 72, .5, 84)], .8), .9)), .5
def E_conta_menos(): return junta((0, inst("pizz", [(0, 72, .1, 104), (.07, 67, .1, 96), (.14, 60, .25, 110)], .5), .9), (.14, papel(.16, 91, 1500, 9000, 18), .35)), .5
def E_conta_vezes(): return junta((0, inst("marimba", [(i * .045, 60 + h, .06, 84 + 4 * i) for i, h in enumerate((0, 7, 0, 7, 12, 7, 12, 19))], .7), .8), (.36, inst("metais", [(0, 60, .16, 90), (0, 67, .16, 90), (0, 72, .16, 90)], .3), .5)), .5
def E_conta_dividir(): return junta((0, inst("pizz", [(0, 60, .2, 118)], .3), .8), (.08, inst("xilofone", [(0, 72, .1, 90), (.11, 67, .1, 84), (.19, 72, .1, 74), (.25, 67, .1, 66), (.3, 72, .1, 56)], .7), .7), (0, bate("aro"), .4)), .5
def E_conta_raiz(): return molha(junta((0, inst("contrabaixo", [(0, 36, .5, 110)], .7), .9), (.16, inst("celesta", [(0, 84, .4, 80)], .7), .5)), "porao", .3), .5
# ---- a vez do inimigo: cada coisa que ele joga é uma nota (jogo/som/golpes_som.gd). Todas gravadas em 60
def E_golpe_corda(): return inst("pizz", [(0, 60, .12, 96)], .25), .5
def E_golpe_madeira(): return inst("marimba", [(0, 60, .1, 104)], .25), .5
def E_golpe_metal(): return junta((0, inst("vibrafone", [(0, 60, .12, 92)], .3)[:int(.4 * SR)], .8), (0, _norm(som.lapis(0, 0)), .12)), .45
def E_golpe_boca(): return junta((0, inst("fagote", [(0, 60, .07, 110)], .12)[:int(.16 * SR)], .8), (0, papel(.06, 92, 700, 5000, 40), .5)), .5
def E_golpe_risca(): t = np.arange(int(.3 * SR)) / SR; return faixa(ruido(.3, 93), 1500, 7500) * (t / .3) ** 1.5 * np.minimum(1, (.3 - t) / .02) + .25 * np.sin(6.2832 * np.cumsum(500 + 900 * t / .3) / SR) * (t / .3) ** 2, .3
def E_golpe_desce(): return junta((0, _norm(_regua_na_mesa()), 1.), (0, bate("bumbo", "o"), .6)), .6
def _regua_na_mesa(): return junta((0, _norm(som.mesa(0, 0)), 1.), (.01, inst("contrabaixo", [(0, 36, .15, 120)], .2), .5))
def E_golpe_onda(): return junta((0, inst("timpano", [(0, 48, .5, 104)], .6), .9), (0, bate("prato", "o")[:int(.7 * SR)] * np.linspace(1, 0, int(.7 * SR)) ** 2, .2)), .5
def E_golpe_quica(): return bate("bloco", "o")[:int(.12 * SR)], .3
def E_desliza(): t = np.arange(int(.75 * SR)) / SR; return faixa(ruido(.75, 94), 2200, 9000) * np.sin(np.pi * t / .75) ** .6 * .6 + .2 * np.sin(6.2832 * np.cumsum(1500 - 700 * t / .75) / SR) * np.sin(np.pi * t / .75) ** 2, .3
def E_pegada(): return molha(inst("assobio", [(0, 72, .11, 84)], .25), "rua", .35), .4 # uma nota do tema da Una para cada pé (cena/pegadas.gd)
def E_elo(): return junta((0, inst("violao", [(0, 60, .5, 96)], .5), .8), (.08, inst("violao", [(0, 67, .6, 100)], .6), .8)), .4
def E_ileso(): return junta((0, bate("bloco", "b"), .6), (.07, bate("bloco", "x"), .7), (.15, inst("assobio", [(0, 76, .07, 90), (.08, 84, .16, 96)], .25), .7)), .42
# ---- os botões de quem foi zerado (nucleo/botoes.gd)
def _botao(h, v=1.): t = np.arange(int(.09 * SR)) / SR; return v * (np.sin(6.2832 * h * t) + .5 * np.sin(6.2832 * h * 2.76 * t)) * np.exp(-62 * t) # um botão batendo no vidro
def _vidro(s, quantos, dura): r = np.random.default_rng(s); return molha(junta(*[(abs(r.normal(0, dura / 3)), _botao(r.uniform(2300, 4300)), r.uniform(.3, 1)) for _ in range(quantos)]), "seca", .3)
def E_vidro1(): return _vidro(1, 5, .10), .3
def E_vidro2(): return _vidro(2, 4, .12), .3
def E_vidro3(): return _vidro(3, 6, .09), .3
def E_vidro_sacode(): return junta(*[(q * .34 + .02 * (q % 2), _vidro(10 + q, 9, .14), .5 + .1 * q) for q in range(6)]), .35
def E_botao_rola():
    partes = [(0, _botao(2100), 1.), (.19, _botao(2150), .7), (.31, _botao(2120), .5)]; a, passo = .4, .15
    while passo > .012: partes.append((a, _botao(1900 + 260 * (len(partes) % 2), .3 + 1.2 * passo), 1.)); a += passo; passo *= .955 # cai deitado cada vez mais depressa
    return junta(*partes), .42
# ---- fecha a cena
def E_vitoria(): return molha(junta((0, inst("metais", [(0, 60, .12), (.14, 60, .12), (.28, 62, .12), (.42, 64, .12), (.56, 67, .26, 104), (.84, 72, 1.2, 116), (.84, 64, 1.2, 96), (.84, 67, 1.2, 96)], 2.2), 1.), (.84, bate("prato"), .45), (0, bate("caixaClara"), .3), (.28, bate("caixaClara", "o"), .3), (.56, bate("caixaClara"), .4), (.84, bate("bumbao"), .9), (.84, inst("sanfona", [(0, 60, 1.1), (0, 64, 1.1), (0, 67, 1.1)], 1.4), .6)), "palco", .25), .75
def E_derrota(): return molha(junta((0, inst("violoncelo", [(0, 48, .5), (.5, 47, .5), (1., 43, 1.6, 74)], 2.8), 1.), (0, inst("piano", [(0, 36, 2.4, 80), (1., 31, 1.8, 74)], 2.8), .9), (1., inst("cordas", [(0, 55, 1.4, 60), (0, 58, 1.4, 60)], 1.8), .5)), "igreja", .35), .65


# ---------- o ar dos lugares ----------
D = 48. # segundos de cada laço
def _laco(x):
    k = int(3 * SR); y = x[:-k].copy(); w = np.linspace(0, 1, k)[:, None]; y[:k] = y[:k] * np.sqrt(w) + x[-k:] * np.sqrt(1 - w); return y
def _campo(lo, hi, s, anda=.08, fundo=.5):
    """ruído que respira devagar: vento, rua, água"""
    n = int((D + 3) * SR); r = np.random.default_rng(s); out = []
    for c in range(2):
        m = np.interp(np.arange(n), np.linspace(0, n, int(D * anda) + 4), r.uniform(fundo, 1, int(D * anda) + 4)); out.append(faixa(r.normal(0, 1, n), lo, hi) * m)
    x = np.stack(out, 1); return x / np.sqrt((x ** 2).mean())
def _solta(coisas, s, quantas, onde="campo", molhado=.6, vol=(.3, 1.)):
    """espalha sons curtos pelo tempo e pelo espaço"""
    n = int((D + 3) * SR); y = np.zeros((n, 2)); r = np.random.default_rng(s)
    for k in range(quantas):
        x = coisas[r.integers(len(coisas))]; a = int((k + r.uniform(.05, .95)) / quantas * (n - len(x) - 1)); p = r.uniform(0, 1.57); g = r.uniform(*vol); y[a:a + len(x), 0] += x * g * np.cos(p); y[a:a + len(x), 1] += x * g * np.sin(p)
    if molhado: ir = sala(onde); y = y + molhado * np.stack([fftconvolve(y[:, c], ir[:, c])[:n] for c in range(2)], 1)
    return y
def _ave(tom, s):
    x = sint.tocar("ms", 0, 123, [(0, "on", tom, 90), (.9 * SR, "off", tom, 0)], int(1.4 * SR)).astype(float).mean(1); return faixa(x, 900, 9000) / (np.abs(x).max() + 1e-9)
def _norm(x): return x / (np.abs(x).max() + 1e-9)
def _gente(s, quantos=70, grave=0):
    """burburinho: as vozes dos números, longe, cada uma na sua altura"""
    r = np.random.default_rng(s); falas = []
    for _ in range(14):
        h = int(r.integers(50, 74)) - grave; falas.append(_norm(inst("clarinete", [(i * r.uniform(.07, .11), h + int(r.integers(-3, 4)), .05, int(r.integers(50, 80))) for i in range(int(r.integers(4, 12)))], 1.2)))
    return _solta(falas, s, quantos, "bar", .9, (.12, .5))
def _gota(h): t = np.arange(int(.18 * SR)) / SR; return np.sin(6.283 * np.cumsum(h * (1 + 1.2 * np.minimum(1, t / .05))) / SR) * np.exp(-34 * t)


def A_vila(): return _campo(200, 1400, 1) * .012 + _solta([_ave(t, 0) for t in (60, 64, 67, 72)], 2, 11, vol=(.03, .1)) + _solta([_norm(bate("bloco", "b")), _norm(bate("mesa")), _norm(_porta())], 3, 7, "rua", .8, (.03, .08)), .06
def A_pomar(): return _campo(300, 3800, 4, .14, .25) * .03 + _solta([_ave(t, 0) for t in (62, 66, 69, 74, 78)], 5, 20, vol=(.03, .13)), .06
def A_estrada(): return _campo(150, 1100, 6, .2, .2) * .04 + _solta([_ave(50, 0), _norm(am("misc_crow", .8))], 7, 4, vol=(.03, .07)) + _campo(4500, 7500, 8, .3, .1) * .008, .06
def A_desparelha(): return _campo(150, 1200, 9) * .014 + _gente(10, 80) * .16 + _solta([_norm(bate("bloco")), _norm(bate("mesa")), _norm(bate("agogo", "o")), _norm(am("perc_till"))], 11, 14, "rua", .8, (.03, .1)), .065
def A_parelha():
    x = _campo(150, 1200, 12) * .012 + _gente(13, 50) * .12 + _solta([_norm(bate("aro")), _norm(inst("sinos", [(0, 74, .8, 60)], 1.))], 14, 10, "rua", .8, (.03, .08)); return (x + x[:, ::-1]) * .7, .06 # tudo o que soa de um lado soa do outro
def A_porao(): return _campo(40, 220, 15, .06, .5) * .05 + _solta([_gota(h) for h in (700, 900, 1150, 1500)], 16, 34, "porao", 1.6, (.05, .3)), .06
def A_torre():
    n = int((D + 3) * SR); y = np.zeros((n, 2)); tq = [_norm(bate("tique")), _norm(bate("aro"))]
    for i in range(int((D + 3) / .5)): x = tq[i % 2]; a = int(i * .5 * SR); x = x[:n - a]; y[a:a + len(x), i % 2] += x * .11; y[a:a + len(x), 1 - i % 2] += x * .05
    ir = sala("porao"); y = y + .5 * np.stack([fftconvolve(y[:, c], ir[:, c])[:n] for c in range(2)], 1); return y + _campo(50, 260, 17) * .03, .06
def A_noite(): return _campo(3800, 5200, 18, .5, .05) * .016 + _campo(120, 600, 19, .1, .3) * .025 + _solta([_norm(am("vinyl_hiss")[:3000] * np.exp(-np.arange(3000) / 500)), _norm(bate("estalo", "g"))], 20, 60, "seca", 0, (.02, .1)), .05
def A_baixa(): return _campo(150, 1200, 21) * .012 + _gente(22, 60, 4) * .15 + _solta([_norm(papel(.5, 80, 1800, 9000, 3)), _norm(bate("pandeiro", "o")), _norm(bate("mesa"))], 23, 16, "rua", .7, (.03, .09)), .06
def A_crivo(): return _campo(80, 500, 24, .07, .4) * .035 + _solta([_norm(inst("sinos", [(0, 50, 1.5, 60)], 1.8)), _norm(_porta(.8)), _norm(bate("claves", "o"))], 25, 8, "igreja", 1.2, (.03, .08)), .05
def A_cassino(): return _gente(26, 120, 2) * .2 + _solta([_norm(E_fichas()[0]), _norm(bate("aro")), _norm(inst("carrilhao", [(0, 84, .1), (.07, 88, .2)], .4))], 27, 26, "bar", .5, (.04, .14)) + _campo(150, 900, 28) * .012, .06
def A_patio(): return _campo(35, 180, 29, .1, .4) * .06 + _solta([_norm(inst("tremulo", [(0, 36, 1.8, 50)], 2.2)), _norm(bate("mesa"))], 30, 7, "igreja", 1.3, (.04, .12)), .05
def A_arquivo(): return _campo(60, 300, 31) * .015 + _solta([_norm(papel(.4, 82 + i, 1200, 8000, 6)) for i in range(4)] + [_norm(bate("lapis"))], 32, 18, "igreja", .6, (.03, .12)), .04
def A_avulsos(): return _campo(50, 260, 33, .1, .4) * .035 + _solta([_gota(800), _norm(bate("mesa")), _norm(inst("vozes", [(0, 60, .5, 44)], .8))], 34, 14, "porao", 1.4, (.03, .12)), .05
def A_palacio(): return _campo(90, 420, 35) * .015 + _solta([_norm(inst("vidro", [(0, h, 1.4, 50)], 1.8)) for h in (72, 76, 79)], 36, 8, "igreja", 1.4, (.03, .08)), .04
def A_motel(): return _campo(100, 200, 37, .02, .9) * .03 + _campo(150, 900, 38, .1, .2) * .012 + _solta([_norm(faixa(E_apito()[0], 300, 900)), _norm(bate("mesa")), _norm(_porta())], 39, 6, "quarto", .8, (.02, .06)), .045
def A_croche(): return _campo(60, 300, 40) * .012 + _solta([_norm(bate("triangulo", "m")), _norm(bate("aro", "g"))], 41, 40, "quarto", .5, (.02, .08)), .035
# ato 4
def A_abaixo(): return _campo(120, 900, 42, .12, .15) * .035 + _solta([_norm(E_gemido()[0]), _norm(inst("vidro", [(0, 83, 1.4, 40)], 1.8)), _norm(E_geloRacha()[0])], 43, 7, "gelo", 1., (.03, .1)), .055
def A_nevasca(): return _campo(250, 1500, 44, .4, .25) * .07 + _campo(1500, 4500, 45, .6, .05) * .03, .035
def A_vermelho(): return _campo(120, 900, 46, .15, .3) * .02 + _gente(47, 70, 6) * .16 + _solta([_norm(E_moeda()[0]), _norm(bate("mesa")), _norm(bate("guizo"))], 48, 14, "rua", .7, (.03, .1)), .06
def A_avesso(): x, v = A_vila(); return filtro(x[::-1], None, 1800), v


def _baque(f, d, k): t = np.arange(int(d * SR)) / SR; return np.sin(2 * np.pi * f * t * (1 + .35 * np.exp(-t * 60))) * np.exp(-t * k)
# o chão: calcanhar e ponta, quatro jeitos de cada para o passo não virar metralhadora
PASSOS = {
    "papel": lambda s, r: junta((0, _baque(95 * r, .09, 48), .5), (.004, papel(.11, s, 1400, 8000, 26), .55), (.055, papel(.07, s + 9, 2000, 9000, 40), .3)),
    "calcada": lambda s, r: junta((0, _baque(150 * r, .06, 75), .5), (0, faixa(ruido(.05, s), 700, 5200) * np.exp(-np.arange(int(.05 * SR)) / SR * 95), .6), (.06, faixa(ruido(.05, s + 5), 1500, 6500) * np.exp(-np.arange(int(.05 * SR)) / SR * 80), .22)),
    "tabua": lambda s, r: junta((0, _baque(112 * r, .16, 26), .8), (0, _baque(287 * r, .1, 42), .4), (.002, faixa(ruido(.04, s), 400, 2600) * np.exp(-np.arange(int(.04 * SR)) / SR * 90), .4)),
    "piso": lambda s, r: junta((0, _baque(180 * r, .07, 60), .55), (0, _baque(420 * r, .05, 85), .25), (.05, faixa(ruido(.03, s), 900, 4000) * np.exp(-np.arange(int(.03 * SR)) / SR * 110), .25)),
    "tapete": lambda s, r: junta((0, _baque(82 * r, .1, 45), .8), (.003, faixa(ruido(.08, s), 150, 900) * np.exp(-np.arange(int(.08 * SR)) / SR * 55), .5)),
    "mato": lambda s, r: junta((0, _baque(80 * r, .07, 60), .3), (0, papel(.17, s, 1800, 10000, 15), .6), (.07, papel(.12, s + 3, 2600, 11000, 22), .45)),
    "gelo": lambda s, r: junta((0, _baque(640 * r, .12, 38), .25), (0, _baque(1530 * r, .1, 55), .16), (0, faixa(ruido(.03, s), 2500, 11000) * np.exp(-np.arange(int(.03 * SR)) / SR * 120), .5)),
    "neve": lambda s, r: junta((0, papel(.2, s, 500, 3800, 9), .7), (.09, papel(.13, s + 7, 900, 5200, 16), .5), (0, _baque(70 * r, .1, 40), .3)),
}
for _m, _f in PASSOS.items():
    for _i in range(4): globals()[f"E_passo_{_m}{_i + 1}"] = lambda f=_f, i=_i: (f(700 + 31 * i, (1., .94, 1.05, .98)[i]), .4)


# o som de cada coisa: laços curtos, em um canal só, que crescem quando você chega perto (jogo/som/fontes.gd)
FD = 11.
def _volta(x): k = int(.6 * SR); n = int(FD * SR); y = x[:n].copy(); w = np.linspace(0, 1, k); y[:k] = y[:k] * np.sqrt(w) + x[n:n + k] * np.sqrt(1 - w); return y
def _chuva(coisas, s, quantas, vol=(.2, 1.)): # espalha no laço, e o que passa do fim volta no começo
    n = int((FD + .6) * SR); y = np.zeros(n); r = np.random.default_rng(s)
    for k in range(quantas): x = coisas[r.integers(len(coisas))][:int(3 * SR)]; a = int(r.uniform(.6, FD - .6) * SR); b = min(n, a + len(x)); y[a:b] += x[:b - a] * r.uniform(*vol) ** 1.6
    return y
def _t(): return np.arange(int((FD + .6) * SR)) / SR
def _oscila(s, passo=.35, fundo=.4): t = _t(); q = int(FD / passo) + 3; return np.interp(t, np.arange(q) * passo, np.random.default_rng(s).uniform(fundo, 1, q))
def _estala(s): t = np.arange(int(.03 * SR)) / SR; return faixa(np.random.default_rng(s).normal(0, 1, len(t)), 900 + 300 * s, 9000) * np.exp(-t * (150 + 25 * s))
def F_fogueira(): n = int((FD + .6) * SR); r = ruido(FD + .7, 61)[:n]; return _norm(faixa(r, 60, 420)) * _oscila(62) * .5 + _norm(faixa(r, 900, 5000)) * _oscila(63, .12, .1) * .1 + _chuva([_norm(_estala(i)) for i in range(6)], 64, 95, (.1, .75)), .5
def F_agua(): n = int((FD + .6) * SR); r = ruido(FD + .7, 65)[:n]; return _norm(faixa(r, 350, 2600)) * _oscila(66, .5, .55) * .5 + _chuva([_norm(_gota(h)) for h in (520, 640, 760, 910, 1080)], 67, 60, (.08, .4)), .4
def F_goteira(): return _chuva([_norm(molha(_gota(h), "porao", .5)) for h in (700, 830, 990)], 68, 9, (.5, 1.)), .5
def F_poco(): n = int((FD + .6) * SR); return _norm(faixa(ruido(FD + .7, 69)[:n], 70, 260)) * _oscila(70, 1.5, .5) * .45 + _chuva([_norm(molha(_gota(h), "igreja", 1.2)) for h in (430, 560)], 71, 5, (.4, .9)), .4
def F_derivada(): # a máquina que mede o quanto você muda: um motor que nunca chega na nota
    t = _t(); k = 1 / FD; f = 46 + 3 * np.sin(2 * np.pi * 2 * k * t); fase = 2 * np.pi * np.cumsum(f) / SR; x = sum(np.sin(h * fase) / h for h in (1, 2, 3, 5, 7)) * (.75 + .25 * np.sin(2 * np.pi * 77 * k * t)); fino = np.sin(2 * np.pi * np.cumsum(880 * 2 ** ((t % 1.1) / 1.1)) / SR) * (t % 1.1) / 1.1 * .1
    return _norm(x) * .7 + fino + _chuva([_norm(som.tique(0, 0))], 72, 40, (.1, .3)), .55
def F_abajur(): t = _t(); return (np.sin(2 * np.pi * 120 * t) + .5 * np.sin(2 * np.pi * 240 * t) + .25 * np.sin(2 * np.pi * 480 * t)) * _oscila(73, .8, .7) + _chuva([_norm(_estala(5))], 74, 6, (.3, .8)), .12
def F_folhas(): n = int((FD + .6) * SR); return faixa(ruido(FD + .7, 75)[:n], 1800, 7500) * _oscila(76, 1.1, .12), .25
def F_fogao(): return faixa(ruido(FD + .7, 77)[:int((FD + .6) * SR)], 120, 700) * _oscila(78, .3, .6) * .3 + _chuva([_norm(_gota(h)) for h in (260, 310, 380, 450)], 79, 130, (.1, .45)), .3
def F_balanco(): return _chuva([_norm(inst("violino", [(0, h, .35, 40)], .5)) for h in (86, 88)], 80, 7, (.25, .5)) + _chuva([_norm(bate("mesa", "o"))], 81, 5, (.1, .3)), .22


def fazer(n):
    if n.startswith("E_"):
        x, pico = globals()[n](); x = acaba(x, pico); som.gravar_wav(SAIDA / f"e_{n[2:]}.wav", x); return f"{n[2:]}: {len(x) / SR:.2f} s"
    import tocar
    if n.startswith("F_"): x, pico = globals()[n](); x = _volta(x); x *= pico / np.abs(x).max(); tocar.gravar(SAIDA / f"f_{n[2:]}.ogg", np.stack([x, x], 1), 1); return f"fonte {n[2:]}: emenda {abs(x[0] - x[-1]):.3f}"
    x, v = globals()[n](); x = _laco(x); x *= min(v / np.sqrt((x ** 2).mean()), .7 / np.abs(x).max()); em = np.abs(x[0] - x[-1]).max(); tocar.gravar(SAIDA / f"a_{n[2:]}.ogg", x, 2); return f"ar de {n[2:]}: {len(x) / SR:.0f} s, {Q.lufs(x):.0f} LUFS, emenda {em:.3f}"


if __name__ == "__main__":
    nomes = [n for n in globals() if n[:2] in ("E_", "A_", "F_")]; q = sys.argv[1:]; nomes = [n for n in nomes if not q or n[2:] in q or "passo" in q and n.startswith("E_passo_")]
    with ProcessPoolExecutor(4) as ex: [print(l, flush=True) for l in ex.map(fazer, nomes)]

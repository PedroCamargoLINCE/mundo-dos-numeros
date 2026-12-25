"""Ato 4: Abaixo de Zero."""
import random
from quadros import *
from pecas import *

def _ceu(p, r, astro=(250, 150)):
    """Céu de breu, o astro que joga sombra e a cinza parada no ar."""
    ceu = mistura(p["tinta"], p["cor3"], 0.22); s = tudo(ceu)
    s += ci(*astro, 150, escuro(ceu, 0.18)) + ci(*astro, 112, escuro(ceu, 0.34)) + ci(*astro, 78, "#05070f") + li(f"M{astro[0] - 82} {astro[1]} a82 82 0 1 0 164 0 a82 82 0 1 0 -164 0", p["chao"], 4)
    for i in range(120):
        x = TELA[0] + r.random() * TELA[2]; y = TELA[1] + r.random() * 420; c = mistura(ceu, p["chao"], 0.6) if i % 3 else "#05070f"
        s += em(x, y, re_(-5, -3, 10, 6, 0, c), r.uniform(0.6, 1.3), r.uniform(0, 180)) if i % 5 == 0 else ci(x, y, r.uniform(1.4, 3.2), c)
    return s, ceu

def _lasca(x, y, h, cor, dentro, k=0, gente=True):
    """Bloco de gelo de longe, com alguém dentro."""
    w = h * 0.36; t = (k % 3 - 1) * w * 0.3
    s = fo(f"M{n(x - w)} {n(y)} L{n(x - w * 1.1 + t * 0.4)} {n(y - h * 0.55)} L{n(x - w * 0.4 + t)} {n(y - h)} L{n(x + w * 0.5 + t)} {n(y - h * 0.94)} L{n(x + w * 1.1 + t * 0.4)} {n(y - h * 0.5)} L{n(x + w)} {n(y)} Z", cor)
    if not gente: return s
    mx = x + t * 0.5; my = y - h * 0.42; c = mistura(cor, dentro, 0.42)
    s += el(mx, my - h * 0.02, h * 0.13, h * 0.15, "none", c, h * 0.075) + li(f"M{n(mx - h * 0.05)} {n(my + h * 0.16)} v{n(h * 0.2)} M{n(mx + h * 0.05)} {n(my + h * 0.16)} v{n(h * 0.2)}", c, h * 0.05)
    s += ci(mx, my - h * 0.2, h * 0.085, claro(cor, 0.35)) + li(f"M{n(mx - h * 0.065)} {n(my - h * 0.2)} h{n(h * 0.04)} M{n(mx + h * 0.025)} {n(my - h * 0.2)} h{n(h * 0.04)}", c, 2.4)
    return s + li(f"M{n(x - w * 0.7)} {n(y - h * 0.2)} L{n(x - w * 0.62 + t * 0.4)} {n(y - h * 0.62)}", claro(cor, 0.3), 4)

def _gelo_chao(p, y0, r, rachas=14):
    """O lago: gelo claro até o horizonte y0, com reflexos em pé e rachaduras."""
    t = p["tinta"]; s = re_(TELA[0], y0, TELA[2], TELA[1] + TELA[3] - y0, 0, p["chao"]) + li(f"M{n(TELA[0])} {n(y0)} H{n(TELA[0] + TELA[2])}", t, 5)
    for i in range(26):
        x = TELA[0] + r.random() * TELA[2]; y = y0 + 10 + r.random() * 380; s += li(f"M{n(x)} {n(y)} v{n(r.uniform(20, 90))}", "#ffffff", r.uniform(5, 12))
    for i in range(9): s += re_(TELA[0], y0 + 14 + (i / 9) ** 1.6 * 420, TELA[2], 3 + i * 0.7, 0, p["grade"])
    for i in range(rachas):
        x = TELA[0] + r.random() * TELA[2]; y = y0 + 30 + r.random() * 360; d = f"M{n(x)} {n(y)}"
        for _ in range(3): d += f" l{n(r.uniform(-50, 50))} {n(r.uniform(6, 26))}"
        s += op(0.55, li(d, p["cor3"], 2.6))
    return s

def _bloco(x, y, w, h, t, semente, frente=True, janela=None):
    """Um bloco de gelo de perto. De trás é uma chapa clara; de frente é um véu, com um buraco limpo no rosto."""
    r = random.Random(semente); a = [(-w * 0.5, 0), (-w * 0.58, -h * 0.5), (-w * 0.3 + r.uniform(-10, 10), -h), (w * 0.26 + r.uniform(-10, 10), -h * 1.04), (w * 0.6, -h * 0.56), (w * 0.52, 0)]
    d = "M" + " L".join(f"{n(x + px)} {n(y + py)}" for px, py in a) + " Z"
    if not frente: return op(0.2, el(x, y + 4, w * 0.7, 16, t)) + fo(d, "#f1fbff")
    s = ""
    if janela: fx, fy, fr = janela; furo = f" M{n(fx - fr)} {n(fy)} a{n(fr)} {n(fr)} 0 1 0 {n(2 * fr)} 0 a{n(fr)} {n(fr)} 0 1 0 {n(-2 * fr)} 0 Z"
    else: furo = ""
    s += f'<path d="{d}{furo}" fill="#cfeaf7" fill-rule="evenodd" opacity="0.6"/>'
    s += recorte(d, op(0.8, li(f"M{n(x - w * 0.36)} {n(y - h * 0.16)} L{n(x - w * 0.3)} {n(y - h * 0.74)} M{n(x + w * 0.34)} {n(y - h * 0.3)} L{n(x + w * 0.4)} {n(y - h * 0.52)}", "#ffffff", 12)) + op(0.5, li(f"M{n(x - w * 0.2)} {n(y - h * 0.1)} L{n(x - w * 0.16)} {n(y - h * 0.4)}", "#ffffff", 6)) + op(0.35, li(f"M{n(x + w * 0.1)} {n(y)} L{n(x + w * 0.3)} {n(y - h * 0.5)} L{n(x + w * 0.2)} {n(y - h)}", t, 2.6)))
    s += li(d, t, 6)
    if janela: s += ci(fx, fy, fr, "none", "#ffffff", 5) + li(f"M{n(fx - fr * 0.9)} {n(fy + fr * 0.6)} q{n(fr * 0.2)} {n(fr * 0.6)} {n(fr * 0.9)} {n(fr * 0.5)}", "#ffffff", 4)
    s += fo(f"M{n(x - w * 0.34)} {n(y - h * 0.97)} Q{n(x - w * 0.1)} {n(y - h * 1.14)} {n(x + w * 0.28)} {n(y - h * 1.02)} L{n(x + w * 0.3)} {n(y - h * 0.94)} Q{n(x)} {n(y - h * 0.9)} {n(x - w * 0.36)} {n(y - h * 0.9)} Z", "#ffffff", t, 5)
    return s + fo(f"M{n(x - w * 0.7)} {n(y + 6)} Q{n(x - w * 0.5)} {n(y - 26)} {n(x - w * 0.2)} {n(y - 14)} Q{n(x)} {n(y - 30)} {n(x + w * 0.24)} {n(y - 14)} Q{n(x + w * 0.52)} {n(y - 26)} {n(x + w * 0.72)} {n(y + 6)} Z", "#ffffff", t, 5)

def _pegadas(pts, t):
    """Pegadas redondas: alguém passa aqui toda noite."""
    return "".join(op(0.5, el(x, y, 13 * e, 6 * e, "none", t, 3.4)) for x, y, e in pts)

LAGO_GENTE = [(372, 474), (646, 462), (926, 478)]     # pés do Sobrante, do Dividido e da Madrinha (os mesmos de arte/quadros.gd)
def lagoZero():
    """O Lago Zero: gelo até onde dá para ver, e gente de pé dentro dele, com a neve tirada do rosto."""
    p = PALETAS["abaixo"]; t = p["tinta"]; r = random.Random(40); H = 318.0
    ceu, c0 = _ceu(p, r)
    a = mistura(c0, p["chao"], 0.3); b = mistura(c0, p["chao"], 0.55)
    longe = re_(TELA[0], H - 26, TELA[2], 60, 0, a)
    for i in range(34): longe += _lasca(TELA[0] + (i + 0.5) * TELA[2] / 34 + r.uniform(-12, 12), H - 20, r.uniform(22, 46), a, c0, i, False)
    for i in range(15): longe += _lasca(TELA[0] + (i + 0.5) * TELA[2] / 15 + r.uniform(-24, 24), H + 6, r.uniform(64, 104), b, c0, i + 1)
    lago = _gelo_chao(p, H, r)
    for i, (x, y, h) in enumerate([(120, 372, 130), (236, 396, 96), (518, 366, 110), (790, 380, 120), (1090, 366, 136), (1230, 404, 100), (-10, 430, 150)]):
        lago += op(0.2, el(x, y + 3, h * 0.36, 8, t)) + _lasca(x, y, h, claro(p["cor3"], 0.62), p["cor3"], i + 2) 
    lago += _pegadas([(250 + i * 58 + (i % 2) * 10, 506 - i * 4 + (i % 2) * 12, 1.25 - i * 0.03) for i in range(15)], p["cor3"])
    for i, (x, y) in enumerate(LAGO_GENTE): lago += _bloco(x, y + 12, 210, 262, t, i, False)
    veu = ""
    for i, (x, y) in enumerate(LAGO_GENTE): veu += _bloco(x, y + 12, 210, 262, t, i, True, (x, y - 160, 40))
    frente = fo(f"M{n(TELA[0])} 800 V560 L-20 520 L40 600 L90 580 L150 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} 800 V540 L1300 500 L1250 590 L1200 570 L1150 800 Z", t)
    frente += op(0.85, fo(f"M{n(TELA[0])} 800 V590 L-10 560 L34 630 L76 612 L120 800 Z", p["cor3"])) 
    return [ceu, longe, lago, veu, frente]

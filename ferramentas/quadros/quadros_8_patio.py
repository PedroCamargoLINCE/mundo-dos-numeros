"""O Pátio, na terceira noite: o chão inteiro caiu, e sobraram vinte e seis casas no escuro."""
import math, random
from quadros import *
from pecas import *

def _casa_chao(x, y, w, cor, t, numero, acesa=False, e=1.0, quebrada=False):
    """Uma casa do chão do Pátio, sozinha no escuro: a tampa, a espessura e o número na frente."""
    h = w * 0.3; a = w * 0.26; inc = w * 0.14
    tampa = f"M{n(-w / 2 + inc)} {n(-h)} H{n(w / 2 - inc)} L{n(w / 2)} 0 H{n(-w / 2)} Z"
    if quebrada: tampa = f"M{n(-w / 2 + inc)} {n(-h)} H{n(w / 2 - inc - w * 0.2)} l{n(w * 0.05)} {n(h * 0.3)} l{n(-w * 0.07)} {n(h * 0.2)} l{n(w * 0.1)} {n(h * 0.24)} l{n(-w * 0.04)} {n(h * 0.26)} H{n(-w / 2)} Z"
    fim = w / 2 if not quebrada else w / 2 - w * 0.3
    frente = f"M{n(-w / 2)} 0 H{n(fim)} V{n(a)} H{n(-w / 2)} Z"
    s = (op(0.24, el(0, -h / 2, w * 0.74, h * 1.2, cor)) + op(0.3, el(0, -h / 2, w * 0.6, h * 0.9, "#ffffff")) if acesa else "")
    s += fo(frente, mistura(cor, t, 0.55), t, 5 / e) + fora(tampa, cor if not acesa else claro(cor, 0.5), t, 5 / e, 3, 3)
    s += recorte(tampa, pontos(retangulo(0, -h, w, h), mistura(cor, t, 0.25), 9, 2.2))
    s += glifo(numero, -w * 0.07 * len(numero) - (w * 0.15 if quebrada else 0), a * 0.14, a * 0.72, claro(cor, 0.5), 3.6 / e)
    return em(x, y, s, e)

def patioCaiu():
    """A casa 91 caiu. O Treze já estava no ar."""
    p = PALETAS["patio"]; t = p["tinta"]; r = random.Random(91)
    breu = mistura(p["parede"], t, 0.72)
    fundo = tudo(breu)
    # lá embaixo: nada, e umas luzes de quem ficou vendo
    for i in range(34):
        x = TELA[0] + r.random() * TELA[2]; y = 420 + r.random() * 380; fundo += op(0.5, ci(x, y, r.choice([1.6, 2.4]), mistura(p["cor3"], breu, 0.5)))
    primos = ["2", "3", "5", "7", "11", "17", "19", "23", "29", "31", "37", "41", "43", "47", "53", "59", "61", "67", "71", "73", "79", "83", "89", "97", "1"]
    longe = ""; k = 0
    for linha, (y, e, passo, x0) in enumerate([(120, 0.42, 150, -30), (190, 0.56, 196, -80), (270, 0.74, 262, -20)]):
        x = x0
        while x < TELA[0] + TELA[2] + 60 and k < len(primos):
            if not (linha == 2 and 380 < x < 980): longe += _casa_chao(x, y, 190, mistura(p["caminho"], breu, 0.5 - linha * 0.14), t, primos[k], False, e); k += 1
            x += passo
    # a casa do treze, quebrada na beirada, e o buraco onde estava a noventa e um
    meio = _casa_chao(520, 330, 380, p["caminho"], t, "13", False, 1.0, True)
    meio += op(0.5, el(900, 372, 150, 26, "#000000")) + li("M760 250 l16 22 l-12 18 l20 20", t, 4)
    for x, y, a in [(820, 380, 20), (870, 440, -30), (930, 400, 60), (790, 470, 10)]: meio += em(x, y, fora("M-14 -8 L10 -12 L16 6 L-8 12 Z", mistura(p["caminho"], breu, 0.2), t, 3.4, 2, 2), 1.0, a)     # os cacos caindo
    meio += _casa_chao(1180, 420, 300, mistura(p["caminho"], breu, 0.15), t, "89", False) + _casa_chao(90, 440, 300, mistura(p["caminho"], breu, 0.15), t, "97", False)
    # o braço e a luva: a única coisa que liga os dois
    luva = li("M642 232 Q720 250 782 322", "#ffffff", 20) + li("M642 232 Q720 250 782 322", t, 13) + li("M642 232 Q720 250 780 320", p["cor1"], 6)
    luva += em(790, 330, fora("M-14 -10 Q-18 6 -6 14 Q8 20 16 8 Q20 -4 10 -12 Z", "#fffdf2", t, 4, 2, 2) + li("M-8 -4 q6 6 14 2", t, 2.6), 1.0, 20)
    frente = fo(f"M{n(TELA[0])} 800 V600 Q0 570 70 660 L110 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} 800 V620 Q1280 590 1240 680 L1220 800 Z", t)
    return [fundo, longe, meio, luva, frente]

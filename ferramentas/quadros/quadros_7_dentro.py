"""Dois quartos: a recepção do Motel Parênteses e o alto da torre da Madrinha."""
import math, random
from quadros import *
from pecas import *

def _novelo(x, y, rr, cor, t, fio=True, semente=0):
    r = random.Random(semente); d = f"M{n(-rr)} 0 a{n(rr)} {n(rr)} 0 1 0 {n(2 * rr)} 0 a{n(rr)} {n(rr)} 0 1 0 {n(-2 * rr)} 0 Z"
    s = op(0.18, el(2, rr, rr * 0.9, rr * 0.2, t)) + ci(0, 0, rr, cor, t, 4.4)
    voltas = "".join(g(f"rotate({n(r.uniform(0, 180))})", el(0, 0, rr * 1.0, rr * r.uniform(0.25, 0.6), "none", mistura(cor, t, 0.4), 2.6)) for _ in range(4))
    s += recorte(d, voltas) + op(0.6, li(f"M{n(-rr * 0.5)} {n(-rr * 0.4)} q{n(rr * 0.2)} {n(-rr * 0.3)} {n(rr * 0.5)} {n(-rr * 0.3)}", "#ffffff", 3))
    if fio: s += li(f"M{n(rr * 0.7)} {n(rr * 0.6)} q{n(rr * 0.8)} {n(rr * 0.6)} {n(rr * 1.6)} {n(rr * 0.3)} t{n(rr * 1.2)} {n(rr * 0.5)}", cor, 3.4)
    return em(x, y, s)

def _renda(x1, x2, y, t, cor="#fffdf2", passo=26.0, alt=22.0):
    """Barra de crochê: arquinhos com furo."""
    s = ""; x = x1
    while x < x2:
        s += fo(f"M{n(x)} {n(y)} q{n(passo / 2)} {n(alt * 1.6)} {n(passo)} 0 Z", cor, t, 3) + ci(x + passo / 2, y + alt * 0.34, 3, t); x += passo
    return s

def quartoMadrinha():
    """Um quarto pequeno e quente. Uma cadeira de balanço, um abajur, uma velhinha."""
    p = PALETAS["croche_dentro"]; t = p["tinta"]; R = 356.0; r = random.Random(97)
    fundo = parede(p["parede"], R, t, 20, 96, escuro(p["parede"], 0.16))
    # o papel de parede de florzinha, e a renda no alto
    for i in range(12):
        for k in range(3): fundo += op(0.4, em(TELA[0] + 50 + i * 120 + (k % 2) * 60, 40 + k * 74, ci(0, 0, 7, claro(p["parede"], 0.45)) + "".join(ci(math.cos(a * math.tau / 5) * 9, math.sin(a * math.tau / 5) * 9, 4.4, claro(p["parede"], 0.45)) for a in range(5))))
    fundo += _renda(TELA[0], TELA[0] + TELA[2], TELA[1] + 2, t, "#fffdf2", 40, 30)
    # a janela: lá fora é noite, e a cortina é de crochê
    fundo += janela(170, 70, 190, 170, p, "#2a2340") + ci(300, 110, 16, "#fff3c4") + "".join(ci(190 + i * 37, 96 + (i * 53 % 90), 2, "#ffffff") for i in range(5))
    fundo += op(0.92, fo("M160 60 h80 q-16 90 6 184 l-30 -10 l-30 12 l-26 -10 Z", "#fffdf2", t, 4)) + op(0.92, fo("M370 60 h-80 q16 90 -6 184 l30 -10 l30 12 l26 -10 Z", "#fffdf2", t, 4))
    for xx in (182, 212, 318, 348): fundo += "".join(ci(xx + (k % 2) * 6, 84 + k * 22, 3.4, t) for k in range(7))
    # os retratos: dezenove anos de um menino de terno branco
    for i, (x, y, w, h) in enumerate([(820, 60, 70, 86), (912, 84, 56, 70), (990, 54, 80, 96), (1092, 90, 60, 74)]):
        fundo += fora(retangulo(x, y, w, h), "#c08a3a", t, 5, 3, 3) + re_(x + 8, y + 8, w - 16, h - 16, 2, "#fffdf2", t, 3) + glifo("91", x + w / 2 - 13 * (h / 86), y + h * 0.3, h * 0.4, t, 4) + li(f"M{n(x + w / 2)} {n(y)} v-10", t, 3)
    fundo += prateleira(470, 150, 250, p, 4) + "".join(_novelo(500 + i * 62, 130, 20, [p["cor1"], "#fffdf2", p["cor3"], p["cor2"]][i], t, False, i) for i in range(4))
    chao = piso(R + 2, p["chao"], p["grade"], 8)
    # o tapete redondo, feito em volta de volta
    chao += el(640, 470, 360, 64, "#fffdf2", t, 6) + "".join(el(640, 470, 360 - i * 56, 64 - i * 10, [p["cor1"], "#fffdf2", p["cor3"], "#fffdf2", p["cor2"]][i % 5], t, 3.4) for i in range(1, 6))
    # a cadeira de balanço
    cad = op(0.2, el(0, 6, 120, 16, t)) + li("M-100 6 Q0 34 100 6", t, 12) + li("M-100 6 Q0 34 100 6", "#c08a3a", 5) + li("M-64 12 V-70 M64 12 V-70", t, 11) + li("M-64 10 V-68 M64 10 V-68", "#c08a3a", 4.4)
    cad += fora("M-76 -260 Q-76 -290 -46 -290 H46 Q76 -290 76 -260 V-70 H-76 Z", "#c08a3a", t, 6, 4, 4) + "".join(li(f"M{x} -270 V-80", t, 4) for x in (-40, 0, 40)) + fora("M-88 -80 H88 V-58 H-88 Z", "#d99a55", t, 6, 3, 3)
    cad += _renda(-70, 70, -290, t, "#fffdf2", 28, 20)
    chao += em(600, 448, cad)
    # o abajur e a mesinha do bolo
    chao += em(380, 452, op(0.2, el(0, 4, 50, 9, t)) + li("M0 0 V-190", t, 9) + li("M0 -2 V-188", "#c08a3a", 3.6) + re_(-26, -6, 52, 10, 4, t) + op(0.22, ci(0, -210, 120, "#fff3c4")) + op(0.3, ci(0, -210, 74, "#fff3c4")) + fora("M-44 -180 L-28 -250 H28 L44 -180 Z", "#ffe58a", t, 5, 3, 3) + _renda(-44, 44, -180, t, "#fffdf2", 22, 14))
    chao += em(900, 456, op(0.2, el(0, 4, 80, 10, t)) + li("M-50 0 V-74 M50 0 V-74", t, 9) + li("M-50 -2 V-72 M50 -2 V-72", "#c08a3a", 3.6) + fora("M-70 -86 H70 V-72 H-70 Z", "#c08a3a", t, 5, 3, 3) + _renda(-70, 70, -72, t, "#fffdf2", 20, 14)
               + fora("M-30 -86 V-112 Q0 -124 30 -112 V-86 Z", "#fff6c8", t, 4.4, 2, 2) + fo("M-30 -112 Q0 -124 30 -112 q-6 12 -14 4 q-8 10 -16 0 q-8 10 -14 -2 q-8 6 -16 -2 Z", p["cor1"], t, 3.4) + el(0, -86, 46, 8, "none", t, 3.4))
    # novelos pelo chão, e o cesto
    for i, (x, y, rr) in enumerate([(170, 470, 26), (230, 496, 18), (1090, 486, 24), (1150, 462, 30), (1010, 500, 16), (760, 498, 20)]):
        chao += _novelo(x, y, rr, [p["cor1"], p["cor3"], "#fffdf2", p["cor2"], p["cor1"], p["cor3"]][i], t, True, i + 5)
    frente = fo(f"M{n(TELA[0])} 800 V590 Q20 560 80 650 L120 800 Z", t) + _novelo(1290, 730, 90, mistura(p["cor1"], t, 0.5), t, False, 3) + _renda(TELA[0], TELA[0] + TELA[2], TELA[1] - 4, t, mistura("#fffdf2", t, 0.2), 70, 50)
    return [fundo, chao, frente]

def reencontro():
    """A recepção do Motel Parênteses. Ela está contando toalhas e não levanta a cabeça."""
    p = PALETAS["motel_dentro"]; t = p["tinta"]; R = 352.0
    fundo = parede(p["parede"], R, t, 16, 110, mistura(p["chao"], p["parede"], 0.3))
    for i in range(10):
        for k in range(2): fundo += op(0.5, glifo("(", TELA[0] + 40 + i * 144 + k * 72, 40 + k * 96, 46, claro(p["parede"], 0.4), 6)) if False else op(0.5, li(f"M{n(TELA[0] + 60 + i * 144 + k * 72)} {40 + k * 96} q-16 22 0 44 M{n(TELA[0] + 84 + i * 144 + k * 72)} {40 + k * 96} q16 22 0 44", claro(p["parede"], 0.45), 6))
    # o quadro de chaves: de duas em duas
    q = fora(retangulo(0, 0, 250, 150), "#c08a3a", t, 6, 4, 4)
    for i in range(4):
        for k in range(2):
            x = 36 + i * 60; y = 34 + k * 60; tem = (i + k) % 3 != 0
            q += ci(x, y, 4, t) + ci(x + 16, y, 4, t)
            if tem: q += "".join(li(f"M{x + j * 16} {y} v20", t, 3.4) + ci(x + j * 16, y + 28, 7, p["cor2"], t, 3) for j in range(2))
    fundo += g("translate(520 60)", q)
    # a porta por onde ele entrou, e o corredor com a plaquinha que balança
    fundo += re_(120, 70, 170, R - 70, 6, t) + re_(132, 82, 146, R - 84, 2, mistura(p["tinta"], p["cor3"], 0.25)) + fora(f"M290 76 L360 100 V{n(R + 16)} L290 {n(R)} Z", "#c08a3a", t, 6, 3, 3) + ci(344, 230, 6, p["cor2"], t, 3)
    fundo += re_(980, 80, 150, R - 80, 6, t) + re_(992, 92, 126, R - 94, 2, mistura(p["tinta"], p["cor1"], 0.25)) + em(1055, 150, li("M0 -30 V0", t, 3) + fora("M-26 0 H26 V30 H-26 Z", "#fffdf2", t, 4, 2, 2) + li("M-14 10 H14 M-14 20 H6", t, 3), 1.0, 9)
    fundo += lustre(640, 70, p, 1.0)
    chao = piso(R + 2, p["chao"], p["grade"], 8)
    chao += fo(f"M150 {n(R + 4)} H280 L420 800 H40 Z", mistura(p["cor1"], p["chao"], 0.4)) + li(f"M150 {n(R + 4)} L40 800 M280 {n(R + 4)} L420 800", p["cor2"], 5)     # a passadeira
    # o balcão, e as quarenta e sete toalhas
    b = op(0.22, el(0, 8, 300, 20, t)) + fora("M-270 0 V-120 H270 V0 Z", "#c08a3a", t, 7, 5, 5) + recorte("M-270 0 V-120 H270 V0 Z", "".join(re_(-250 + i * 104, -104, 88, 88, 4, "none", t, 4) for i in range(5)))
    b += fora("M-290 -120 H290 V-142 H-290 Z", "#d99a55", t, 6, 4, 4)
    for i in range(12): b += fora(f"M{120 - (i % 2) * 6} {-146 - i * 9} h110 v9 h-110 Z", ["#fffdf2", p["cor3"], "#fffdf2", p["cor1"]][i % 4], t, 3, 2, 2)
    b += em(-200, -142, fora("M-16 0 V-10 Q0 -34 16 -10 V0 Z", p["cor2"], t, 4, 2, 2) + ci(0, -30, 5, t))      # a campainha
    b += em(-90, -142, re_(-34, -8, 68, 8, 2, "#fffdf2", t, 3.4) + li("M-24 -4 H20", t, 2.4))
    chao += em(760, 470, b)
    frente = fo(f"M{n(TELA[0] + TELA[2])} 800 V560 L1300 540 L1250 650 L1230 800 Z", t) + fo(f"M{n(TELA[0])} {n(TELA[1])} h50 V800 h-50 Z", t)
    return [fundo, chao, frente]

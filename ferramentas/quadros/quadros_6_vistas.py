"""A primeira vista de cada cidade: Desparelha torta, Parelha em dobro e a Baixa encostada no muro."""
import math, random
from quadros import *
from pecas import *
from quadros_2_desparelha import _varal
from quadros_4_crivo import _muro

H = 352.0

def _torta(corpo, x, y, gira): return g(f"rotate({n(gira)} {n(x)} {n(y)})", corpo)

def _briga(x, y, e, p, valores, r):
    """Uma briga de esquina: a nuvem, e o que sai dela."""
    t = p["tinta"]; s = ""
    for i in range(7): s += ci(math.cos(i * 0.9) * 46 + r.uniform(-6, 6), -30 + math.sin(i * 0.9) * 22, r.uniform(24, 34), "#ffffff", t, 4)
    for i in range(7): s += ci(math.cos(i * 0.9) * 46, -30 + math.sin(i * 0.9) * 22, 22, "#ffffff")
    for i, v in enumerate(valores):
        a = -2.4 + i * 1.5; s += g(f"translate({n(math.cos(a) * 58)} {n(-36 + math.sin(a) * 34)}) rotate({n(r.uniform(-40, 40))})", glifo(v, -14 * len(v), -22, 44, t, 11) + glifo(v, -14 * len(v), -22, 44, [p["cor1"], p["cor2"], p["cor3"]][i % 3], 5))
    for a in (-2.7, -1.6, -0.5): s += li(f"M{n(math.cos(a) * 84)} {n(-30 + math.sin(a) * 60)} L{n(math.cos(a) * 104)} {n(-30 + math.sin(a) * 78)}", t, 5)
    s += em(0, -32, fo("M0 -16 L5 -5 L16 -4 L8 4 L10 16 L0 9 L-10 16 L-8 4 L-16 -4 L-5 -5 Z", "#ffd23f", t, 3))
    return em(x, y, s, e)

def desparelhaVista():
    """Desparelha não tem uma parede reta. E o relógio da torre tem treze horas."""
    p = PALETAS["desparelha"]; t = p["tinta"]; r = random.Random(13)
    c = claro(p["cor3"], 0.62)
    ceu = tudo(c) + sinais_no_ceu("#ffffff", 7) + nuvem(260, 110, 1.4, "#ffffff", claro(p["cor3"], 0.75)) + nuvem(1060, 70, 1.0, "#ffffff", claro(p["cor3"], 0.75)) + nuvem(700, 180, 0.8, claro(c, 0.5))
    b = mistura(c, p["cor3"], 0.35); longe = ""
    x = TELA[0] - 20
    while x < TELA[0] + TELA[2] + 30:
        w = r.uniform(70, 120); h = r.uniform(70, 170)
        longe += em(x, H + 34, fo(f"M0 0 V{n(-h * 0.6)} L{n(w * 0.5)} {n(-h)} L{n(w)} {n(-h * 0.6)} V0 Z", b), 1.0, r.uniform(-7, 7)); x += w * 0.8
    longe += re_(TELA[0], H + 26, TELA[2], 40, 0, b)
    # a torre do relógio de treze horas
    rel = fora("M-56 0 L-46 -300 H46 L56 0 Z", "#ffffff", t, 6, 5, 5) + recorte("M-56 0 L-46 -300 H46 L56 0 Z", pontos(retangulo(0, -300, 60, 300), claro(p["cor1"], 0.4), 9, 2.2))
    rel += fora("M-62 -300 L0 -388 L62 -300 Z", p["cor1"], t, 6, 4, 4) + ci(0, -226, 44, "#fffdf2", t, 6)
    rel += "".join(li(f"M{n(math.sin(i * math.tau / 13) * 33)} {n(-226 - math.cos(i * math.tau / 13) * 33)} L{n(math.sin(i * math.tau / 13) * 39)} {n(-226 - math.cos(i * math.tau / 13) * 39)}", t, 3.4) for i in range(13))
    rel += li("M0 -226 L-12 -250 M0 -226 L22 -216", t, 5) + ci(0, -226, 4, t) + re_(-18, -150, 36, 50, 4, t) + re_(-14, -60, 28, 60, 14, p["cor3"], t, 4)
    longe += em(690, H + 40, rel, 1.0, 5)
    meio = re_(TELA[0], H + 24, TELA[2], TELA[3], 0, p["chao"]) + caderno(H + 24, p["grade"])
    rua = "M-140 452 Q300 430 640 446 T1420 440 V800 H-140 Z"
    meio += fo(rua, p["caminho"], t, 5) + recorte(rua, pontos(retangulo(TELA[0], 600, TELA[2], 220), escuro(p["caminho"], 0.12), 11, 2.4))
    casas = [(-50, 440, 230, 260, "cor1", 0.7, "1", -5), (210, 430, 180, 300, "cor2", 0.3, "3", 6), (430, 436, 200, 230, "cor3", 0.5, "5", -4), (810, 434, 190, 280, "cor1", 0.5, "7", 7), (1030, 440, 220, 240, "cor2", 0.3, "9", -6), (1260, 436, 190, 300, "cor3", 0.6, "11", 4)]
    for x, y, w, h, cor, porta, placa, gira in casas: meio += _torta(casa(x, y, w, h, p[cor], p, porta, placa=placa), x + w / 2, y, gira)
    for x, gira in [(196, -9), (640, 8), (1016, -7)]: meio += _torta(poste(x, 446, 1.3, p), x, 446, gira)
    meio += _varal(120, 214, 520, 250, p, r, 26) + _varal(880, 250, 1300, 220, p, r, 26)
    # três brigas, em três esquinas
    meio += _briga(330, 500, 0.9, p, ["7", "3"], r) + _briga(760, 476, 0.8, p, ["9", "5", "1"], r) + _briga(1150, 506, 0.95, p, ["11", "3"], r)
    frente = arvore(-10, 760, 4.2, p["arvores"][0], t, 1, 7) + arvore(1330, 770, 3.6, p["arvores"][1], t, 3, 7)
    for i in range(14):
        x = TELA[0] + 60 + i * 100 + r.uniform(-24, 24)
        frente += tufo(x, 770 + r.uniform(-8, 6), r.uniform(1.6, 2.4), p["mato"], t) if i % 3 else flor(x, 764, r.uniform(1.5, 2.0), [p["cor1"], p["cor2"]][i % 2], t)
    return [ceu, longe, meio, frente]

def _placa_loja(x, y, t, desenho):
    return em(x, y, li("M0 -40 V-20", t, 4) + fora("M-34 -20 H34 V20 H-34 Z", "#fffdf2", t, 4, 2, 2) + desenho)

def parelhaVista():
    """Parelha tem dois de cada coisa, e um é igual ao outro."""
    p = PALETAS["parelha"]; t = p["tinta"]; E = 640.0
    c = claro(p["cor3"], 0.6)
    ceu = tudo(c) + "".join(nuvem(E + s * d, y, e, "#ffffff", claro(p["cor3"], 0.75)) for s in (-1, 1) for d, y, e in [(330, 110, 1.3), (560, 210, 0.9), (120, 60, 0.8)])
    b = mistura(c, p["arvores"][0], 0.4); longe = ""
    for s in (-1, 1):
        for d, w, h in [(40, 80, 120), (150, 70, 160), (250, 90, 100), (370, 70, 150), (470, 90, 120), (590, 80, 170)]:
            x = E + s * d - (w if s < 0 else 0); longe += fo(f"M{n(x)} {n(H + 34)} V{n(H + 34 - h * 0.62)} L{n(x + w / 2)} {n(H + 34 - h)} L{n(x + w)} {n(H + 34 - h * 0.62)} V{n(H + 34)} Z", b)
        longe += copa(E + s * 320, H + 36, 1.3, mistura(b, p["arvores"][0], 0.4)) + copa(E + s * 650, H + 36, 1.6, mistura(b, p["arvores"][0], 0.4))
    longe += re_(TELA[0], H + 26, TELA[2], 40, 0, b)
    meio = re_(TELA[0], H + 24, TELA[2], TELA[3], 0, p["chao"]) + caderno(H + 24, p["grade"])
    rua = "M-140 440 H1420 V800 H-140 Z"
    meio += fo(rua, p["caminho"], t, 5) + recorte(rua, pontos(retangulo(TELA[0], 600, TELA[2], 220), escuro(p["caminho"], 0.12), 11, 2.4))
    pao = fo("M-20 6 Q-24 -10 0 -10 Q24 -10 20 6 Z", "#e8a85a", t, 3) + li("M-8 -6 v8 M0 -8 v10 M8 -6 v8", t, 2.4)
    tesoura = li("M-14 -10 L14 10 M-14 10 L14 -10", t, 3.4) + ci(-16, -11, 5, "none", t, 3) + ci(-16, 11, 5, "none", t, 3)
    for s in (-1, 1):
        for i, (d, w, h, cor, placa, loja) in enumerate([(150, 200, 270, "cor1", "22", pao), (370, 190, 240, "cor3", "44", tesoura), (580, 210, 290, "cor2", "66", None)]):
            x = E + s * d - (w if s < 0 else 0)
            meio += casa(x, 430, w, h, p[cor], p, 0.5, placa=placa)
            if loja: meio += _placa_loja(x + w / 2 + s * -70, 300, t, loja)
        meio += poste(E + s * 128, 436, 1.3, p) + arvore(E + s * 356, 440, 1.5, p["arvores"][0], t, 2) + cerca(E + s * 470 - 60, E + s * 470 + 60, 446, p, 30, 30)
        # dois cachorros que latem ao mesmo tempo
        cao = fora("M-22 0 V-16 Q-22 -26 -10 -26 H12 L20 -38 L26 -24 Q30 -14 22 -10 H16 V0 H8 V-10 H-12 V0 Z", "#fffdf2", t, 3.4, 2, 2) + ci(18, -24, 2, t) + li("M-22 -20 q-10 -6 -8 -16", t, 3.4) + li("M34 -30 l10 -4 M34 -22 h11 M34 -14 l10 4", t, 2.6)
        meio += g(f"translate({n(E + s * 250)} 500) scale({-s} 1)", cao)
    # a fonte no meio, com dois esguichos
    f = op(0.2, el(0, 8, 150, 20, t)) + fora("M-130 0 Q-130 -30 0 -30 Q130 -30 130 0 Q130 22 0 22 Q-130 22 -130 0 Z", "#c6d2ea", t, 6, 4, 4) + el(0, -6, 108, 16, p["agua"], t, 4)
    f += fora("M-16 -8 V-90 H16 V-8 Z", "#c6d2ea", t, 5, 3, 3) + fora("M-44 -90 H44 L34 -106 H-34 Z", "#c6d2ea", t, 5, 3, 3)
    for s in (-1, 1): f += li(f"M{s * 20} -104 Q{s * 60} -170 {s * 78} -14", "#ffffff", 9) + li(f"M{s * 20} -104 Q{s * 60} -170 {s * 78} -14", claro(p["agua"], 0.3), 4)
    meio += em(E, 478, f, 1.05)
    frente = ""
    for s in (-1, 1): frente += arvore(E + s * 700, 770, 4.0, p["arvores"][1], t, 0, 7) + "".join(flor(E + s * (120 + i * 110), 766, 1.9, [p["cor1"], p["cor2"]][i % 2], t) for i in range(5))
    return [ceu, longe, meio, frente]

def _barraco(x, y, w, h, cor, p, r, lata):
    """Barraco da Baixa: tábua, lata ondulada, e nada no prumo."""
    t = p["tinta"]
    s = op(0.2, el(x + w / 2, y + 4, w * 0.56, 10, t)) + fora(retangulo(x, y - h, w, h), cor, t, 5, 4, 4)
    s += recorte(retangulo(x, y - h, w, h), "".join(li(f"M{n(x + i * 22)} {n(y - h)} V{n(y)}", mistura(cor, t, 0.35), 2.6) for i in range(1, int(w / 22) + 1)))
    s += re_(x + w * 0.56, y - h * 0.62, w * 0.26, h * 0.62, 2, t) + re_(x + w * 0.14, y - h * 0.7, w * 0.26, h * 0.3, 2, "#fffdf2", t, 4) + li(f"M{n(x + w * 0.27)} {n(y - h * 0.7)} v{n(h * 0.3)}", t, 3)
    telha = f"M{n(x - 16)} {n(y - h - 4)} L{n(x + w + 20)} {n(y - h - 26)} v16 L{n(x - 16)} {n(y - h + 14)} Z"
    s += fora(telha, lata, t, 5, 3, 3) + recorte(telha, "".join(li(f"M{n(x - 16 + i * 14)} {n(y - h - 40)} v70", mistura(lata, t, 0.4), 3) for i in range(int(w / 14) + 4)))
    s += em(x + w * 0.3, y - h - 12, re_(-12, -8, 24, 12, 3, mistura(p["parede"], t, 0.3), t, 3.4))      # a pedra que segura a lata
    return s

def _roupa(x, y, i, p, t):
    c = [p["cor1"], "#fffdf2", p["cor3"], p["cor2"], "#fffdf2"][i % 5]
    d = ["M-16 0 H16 L22 12 L14 16 V40 H-14 V16 L-22 12 Z", "M-12 0 H12 V44 H2 V16 H-2 V44 H-12 Z", "M-18 0 H18 V30 H-18 Z"][i % 3]
    return em(x, y, fora(d, c, t, 3.4, 2, 2) + li("M-6 -4 v8 M6 -4 v8", t, 3))

def baixaVista():
    """Um muro que ninguém parou de subir. Encostada nele, uma vila."""
    p = PALETAS["baixa"]; t = p["tinta"]; r = random.Random(73)
    ceu = tudo(claro(p["agua"], 0.55)) + nuvem(300, -6, 1.2, "#ffffff") + nuvem(980, 4, 1.0, "#ffffff")
    pedra = mistura(p["parede"], t, 0.3)
    longe = _muro(p, H + 44, 372, pedra, mistura(pedra, t, 0.55), None, 33)
    # o andaime de quem continua subindo
    longe += em(1090, H + 44, li("M0 0 V-360 M90 0 V-360 M0 -120 H90 M0 -240 H90 M0 -120 L90 -240", t, 8) + li("M0 0 V-360 M90 0 V-360 M0 -120 H90 M0 -240 H90", "#c08a3a", 3.4) + re_(20, -272, 50, 30, 4, mistura(pedra, t, 0.1), t, 3.4))
    meio = re_(TELA[0], H + 24, TELA[2], TELA[3], 0, p["chao"]) + caderno(H + 24, p["grade"])
    rua = "M-140 456 Q400 440 760 452 T1420 446 V800 H-140 Z"
    meio += fo(rua, p["caminho"], t, 5) + recorte(rua, pontos(retangulo(TELA[0], 600, TELA[2], 220), escuro(p["caminho"], 0.12), 11, 2.4))
    for x, w, h, cor, lata, gira in [(-40, 190, 150, "#c08a3a", "#c6d2ea", -3), (180, 150, 120, p["cor3"], "#9fb4c6", 4), (360, 200, 170, "#d99a55", "#c6d2ea", -2), (800, 170, 130, p["cor2"], "#9fb4c6", 3), (1000, 210, 160, "#c08a3a", "#c6d2ea", -4), (1240, 180, 140, p["cor3"], "#9fb4c6", 3)]:
        meio += _torta(_barraco(x, 436, w, h, mistura(cor, p["chao"], 0.2), p, r, lata), x + w / 2, 436, gira)
    # o varal, de um barraco a outro
    meio += li("M560 280 Q680 320 800 300", t, 3.4) + "".join(_roupa(590 + i * 46, 292 + [4, 12, 14, 10, 4][i], i, p, t) for i in range(5))
    meio += li("M150 300 Q170 318 190 306", t, 3.4)
    # a panela no fogo
    meio += em(690, 496, op(0.2, el(0, 4, 60, 10, t)) + li("M-34 0 L-6 -50 M34 0 L6 -50 M0 0 V-50", t, 6) + fora("M-26 -34 Q-28 -8 0 -8 Q28 -8 26 -34 Z", "#5a6a8e", t, 4.4, 2, 2) + el(0, -34, 26, 7, "#3d4a68", t, 3.4)
               + fo("M-10 2 Q-16 -8 -4 -12 Q0 -4 6 -10 Q14 -2 8 4 Z", "#ff8a2a", t, 3) + li("M-6 -52 q-10 -14 0 -26 q10 -12 0 -26 M10 -56 q-8 -12 0 -22", "#ffffff", 5))
    frente = fo(f"M{n(TELA[0])} 800 V600 L10 590 L40 680 L60 800 Z", t)
    for i in range(12):
        x = TELA[0] + 90 + i * 112 + r.uniform(-24, 24); frente += tufo(x, 772 + r.uniform(-8, 6), r.uniform(1.6, 2.4), p["mato"], t)
    return [ceu, longe, meio, frente]

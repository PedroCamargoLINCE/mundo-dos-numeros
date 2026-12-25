"""Ato do Crivo: as agulhas da Madrinha, a fila em que falta um, e a primeira faixa de sol."""
import math, random
from quadros import *
from pecas import *
from quadros_2_desparelha import _carroca, _costas

H = 352.0

def _ceu(p, semente, cor=None):
    c = cor or escuro(p["chao"], 0.35); r = random.Random(semente); s = tudo(c)
    for _ in range(60):
        x = TELA[0] + r.random() * TELA[2]; y = TELA[1] + r.random() * 340
        s += ci(x, y, r.choice([1.6, 2.2, 3.0]), claro(c, r.choice([0.4, 0.6, 0.85])))
    return s

def _muro(p, y, alt, cor, t, brecha=None, semente=4):
    """O muro do Crivo: pedra em cima de pedra, e número riscado em algumas."""
    r = random.Random(semente); s = ""; fi = int(alt / 34)
    for k in range(fi):
        x = TELA[0] - 20 - (k % 2) * 34
        while x < TELA[0] + TELA[2] + 20:
            w = r.uniform(58, 78); yy = y - (k + 1) * 34
            if brecha and brecha[0] - (fi - k) * 16 < x + w / 2 < brecha[1] + (fi - k) * 16 and k >= brecha[2]: x += w; continue
            s += re_(x, yy, w - 3, 31, 4, mistura(cor, t, r.choice([0.0, 0.08, 0.16])), t, 3.4)
            if r.random() < 0.12: s += li(f"M{n(x + 12)} {n(yy + 22)} l{n(w - 26)} -14", mistura(cor, t, 0.5), 3)
            x += w
    return s

def _casa_lote(x, y, w, h, cor, t, numero, acesa=True):
    """Casa de lote: estreita, igual às outras, com o número grande na frente."""
    s = op(0.2, el(x + w / 2, y + 4, w * 0.6, 10, t)) + fora(f"M{n(x)} {n(y)} V{n(y - h * 0.62)} L{n(x + w / 2)} {n(y - h)} L{n(x + w)} {n(y - h * 0.62)} V{n(y)} Z", cor, t, 5, 4, 4)
    s += re_(x + w * 0.36, y - h * 0.3, w * 0.28, h * 0.3, 3, t) + re_(x + w * 0.16, y - h * 0.56, w * 0.22, h * 0.16, 2, "#f4b73f" if acesa else t, t, 3.4)
    s += glifo(numero, x + w * 0.5 - 7 * len(numero), y - h * 0.86, 22, t, 3.6)
    return s

def _torre(x, y, p, e=1.0):
    """A Agulha: a torre da Madrinha, fina, com um fio de lã saindo da janela de cima."""
    t = p["tinta"]; c = p["parede"]
    s = op(0.22, el(0, 6, 120, 18, t)) + fora("M-70 0 L-46 -330 H46 L70 0 Z", c, t, 6, 5, 5) + recorte("M-70 0 L-46 -330 H46 L70 0 Z", pontos(retangulo(6, -340, 80, 340), escuro(c, 0.22), 9, 2.2))
    s += fora("M-58 -330 H58 L46 -356 H-46 Z", escuro(c, 0.2), t, 6, 3, 3) + fo("M-40 -356 L0 -520 L40 -356 Z", p["cor1"], t, 6) + li("M0 -520 V-600", t, 5) + ci(0, -520, 7, "#c6d2ea", t, 3)
    for i, yy in enumerate([-300, -220, -140]): s += fo(f"M-14 {yy} q14 -22 28 0 v34 h-28 Z", p["cor2"] if i == 0 else t, t, 4)
    s += li("M14 -290 Q90 -260 70 -180 T120 -60", "#fffdf2", 3.4)
    s += fo("M-26 0 V-54 Q0 -78 26 -54 V0 Z", t)
    for i in range(5): s += fora(f"M{-40 - i * 10} {-i * -7} h{80 + i * 20} v9 h{-(80 + i * 20)} Z", "#c6d2ea", t, 3.4, 2, 2)      # os degraus
    return em(x, y, s, e)

def _prancha(x1, x2, y, t):
    """A carroceria do caminhão, na frente do cano: é ali que ela senta."""
    s = op(0.25, el((x1 + x2) / 2, 476, (x2 - x1) * 0.56, 18, t))
    for x in (x1 + 80, x2 - 80): s += ci(x, 430, 46, t) + ci(x, 430, 32, "#c6d2ea", t, 5) + ci(x, 430, 10, "#e8213a", t, 4)
    s += fora(retangulo(x1, y, x2 - x1, 50), "#7d89a8", t, 7, 5, 5) + re_(x1, y + 30, x2 - x1, 8, 0, "#e8213a") + "".join(ci(x, y + 14, 4, t) for x in range(int(x1) + 24, int(x2), 60))
    s += li(f"M{n(x2)} {n(y + 26)} h70", t, 12)
    return s

def agulhas():
    """Ela sentou de frente para o cano, como quem senta para uma fotografia."""
    p = PALETAS["crivo_noite"]; t = p["tinta"]
    ceu = _ceu(p, 21) + ci(1090, 96, 40, "#fff3c4") + ci(1106, 88, 34, escuro(p["chao"], 0.35))
    c2 = mistura(escuro(p["chao"], 0.35), t, 0.5)
    longe = _muro(p, H + 40, 150, c2, mistura(c2, t, 0.5), None, 4)
    longe += _torre(250, H + 44, p, 0.78)
    meio = re_(TELA[0], H + 24, TELA[2], TELA[3], 0, p["chao"]) + caderno(H + 24, p["grade"])
    rua = "M-140 440 H1420 V800 H-140 Z"
    meio += fo(rua, p["caminho"], t, 5) + recorte(rua, pontos(retangulo(TELA[0], 600, TELA[2], 220), escuro(p["caminho"], 0.2), 11, 2.4))
    for i, num in enumerate(["71", "73", "79", "83", "89"]): meio += _casa_lote(470 + i * 170, 424, 120, 170, mistura([p["cor3"], p["parede"]][i % 2], p["chao"], 0.3), t, num, i % 2 == 0)
    carro = em(1010, 478, _carroca(p), 0.8) + _prancha(150, 716, 340, t)
    frente = ""
    for x, v, e in [(70, "53", 1.6), (360, "7", 1.5), (860, "83", 1.5), (1180, "19", 1.8)]: frente += _costas(x, 800, e, v, t)
    return [ceu, longe, meio, carro, frente]

def faltaUm():
    """Ombro encostando em ombro. E um lugar vago, no fim da fila."""
    p = PALETAS["crivo_noite"]; t = p["tinta"]
    ceu = _ceu(p, 37) + ci(200, 90, 40, "#fff3c4") + ci(216, 82, 34, escuro(p["chao"], 0.35))
    c2 = mistura(escuro(p["chao"], 0.35), t, 0.45)
    longe = _muro(p, H + 40, 190, c2, mistura(c2, t, 0.5), None, 9)
    # o portão do fundo da rua, que alguém esqueceu destrancado
    longe += fo(f"M1130 {n(H + 40)} V200 Q1130 150 1190 150 Q1250 150 1250 200 V{n(H + 40)} Z", mistura(p["cor2"], c2, 0.5), t, 6) + fora(f"M1250 {n(H + 40)} V206 L1310 190 V{n(H + 52)} Z", "#c08a3a", t, 5, 3, 3) + li(f"M1280 214 V{n(H + 40)}", t, 3.4)
    meio = re_(TELA[0], H + 24, TELA[2], TELA[3], 0, p["chao"]) + caderno(H + 24, p["grade"])
    rua = "M-140 420 H1420 V800 H-140 Z"
    meio += fo(rua, p["caminho"], t, 5) + recorte(rua, pontos(retangulo(TELA[0], 600, TELA[2], 220), escuro(p["caminho"], 0.2), 11, 2.4))
    # o caminhão que não pega
    meio += em(120, 440, _carroca(p), 0.5, 3)
    # o lugar vago: só a luz do poste no chão
    meio += poste(1196, 430, 1.5, p) + op(0.3, el(1128, 470, 70, 20, p["cor2"])) + op(0.4, el(1128, 470, 42, 12, "#fff3c4")) + li("M1100 470 h10 M1146 470 h10", t, 3.4)
    frente = fo(f"M{n(TELA[0])} 800 V610 Q0 580 60 660 L100 800 Z", t)
    return [ceu, longe, meio, frente]

def faixaDeLuz():
    """Seis e dez. Tiraram pedra do muro a madrugada inteira, e o sol entrou na rua pela primeira vez."""
    p = PALETAS["crivo"]; t = p["tinta"]; r = random.Random(61)
    alto = mistura("#ffd9a0", p["cor1"], 0.2)
    ceu = tudo(mistura(p["agua"], "#ffd9a0", 0.55)) + re_(TELA[0], 160, TELA[2], 300, 0, mistura(p["agua"], "#ffd9a0", 0.8)) + re_(TELA[0], 250, TELA[2], 200, 0, alto)
    sol = (760, 300)
    ceu += ci(*sol, 190, claro(alto, 0.25)) + ci(*sol, 130, claro(alto, 0.5)) + ci(*sol, 80, "#fff6c8")
    sombra = mistura(p["parede"], t, 0.35)
    longe = _muro(p, H + 44, 260, sombra, mistura(sombra, t, 0.6), (690, 830, 3), 15)
    # as pedras tiradas, e a escada de quem tirou
    for i in range(13): longe += em(560 + r.uniform(-90, 380), H + 44 - r.uniform(0, 30), re_(-32, -30, 64, 30, 4, mistura(sombra, t, r.choice([0.0, 0.12])), mistura(sombra, t, 0.6), 3.4), 1.0, r.uniform(-24, 24))
    longe += em(930, H + 44, li("M0 0 L40 -240 M50 0 L90 -240", t, 9) + li("M0 0 L40 -240 M50 0 L90 -240", "#c08a3a", 4) + "".join(li(f"M{n(4 + i * 6.6)} {-24 - i * 40} h50", t, 6) for i in range(6)))
    ch = mistura(p["chao"], t, 0.3); gr = mistura(p["grade"], t, 0.3)
    meio = re_(TELA[0], H + 24, TELA[2], TELA[3], 0, ch) + caderno(H + 24, gr)
    # a faixa de luz: entra pela brecha e para no meio dos lotes vazios
    luz = f"M700 {n(H + 24)} H820 L1010 800 H420 Z"
    meio += fo(luz, claro(p["chao"], 0.5)) + recorte(luz, caderno(H + 24, p["grade"])) + li(f"M700 {n(H + 24)} L420 800 M820 {n(H + 24)} L1010 800", "#fff6c8", 5)
    # os lotes: casa nos primos, estaca riscada nos outros
    lotes = [("89", 1), ("90", 0), ("91", 2), ("92", 0), ("93", 0), ("94", 0), ("95", 0), ("96", 0), ("97", 1)]
    for i, (num, tipo) in enumerate(lotes):
        x = -30 + i * 150
        if tipo: meio += _casa_lote(x, 426, 116, 176, "#fffaf0" if tipo == 2 else mistura([p["cor3"], p["cor1"]][i % 2], ch, 0.35), t, num, False)
        else: meio += em(x + 58, 428, li("M0 0 V-58", t, 9) + li("M0 -2 V-56", "#c08a3a", 4) + fora("M-26 -92 H26 V-56 H-26 Z", "#fffdf2", t, 4, 2, 2) + glifo(num, -7 * len(num), -86, 22, t, 3.4) + li("M-22 -60 L22 -88", "#e8213a", 5))
    frente = fo(f"M{n(TELA[0])} 800 V560 L30 540 L70 640 L90 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} 800 V590 Q1280 560 1230 660 L1210 800 Z", t)
    return [ceu, longe, meio, frente]

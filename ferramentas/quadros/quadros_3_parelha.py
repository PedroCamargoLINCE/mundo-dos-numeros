"""Ato 3: Parelha. O quarto atrás do espelho, o meio pão e a cama parada no campo."""
import math, random
from quadros import *
from pecas import *
from quadros_2_desparelha import _carroca, _cadeira

H = 352.0

def _ceu(p, semente, lua=(1010, 120), pares=True):
    """O céu de Parelha: até estrela anda de duas em duas."""
    c = escuro(p["chao"], 0.42); r = random.Random(semente); s = tudo(c)
    for _ in range(46):
        x = TELA[0] + r.random() * TELA[2]; y = TELA[1] + r.random() * 360; rr = r.choice([1.8, 2.4, 3.2]); k = claro(c, r.choice([0.5, 0.7, 0.9]))
        s += ci(x, y, rr, k) + (ci(x + 13, y + r.uniform(-3, 3), rr, k) if pares else "")
    if lua: s += ci(*lua, 96, claro(c, 0.08)) + ci(*lua, 66, claro(c, 0.16)) + ci(*lua, 44, "#fff3c4")
    return s

def _gemeas(p, semente, y=H + 30, acesas=0.5):
    """Casas geminadas ao longe, iguais duas a duas."""
    r = random.Random(semente); c = mistura(escuro(p["chao"], 0.42), p["tinta"], 0.5); s = ""; x = TELA[0] - 20
    while x < TELA[0] + TELA[2] + 40:
        w = r.uniform(54, 80); h = r.uniform(80, 170); lit = r.random() < acesas
        for k in range(2):
            s += em(x + k * w, y, fo(f"M0 0 V{n(-h * 0.62)} L{n(w * 0.5)} {n(-h)} L{n(w)} {n(-h * 0.62)} V0 Z", c) + (re_(w * 0.36, -h * 0.5, 13, 17, 2, p["cor2"]) if lit else ""))
        x += w * 2 + r.uniform(14, 40)
    return s + re_(TELA[0], y - 6, TELA[2], 60, 0, c)

def _chao(p):
    s = re_(TELA[0], H + 24, TELA[2], TELA[3], 0, p["chao"]) + caderno(H + 24, p["grade"])
    praca = "M-40 470 Q640 384 1320 470 L1420 800 H-140 Z"
    return s + fo(praca, p["caminho"], p["tinta"], 5) + recorte(praca, pontos(retangulo(TELA[0], 600, TELA[2], 220), escuro(p["caminho"], 0.16), 11, 2.4))

def _poste_duplo(x, y, e, p):
    return poste(x - 15 * e, y, e, p) + poste(x + 15 * e, y, e, p)

def _banco(x, y, e, p):
    t = p["tinta"]
    s = op(0.2, el(0, 4, 70, 9, t)) + li("M-50 0 V-30 M50 0 V-30", t, 9) + fora("M-62 -34 H62 V-24 H-62 Z", "#c08a3a", t, 4.4, 2, 2) + fora("M-62 -62 H62 V-46 H-62 Z", "#c08a3a", t, 4.4, 2, 2) + li("M-50 -46 V-36 M50 -46 V-36", t, 6) + li("M0 -62 V-24", t, 4)
    return em(x, y, s, e)

def _motel(x, y, p):
    """O Motel Parênteses: a placa é um par de parênteses com nada no meio."""
    t = p["tinta"]; c = mistura(p["cor1"], p["chao"], 0.35)
    s = op(0.22, el(170, 6, 220, 18, t)) + fora("M0 0 V-250 H340 V0 Z", c, t, 6, 5, 5) + recorte("M0 0 V-250 H340 V0 Z", pontos(retangulo(200, -250, 150, 250), escuro(c, 0.2), 9, 2.2))
    s += fora("M-14 -250 H354 L340 -282 H0 Z", escuro(c, 0.2), t, 6, 4, 4)
    for i in range(4):
        for k in range(2):
            lit = (i * 2 + k) % 3 != 1
            s += re_(22 + i * 80, -224 + k * 84, 38, 50, 3, p["cor2"] if lit else t, t, 5) + li(f"M{22 + i * 80} {-192 + k * 84} h38", t, 3.4)
    s += fo("M150 0 V-70 Q150 -92 170 -92 Q190 -92 190 -70 V0 Z", t) + fo("M154 0 V-68 Q154 -86 170 -86 V0 Z", p["cor1"])
    placa = op(0.3, el(170, -340, 120, 60, p["cor1"])) + re_(84, -386, 172, 92, 10, t, t, 6) + li("M132 -366 Q108 -340 132 -314 M208 -366 Q232 -340 208 -314", "#ff9ec0", 12) + li("M132 -366 Q108 -340 132 -314 M208 -366 Q232 -340 208 -314", "#ffffff", 4) + li("M120 -294 V-282 M220 -294 V-282", t, 6)
    return g(f"translate({n(x)} {n(y)})", s + placa)

def _meio_pao(x, y, e, t, vira=1):
    s = fora("M0 -16 Q-40 -22 -46 0 Q-40 16 0 14 Z", "#e8a85a", t, 4, 2, 2) + fo("M0 -16 V14 Q8 0 0 -16 Z", "#fff0cf", t, 3.4) + li("M-30 -8 q4 8 0 14 M-16 -12 q4 10 0 20", t, 2.6)
    return g(f"translate({n(x)} {n(y)}) scale({n(e * vira)} {n(e)})", s)

def meioPao():
    """A praça de Parelha, de noite. Ele mandou ela ver o gás, e ficou com a metade do pão na mão."""
    p = PALETAS["parelha_noite"]; t = p["tinta"]
    ceu = _ceu(p, 12, (720, 104))
    longe = _gemeas(p, 3)
    # a carroça, lá no portão, pequena: o estrago já chegou antes dela
    longe += em(1210, H + 36, _carroca(p), 0.3)
    meio = _chao(p)
    meio += fo("M1420 392 L1420 420 L-140 548 L-140 430 Z", "#fbfaf4") + li("M1420 392 L-140 430 M1420 420 L-140 548", claro(t, 0.5), 3, 'stroke-dasharray="3 12"')
    meio += _motel(-30, 452, p)
    meio += _poste_duplo(420, 430, 1.3, p) + _poste_duplo(1010, 428, 1.3, p)
    for k in range(2): meio += casa(1040 + k * 150, 436, 150, 230, mistura(p["cor3"], p["chao"], 0.3), p, 0.5, placa="88")      # casas geminadas, o mesmo número nas duas
    meio += _banco(860, 440, 1.0, p) + _banco(1130, 510, 1.15, p)
    chao2 = _meio_pao(452, 500, 1.0, t, -1) + ci(430, 506, 2.4, "#e8a85a") + ci(470, 510, 2, "#e8a85a") + ci(488, 502, 2.2, "#e8a85a")     # a outra metade
    # por cima de quem está na cena: o braço estendido e a metade que era para ela
    mao = li("M690 388 L742 380", "#ffffff", 14) + li("M690 388 L742 380", t, 8) + li("M690 388 L740 380", "#c3cbdf", 3.4) + _meio_pao(782, 380, 0.82, t, 1)
    frente = fo(f"M{n(TELA[0])} 800 V600 Q0 570 70 650 L120 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} 800 V580 L1290 566 L1240 660 L1220 800 Z", t)
    return [ceu, longe, meio, chao2, mao, frente]

def irmao():
    """Atrás do espelho do gabinete. Tudo no palácio é em dobro, menos este quarto."""
    p = PALETAS["parelha_dentro"]; t = p["tinta"]; R = 356.0
    par = escuro(p["parede"], 0.12)
    fundo = parede(par, R, t, 18, 90, escuro(par, 0.14))
    # a janela alta, uma só, e a luz que ela põe no chão
    fundo += fora("M560 60 Q560 6 640 6 Q720 6 720 60 V150 H560 Z", "#c8dcff", t, 6, 3, 3) + li("M640 8 V150 M560 84 H720", t, 5)
    # o prego da cartola, o pente na mesinha, o espelho de mão virado para baixo
    fundo += g("translate(905 0)", li(f"M0 {n(R - 2)} V{n(R - 96)} M96 {n(R - 2)} V{n(R - 96)}", t, 9) + fora(f"M-14 {n(R - 110)} H110 V{n(R - 94)} H-14 Z", "#c08a3a", t, 5, 3, 3)
               + re_(4, R - 124, 54, 11, 3, p["cor2"], t, 3.4) + "".join(li(f"M{8 + i * 6} {n(R - 113)} v8", t, 2.4) for i in range(8)) + el(84, R - 115, 16, 6, "#c6d2ea", t, 3.4) + li(f"M66 {n(R - 114)} h-12", t, 5))
    fundo += g("translate(330 170)", ci(0, 0, 5, t) + li("M0 0 v10", t, 3))
    chao = piso(R + 2, p["chao"], p["grade"], 9)
    chao += op(0.5, fo(f"M560 {n(R + 2)} H720 L820 520 H460 Z", "#fff6dc")) + op(0.5, li(f"M640 {n(R + 2)} V520", p["chao"], 8))
    # a cadeira, uma só
    chao += g("translate(640 446)", op(0.2, el(0, 6, 110, 16, t)) + li("M-70 0 V-60 M70 0 V-60", t, 12) + li("M-70 -2 V-58 M70 -2 V-58", "#c08a3a", 5)
              + fora("M-84 -250 Q-84 -280 -54 -280 H54 Q84 -280 84 -250 V-62 H-84 Z", p["cor1"], t, 6, 4, 4) + recorte("M-84 -250 Q-84 -280 -54 -280 H54 Q84 -280 84 -250 V-62 H-84 Z", pontos(retangulo(10, -290, 90, 240), escuro(p["cor1"], 0.2), 9, 2.2))
              + "".join(ci(x, y, 4, t) for x in (-50, 0, 50) for y in (-230, -150)) + fora("M-96 -72 H96 V-50 H-96 Z", "#c08a3a", t, 6, 3, 3))
    # a moldura do espelho por onde se olha, com o que sobrou do vidro
    m = "#d8a53a"; frente = ""
    fx1, fx2, fy = 60.0, 1220.0, -6.0
    moldura = f"M{n(TELA[0] - 4)} {n(TELA[1] - 4)} H{n(TELA[0] + TELA[2] + 4)} V{n(TELA[1] + TELA[3] + 4)} H{n(TELA[0] - 4)} Z M{n(fx1)} {n(fy)} V820 H{n(fx2)} V{n(fy)} Z"
    frente += f'<path d="{moldura}" fill="{t}" fill-rule="evenodd"/>'
    frente += re_(fx1 - 34, fy - 34, fx2 - fx1 + 68, 900, 6, "none", m, 26) + re_(fx1 - 34, fy - 34, fx2 - fx1 + 68, 900, 6, "none", t, 5) + re_(fx1 - 8, fy - 8, fx2 - fx1 + 16, 860, 2, "none", t, 5)
    for i in range(9): frente += ci(fx1 - 21, 40 + i * 84, 5, t) + ci(fx2 + 21, 40 + i * 84, 5, t)
    vidro = "#cfe6ff"
    for d in [f"M{n(fx1)} {n(fy)} H330 L250 70 L170 50 L140 190 L{n(fx1)} 250 Z", f"M{n(fx2)} {n(fy)} H1010 L1050 96 L1130 80 L1150 210 L{n(fx2)} 290 Z",
              f"M{n(fx1)} 560 L150 470 L210 600 L330 640 L360 820 H{n(fx1)} Z", f"M{n(fx2)} 600 L1120 520 L1080 640 L960 700 L940 820 H{n(fx2)} Z"]:
        frente += op(0.86, fo(d, vidro, t, 5)) + recorte(d, op(0.7, li("M-100 300 L500 -300 M-40 380 L560 -220 M800 760 L1400 160 M860 840 L1460 240 M-200 900 L400 300", "#ffffff", 16)))
    frente += li("M250 70 L300 150 M140 190 L210 230 M1050 96 L1000 170 M1150 210 L1090 240", t, 3.4)
    return [fundo, chao, frente]

def _cama(x, y, p, e=1.0):
    """A cama do motel, que desceu a ladeira com todo mundo em cima."""
    t = p["tinta"]
    s = op(0.25, el(0, 10, 250, 24, t))
    for xx in (-190, 190): s += ci(xx, -6, 20, t) + ci(xx, -6, 9, "#c6d2ea")
    s += fo("M-230 -30 V-212 Q-230 -246 -190 -236 Q-150 -268 -110 -236 Q-70 -248 -70 -212 V-30 Z", "#c08a3a", t, 7) + li("M-190 -200 V-60 M-150 -220 V-60 M-110 -200 V-60", t, 5)
    s += fora("M-236 -24 H236 V-76 Q236 -96 216 -96 H-236 Z", "#fffdf2", t, 7, 4, 4)
    s += fora("M-70 -96 H236 V-40 Q150 -20 60 -44 Q-10 -62 -70 -40 Z", p["cor1"], t, 6, 4, 4) + recorte("M-70 -96 H236 V-40 Q150 -20 60 -44 Q-10 -62 -70 -40 Z", pontos(retangulo(80, -100, 170, 80), escuro(p["cor1"], 0.2), 9, 2.2))
    s += fora("M-214 -98 Q-214 -128 -180 -124 Q-150 -128 -150 -98 Z", "#ffffff", t, 5, 3, 3) + fora("M-144 -98 Q-144 -128 -110 -124 Q-80 -128 -80 -98 Z", "#ffffff", t, 5, 3, 3)
    s += fora("M236 -30 V-130 Q236 -146 222 -146 V-30 Z", "#c08a3a", t, 6, 3, 3)
    s += fo("M150 -40 Q170 0 150 34 Q190 30 214 -30 Z", "#fffdf2", t, 5)       # o lençol arrastando
    return em(x, y, s, e, -4)

def _fogo(x, y, e, p):
    t = p["tinta"]
    s = op(0.16, el(0, 4, 330, 74, "#ffc64a")) + op(0.2, el(0, 4, 210, 46, "#ffc64a")) + op(0.3, el(0, 4, 110, 24, "#ffe58a"))
    s += li("M-46 4 L40 -14 M46 4 L-40 -14", t, 20) + li("M-44 4 L38 -14 M44 4 L-38 -14", "#b5713a", 10)
    s += fora("M0 -8 Q-52 -30 -26 -78 Q-22 -52 -8 -58 Q-18 -104 14 -134 Q10 -98 34 -80 Q56 -54 30 -22 Q20 -8 0 -8 Z", "#ff8a2a", t, 5, 3, 3)
    s += fo("M2 -14 Q-26 -30 -10 -58 Q-4 -44 4 -50 Q0 -78 16 -94 Q16 -70 28 -56 Q38 -36 20 -20 Q12 -14 2 -14 Z", "#ffd23f") + fo("M6 -18 Q-6 -28 4 -44 Q14 -32 12 -22 Z", "#fffdf2")
    for i in range(7): s += ci(math.cos(i * 0.9) * 64, 10 + math.sin(i * 0.9) * 12, 9, "#8a8fb0", t, 3.4)
    return em(x, y, s, e)

def fogueiraCama():
    """A cama parou num campo, bem longe. Depois alguém fez uma fogueira."""
    p = PALETAS["parelha_noite"]; t = p["tinta"]; r = random.Random(48)
    ceu = _ceu(p, 31, (1040, 108), False)
    c1 = mistura(escuro(p["chao"], 0.42), t, 0.35); c2 = mistura(escuro(p["chao"], 0.42), t, 0.6)
    longe = morro(240, H + 40, 520, 210, c1) + morro(980, H + 40, 600, 150, c1)
    # Parelha lá em cima, pequena, e a ladeira por onde a cama veio
    longe += "".join(em(150 + i * 26, H - 150 - abs(3 - i) * -4, fo("M0 0 V-22 L10 -36 L20 -22 V0 Z", c2) + re_(6, -18, 6, 8, 1, p["cor2"])) for i in range(8))
    longe += li(f"M250 {n(H - 150)} Q420 {n(H - 90)} 520 {n(H - 10)} T700 {n(H + 36)}", claro(c1, 0.16), 7, 'stroke-dasharray="20 14"')
    longe += morro(640, H + 44, 900, 60, c2)
    campo = mistura(p["mato"], t, 0.35)
    meio = re_(TELA[0], H + 24, TELA[2], TELA[3], 0, campo) + caderno(H + 24, mistura(campo, t, 0.2))
    for _ in range(60):
        x = TELA[0] + r.random() * TELA[2]; y = H + 40 + r.random() * 380
        meio += tufo(x, y, 0.8 + (y - H) / 260, mistura(p["mato"], t, r.choice([0.1, 0.5])))
    meio += li("M700 392 Q900 420 1010 452 M720 380 Q930 404 1100 440", mistura(campo, t, 0.35), 8, 'stroke-dasharray="30 18"')      # o rastro das rodinhas
    meio += _cama(1150, 446, p, 0.9)
    meio += em(96, 440, li("M0 0 V-150 M0 -90 L-50 -150 M0 -110 L46 -170", t, 16)) + copa(60, 300, 3.0, mistura(p["arvores"][0], t, 0.45)) + copa(130, 270, 2.4, mistura(p["arvores"][0], t, 0.3))
    fogo = _fogo(640, 478, 1.1, p)
    frente = "".join(tufo(TELA[0] + 30 + i * 74 + r.uniform(-20, 20), 800 + r.uniform(-8, 8), r.uniform(3.4, 5.2), t) for i in range(20))
    return [ceu, longe, meio, fogo, frente]

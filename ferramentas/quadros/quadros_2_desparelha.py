"""Ato 2: Desparelha. A noite da valsa, a carroça sem cavalo e o que ficou de pé na praça."""
import math, random
from quadros import *
from pecas import *

H = 352.0     # onde o chão encontra as casas

def _noite(p, k=0.62): return mistura(p["cor3"], p["tinta"], k)

def _ceu(p, semente, lua=(1010, 120)):
    c = _noite(p); r = random.Random(semente)
    s = tudo(c) + sinais_no_ceu(claro(c, 0.5), semente, 22, 320)
    for _ in range(70):
        x = TELA[0] + r.random() * TELA[2]; y = TELA[1] + r.random() * 360
        s += ci(x, y, r.choice([1.6, 2.2, 3.0]), claro(c, r.choice([0.5, 0.7, 0.9])))
    if lua:
        s += ci(*lua, 96, claro(c, 0.1)) + ci(*lua, 66, claro(c, 0.2)) + ci(*lua, 44, "#fff3c4") + ci(lua[0] + 16, lua[1] - 10, 38, c) + ci(lua[0] + 16, lua[1] - 10, 38, claro(c, 0.2))
    return s

def _telhados(p, semente, acesas=0.7, y=H + 30):
    """A cidade ímpar ao fundo: nenhuma casa da mesma altura, nenhuma janela no prumo."""
    r = random.Random(semente); c = mistura(_noite(p), p["tinta"], 0.45); s = ""; x = TELA[0] - 30
    while x < TELA[0] + TELA[2] + 40:
        w = r.uniform(70, 130); h = r.uniform(70, 190); tor = r.uniform(-5, 5)
        corpo = fo(f"M0 0 V{n(-h * 0.6)} L{n(w * 0.5)} {n(-h)} L{n(w)} {n(-h * 0.6)} V0 Z", c)
        for k in range(r.choice([1, 1, 3])):
            if r.random() < acesas: corpo += re_(w * 0.2 + k * w * 0.22, -h * 0.5 + (k % 2) * 16, 13, 17, 2, r.choice(["#ffe58a", "#ffcf57", p["cor2"]]))
        s += em(x, y, corpo, 1.0, tor); x += w * 0.82
    return s + re_(TELA[0], y - 6, TELA[2], 60, 0, c)

def _chao(p, k=0.34):
    c = mistura(p["chao"], _noite(p), k); gr = mistura(p["grade"], _noite(p), k + 0.1); cam = mistura(p["caminho"], _noite(p), k - 0.08)
    s = re_(TELA[0], H + 24, TELA[2], TELA[3], 0, c) + caderno(H + 24, gr)
    praca = "M-40 470 Q640 380 1320 470 L1420 800 H-140 Z"
    s += fo(praca, cam, p["tinta"], 5) + recorte(praca, pontos(retangulo(TELA[0], 600, TELA[2], 220), escuro(cam, 0.14), 11, 2.4))
    return s

def _casa_noite(x, y, w, h, cor, p, porta, placa):
    return casa(x, y, w, h, mistura(cor, _noite(p), 0.25), p, porta, placa=placa)

def _varal(x1, y1, x2, y2, p, r, barriga=46.0, cores=None, passo=44.0):
    """Um fio de bandeirinhas de papel. Número ímpar, que é para sobrar uma."""
    t = p["tinta"]; cores = cores or [p["cor1"], p["cor2"], "#fffdf2", p["cor3"], "#ffd23f"]
    mx, my = (x1 + x2) / 2, (y1 + y2) / 2 + barriga
    s = li(f"M{n(x1)} {n(y1)} Q{n(mx)} {n(my + barriga)} {n(x2)} {n(y2)}", t, 3.4)
    q = max(3, int(abs(x2 - x1) / passo)) | 1
    for i in range(1, q + 1):
        k = i / (q + 1); x = (1 - k) ** 2 * x1 + 2 * k * (1 - k) * mx + k * k * x2; y = (1 - k) ** 2 * y1 + 2 * k * (1 - k) * (my + barriga) + k * k * y2
        s += em(x, y + 2, fora("M-13 0 H13 L0 30 Z", cores[i % len(cores)], t, 3.4, 2, 2), 1.0, r.uniform(-10, 10))
    return s

def _lampiao(x, y, e, p, aceso=True):
    t = p["tinta"]
    s = (op(0.22, ci(0, 22, 74, "#ffcf57")) + op(0.3, ci(0, 22, 46, "#ffe58a")) if aceso else "")
    s += li("M0 -14 V4", t, 3.4) + fora("M-18 6 Q0 -4 18 6 L14 40 Q0 48 -14 40 Z", "#ffe58a" if aceso else "#8a8fb0", t, 4.4, 2, 2) + li("M-16 16 Q0 22 16 16 M-15 30 Q0 36 15 30", t, 2.6) + li("M-5 46 v12 M5 46 v9", t, 3)
    return em(x, y, s, e)

def _monumento(x, y, p, e=1.0):
    """Ao Resto Desconhecido: um pedestal grande demais para o que sobrou em cima."""
    t = p["tinta"]; c = "#c6d2ea"
    s = op(0.18, el(0, 4, 104, 16, t)) + fora("M-86 0 H86 L76 -22 H-76 Z", c, t, 6, 4, 4) + fora("M-62 -22 H62 V-128 H-62 Z", claro(c, 0.3), t, 6, 4, 4) + fora("M-74 -128 H74 L66 -146 H-66 Z", c, t, 6, 4, 4)
    s += re_(-40, -106, 80, 50, 3, "#fffdf2", t, 4) + li("M-28 -92 H28 M-28 -80 H28 M-28 -68 H6", t, 3)
    s += glifo("1", -14, -214, 64, t, 13) + glifo("1", -14, -214, 64, c, 6)     # o resto: um, pequeno, de pedra
    s += em(54, 0, li("M0 0 q4 -16 -2 -30", "#3f9d6b", 3.4) + ci(-2, -34, 8, p["cor1"], t, 3) + ci(-2, -34, 3, "#ffd23f"))     # a flor, uma só
    s += em(-58, 0, fora("M-7 0 V-22 q0 -6 4 -8 v-10 h6 v10 q4 2 4 8 V0 Z", "#9be3c4", t, 3.4, 2, 2))     # a garrafa, também só uma
    return em(x, y, s, e)

def _mesa(x, y, w, p, toalha, t):
    s = op(0.18, el(w / 2, 6, w * 0.56, 12, t)) + li(f"M12 0 V-58 M{n(w - 12)} 0 V-58", t, 11) + li(f"M12 -2 V-56 M{n(w - 12)} -2 V-56", "#c08a3a", 4.6)
    s += fora(f"M-8 -58 H{n(w + 8)} L{n(w + 2)} -28 Q{n(w / 2)} -18 -2 -28 Z", toalha, t, 5, 3, 3)
    return g(f"translate({n(x)} {n(y)})", s)

def _bolo(x, y, e, cor, t, velas=3):
    s = fora("M-34 0 V-26 Q0 -38 34 -26 V0 Q0 10 -34 0 Z", "#fff6c8", t, 4.4, 2, 2) + fo("M-34 -26 Q0 -38 34 -26 q-6 14 -14 6 q-8 12 -18 2 q-10 12 -18 0 q-10 8 -18 -8 Z", cor, t, 3.4)
    for i in range(velas):
        xx = -16 + i * (32 / max(1, velas - 1)) if velas > 1 else 0
        s += li(f"M{n(xx)} -34 v-14", t, 5) + li(f"M{n(xx)} -35 v-12", "#ffffff", 2.2) + fo(f"M{n(xx)} -62 q6 8 0 12 q-6 -4 0 -12 Z", "#ffcf57", t, 2.2)
    return em(x, y, s, e)

def _garrafas(x, y, q, r, t):
    s = ""
    for i in range(q):
        c = r.choice(["#9be3c4", "#12a5a0", "#ffb0cc", "#ffcf57"])
        s += em(x + i * 17 + r.uniform(-2, 2), y, fora("M-6 0 V-24 q0 -6 3.5 -8 v-12 h5 v12 q3.5 2 3.5 8 V0 Z", c, t, 3, 1.5, 1.5), r.uniform(0.9, 1.15), r.uniform(-4, 4))
    return s

def _cadeira(x, y, e, t, gira=0.0, vira=1):
    s = li("M-18 0 V-34 M18 0 V-34 M-18 -34 V-78", t, 9) + li("M-18 -2 V-76 M18 -2 V-34", "#c08a3a", 3.8) + fora("M-24 -40 H24 V-30 H-24 Z", "#d99a55", t, 4.4, 2, 2) + fora("M-24 -84 H-10 V-52 H-24 Z", "#d99a55", t, 4.4, 2, 2)
    return g(f"translate({n(x)} {n(y)}) rotate({n(gira)}) scale({n(e * vira)} {n(e)})", s)

def _costas(x, y, e, valor, t, chapeu=False):
    """Alguém da praça visto de trás, só o recorte."""
    s = glifo(valor, -30 * len(valor), -150, 150, t, 30)
    if chapeu: s += fo(f"M-44 -150 H44 L30 -160 Q24 -196 0 -196 Q-24 -196 -30 -160 Z", t)
    return em(x, y, s, e)

def valsa():
    """A praça de Desparelha na noite do oito a sete. A cidade que nunca acertou um passo, acertando."""
    p = PALETAS["desparelha"]; t = p["tinta"]; r = random.Random(25)
    ceu = _ceu(p, 5)
    longe = _telhados(p, 8)
    for i in range(4): longe += _varal(-80 + i * 380, 150 + (i % 2) * 30, 320 + i * 380, 170 - (i % 2) * 24, p, r, 30, None, 52)
    meio = _chao(p)
    meio += _casa_noite(-40, 452, 250, 290, p["cor1"], p, 0.7, "15") + _casa_noite(1070, 448, 260, 320, p["cor3"], p, 0.3, "7")
    meio += _casa_noite(236, 404, 190, 230, p["cor2"], p, 0.5, "3") + _casa_noite(860, 402, 196, 250, p["cor1"], p, 0.5, "9")
    meio += _monumento(640, 412, p, 0.92)
    meio += _varal(120, 196, 640, 150, p, r, 34) + _varal(640, 150, 1180, 190, p, r, 34)
    for x, y in [(250, 262), (470, 236), (820, 232), (1040, 258)]: meio += _lampiao(x, y, 0.95, p)
    # a mesa dos bolos: três bolos, garrafa que não acaba
    meio += _mesa(96, 520, 250, p, "#fffdf2", t) + _bolo(150, 462, 1.0, p["cor1"], t) + _bolo(226, 458, 1.15, p["cor2"], t, 5) + _bolo(300, 462, 0.9, p["cor3"], t, 1)
    meio += _garrafas(104, 520, 11, r, t)
    # a mesa de três, com a quarta cadeira
    meio += _mesa(1010, 524, 170, p, p["cor2"], t) + _cadeira(990, 528, 1.0, t, 0, 1) + _cadeira(1094, 500, 0.9, t) + _cadeira(1200, 528, 1.0, t, 0, -1) + _cadeira(1262, 540, 1.05, t, 8, -1)
    meio += _garrafas(1040, 466, 3, r, t)
    frente = ""
    for x, v, ch, e in [(60, "7", False, 1.5), (250, "13", True, 1.7), (1040, "9", False, 1.6), (1230, "21", True, 1.8), (-30, "3", True, 1.9)]:
        frente += _costas(x, 800, e, v, t, ch)
    frente += _varal(-90, -30, 500, -20, p, r, 60, None, 60) + _varal(760, -24, 1380, -30, p, r, 60, None, 60)
    return [ceu, longe, meio, frente]

def _carroca(p):
    """A Derivada: carroça sem cavalo, cano comprido, e duas letras que não dizem nada a ninguém."""
    t = "#2a2f45"; aco = "#7d89a8"; s = ""
    s += op(0.25, el(60, 8, 380, 26, t))
    # os varais, sem cavalo nenhum
    s += li("M-250 -70 L-470 -8 M-250 -40 L-440 4", t, 12) + li("M-250 -70 L-466 -9 M-250 -40 L-436 3", "#c08a3a", 5)
    # o corpo
    corpo = "M-260 -40 V-210 Q-260 -236 -234 -236 H300 Q326 -236 326 -210 V-40 Z"
    s += fora(corpo, aco, t, 8, 6, 6) + recorte(corpo, pontos(retangulo(40, -240, 300, 210), escuro(aco, 0.22), 10, 2.6) + re_(-262, -92, 590, 16, 0, "#e8213a") + re_(-262, -70, 590, 5, 0, t))
    for x in range(-232, 310, 54): s += ci(x, -222, 4.6, t) + ci(x, -54, 4.6, t)
    # a placa: d/dx
    s += g("translate(-196 -200)", re_(0, 0, 250, 96, 6, "#fffdf2", t, 6) + li("M52 22 V72 M52 72 Q22 76 22 56 Q22 36 52 42 M112 16 L80 80 M166 22 V72 M166 72 Q136 76 136 56 Q136 36 166 42 M186 42 L224 72 M224 42 L186 72", t, 9))
    # a chaminé de régua e o alto-falante
    s += fora("M214 -236 V-312 H262 V-236 Z", escuro(aco, 0.15), t, 7, 4, 4) + "".join(li(f"M214 {-250 - i * 12} h{16 if i % 5 == 0 else 9}", t, 3) for i in range(5))
    s += g("translate(70 -352) rotate(-8) scale(0.8)", fora("M0 0 L-18 -30 L-110 -76 V26 L-18 -4 Z", "#fffdf2", t, 6, 4, 4) + re_(-2, -22, 30, 26, 4, t) + li("M-128 -40 q-16 16 0 34 M-150 -54 q-28 30 0 62", t, 5))
    # o cano
    cano = "M-180 -262 L-700 -316 V-372 L-180 -326 Z"
    s += fora(cano, escuro(aco, 0.1), t, 8, 5, 5) + recorte(cano, riscos(retangulo(-720, -350, 560, 60), escuro(aco, 0.3), 12, 3))
    for x, w in [(-300, 16), (-460, 14), (-600, 12)]:
        y1 = -262 - (-180 - x) * (54 / 520); y2 = -326 - (-180 - x) * (46 / 520)
        s += li(f"M{x} {n(y1 + 6)} V{n(y2 - 6)}", t, w + 6) + li(f"M{x} {n(y1 + 4)} V{n(y2 - 4)}", "#e8213a", w - 4)
    s += g("translate(-700 -344)", el(0, 0, 16, 36, t) + el(-3, 0, 9, 26, "#0c0e18") + el(-22, 0, 20, 44, "none", t, 8))
    s += fora("M-190 -236 Q-190 -350 -90 -350 H40 Q90 -350 90 -300 V-236 Z", aco, t, 8, 5, 5) + ci(-60, -292, 26, "#0c0e18", t, 6) + ci(-60, -292, 12, "#e8213a") + li("M20 -330 V-250", t, 5)
    # as rodas
    for x, rr in [(-150, 74), (210, 74)]:
        s += ci(x, -30, rr, t) + ci(x, -30, rr - 14, "#c6d2ea", t, 5) + "".join(li(f"M{x} -30 L{n(x + math.cos(i * math.tau / 7) * (rr - 16))} {n(-30 + math.sin(i * math.tau / 7) * (rr - 16))}", t, 6) for i in range(7)) + ci(x, -30, 15, "#e8213a", t, 5)
    return s

def derivada():
    """Pelo portão do sul entra a carroça. Ninguém ainda sabe o que ela faz."""
    p = PALETAS["desparelha"]; t = p["tinta"]; r = random.Random(52)
    ceu = _ceu(p, 9, (240, 110))
    longe = _telhados(p, 14, 0.35)
    # o portão do sul, de onde ela veio
    P = mistura(_noite(p), t, 0.3)
    longe += fo("M860 400 V150 Q860 110 900 110 H1200 Q1240 110 1240 150 V400 H1170 V230 Q1170 176 1050 176 Q930 176 930 230 V400 Z", P, t, 6)
    longe += re_(1010, 128, 80, 34, 4, "#fffdf2", t, 4) + li("M1024 145 h52", t, 4)
    meio = _chao(p, 0.42)
    # o farol alcança a mesa dos bolos antes do cano
    meio += op(0.3, fo("M845 217 L-200 300 V640 Z", "#fff3c4")) + op(0.22, fo("M845 217 L-200 380 V560 Z", "#ffffff"))
    meio += _varal(-80, 170, 420, 214, p, r, 30) + _lampiao(60, 250, 0.9, p, False) + _lampiao(250, 262, 0.9, p)
    meio += _mesa(40, 500, 190, p, "#fffdf2", t) + _bolo(100, 442, 1.0, p["cor1"], t) + _bolo(176, 440, 0.95, p["cor2"], t, 1)
    meio += _cadeira(300, 512, 1.0, t, 84)
    carro = em(900, 486, _carroca(p), 0.92, -2)
    # rastro das rodas no chão do caderno
    meio += li("M760 490 Q1000 470 1420 520 M1090 494 Q1240 486 1420 500", escuro(mistura(p["caminho"], _noite(p), 0.4), 0.3), 9, 'stroke-dasharray="26 16"')
    frente = ""
    for x, v, ch, e in [(120, "5", True, 1.7), (420, "11", False, 1.5), (-20, "9", False, 1.9)]: frente += _costas(x, 800, e, v, t, ch)
    frente += fo(f"M{n(TELA[0] + TELA[2])} 800 V520 L1260 560 L1200 800 Z", t)
    return [ceu, longe, meio, carro, frente]

def sobranteZerado():
    """Depois. A festa ainda está montada, e no caminho do cano o papel ficou em branco."""
    p = PALETAS["desparelha"]; t = p["tinta"]; r = random.Random(77)
    ceu = _ceu(p, 5)
    longe = _telhados(p, 8, 0.15)
    meio = _chao(p, 0.46)
    # por onde a Derivada passou: uma faixa de chão sem cor, sem grade, sem nada escrito
    meio += fo("M1420 404 L1420 436 L-140 566 L-140 432 Z", "#fbfaf4") + li("M1420 404 L-140 432 M1420 436 L-140 566", claro(t, 0.55), 3, 'stroke-dasharray="3 12"')
    meio += _casa_noite(-40, 452, 250, 290, p["cor1"], p, 0.7, "15") + _casa_noite(1070, 420, 260, 320, p["cor3"], p, 0.3, "7")
    meio += _monumento(380, 404, p, 0.8)
    meio += _lampiao(470, 236, 0.95, p, False) + _lampiao(1040, 258, 0.95, p) + li("M120 196 Q300 260 470 222", t, 3.4)
    # o varal que caiu, a cadeira que ele foi buscar
    chao2 = _varal(700, 540, 1180, 566, p, r, -6, None, 40)
    chao2 += _mesa(960, 520, 170, p, p["cor2"], t) + _cadeira(940, 524, 1.0, t, 0, 1) + _cadeira(1150, 524, 1.0, t, 0, -1) + _cadeira(1044, 498, 0.9, t)
    chao2 += _cadeira(800, 530, 1.05, t, -82) + _garrafas(990, 462, 3, r, t)
    chao2 += em(330, 540, fora("M-30 0 Q-34 -12 -20 -14 Q-18 -34 0 -34 Q18 -34 20 -14 Q34 -12 30 0 Z", "#fff6c8", t, 4, 2, 2) + fo("M-20 -14 Q0 -24 20 -14 q-4 8 -12 2 q-8 8 -16 0 q-6 4 -12 -2 Z", p["cor1"], t, 3), 1.0, 12)     # um bolo no chão
    frente = fo(f"M{n(TELA[0])} 800 V590 Q20 560 90 640 L150 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} 800 V620 Q1280 590 1240 680 L1220 800 Z", t)
    frente += _varal(-90, -30, 420, -40, p, r, 50, [mistura(c, _noite(p), 0.4) for c in [p["cor1"], p["cor2"], "#fffdf2"]], 60)
    return [ceu, longe, meio, chao2, frente]

def _roda(x, y, rr, dentes, cor, t, gira=0.0, tw=6.0):
    """Engrenagem de recorte."""
    pts = []
    for i in range(dentes * 2):
        a = i * math.pi / dentes + gira
        for k, da in ((0, -0.2), (1, 0.2)):
            rad = rr if i % 2 == 0 else rr * 0.84; aa = a + da * math.pi / dentes
            pts.append(f"{n(x + math.cos(aa) * rad)} {n(y + math.sin(aa) * rad)}")
    d = "M" + " L".join(pts) + " Z"
    s = fora(d, cor, t, tw, 4, 4) + ci(x, y, rr * 0.56, mistura(cor, t, 0.3), t, tw - 1) + ci(x, y, rr * 0.16, t)
    for i in range(5): s += li(f"M{n(x)} {n(y)} L{n(x + math.cos(i * math.tau / 5 + gira) * rr * 0.56)} {n(y + math.sin(i * math.tau / 5 + gira) * rr * 0.56)}", t, tw)
    return s

def doisUns():
    """Atrás do relógio de treze horas. Onde havia um presidente há dois Uns."""
    p = PALETAS["torre_dentro"]; t = p["tinta"]; R = 356.0
    fundo = parede(p["parede"], R, t, 16, 0)
    for i in range(8): fundo += li(f"M{n(TELA[0] + i * 200)} {n(TELA[1])} v{n(R - TELA[1])}", mistura(p["parede"], t, 0.3), 14)
    # o mostrador visto por dentro: a luz do dia atravessa, e as treze horas ficam ao contrário
    C = (640.0, 150.0); RR = 250.0
    fundo += ci(*C, RR + 22, t) + ci(*C, RR, "#fff3c4") + ci(*C, RR, "none", "#c08a3a", 10)
    fundo += op(0.6, ci(C[0], C[1], RR * 0.8, "#fffdf2"))
    for i in range(13):
        a = -i * math.tau / 13 - math.pi / 2
        fundo += li(f"M{n(C[0] + math.cos(a) * RR * 0.84)} {n(C[1] + math.sin(a) * RR * 0.84)} L{n(C[0] + math.cos(a) * RR * 0.95)} {n(C[1] + math.sin(a) * RR * 0.95)}", mistura("#fff3c4", t, 0.55), 9)
    ang = lambda h: -h * math.tau / 13 - math.pi / 2
    for a, comp, w in [(ang(12.98), 0.74, 12), (ang(12.2), 0.5, 16)]:
        fundo += op(0.55, li(f"M{n(C[0])} {n(C[1])} L{n(C[0] + math.cos(a) * RR * comp)} {n(C[1] + math.sin(a) * RR * comp)}", t, w))
    fundo += op(0.6, ci(*C, 16, t))
    # as engrenagens, dos dois lados
    eng = _roda(190, 210, 150, 14, p["cor2"], t, 0.1) + _roda(350, 60, 80, 9, p["cor3"], t, 0.3) + _roda(1090, 190, 170, 16, p["cor1"], t, 0.0) + _roda(930, 40, 70, 8, p["cor2"], t, 0.2)
    eng += _roda(60, 420, 90, 10, p["cor3"], t, 0.5) + _roda(1240, 430, 100, 11, p["cor3"], t, 0.2)
    chao = piso(R + 2, p["chao"], p["grade"], 9)
    # a luz do mostrador no chão, e a sombra dos ponteiros nela
    chao += op(0.4, el(640, 470, 330, 70, "#fff3c4")) + op(0.3, li("M640 470 L500 446", t, 12))
    # o pedal que segurava o relógio, e a faixa rasgada ao meio
    chao += em(960, 462, op(0.2, el(0, 4, 60, 10, t)) + fora("M-50 0 H50 V-14 H-50 Z", "#8a8fb0", t, 5, 3, 3) + g("rotate(-16)", fora("M-44 -16 H40 V-30 H-44 Z", p["cor1"], t, 5, 3, 3)) + li("M40 -26 Q80 -60 70 -130", t, 6))
    chao += em(640, 486, g("rotate(-8)", fora("M-90 -8 H-6 l8 6 l-8 8 l8 6 H-90 Z", p["cor2"], t, 4, 2, 2)) + g("rotate(6)", fora("M90 -8 H12 l-8 6 l8 8 l-8 6 H90 Z", p["cor2"], t, 4, 2, 2)))
    frente = fo(f"M{n(TELA[0])} 800 V600 Q0 570 70 660 L110 800 Z", t) + _roda(1330, 760, 170, 14, t, t, 0.3)
    return [fundo, eng, chao, frente]

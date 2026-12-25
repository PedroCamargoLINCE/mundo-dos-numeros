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

def abracoOito():
    """O Oito e o Menos Oito se abraçam em cima da linha de giz, e o gelo abre na linha."""
    p = PALETAS["abaixo"]; t = p["tinta"]; r = random.Random(8); H = 300.0; Y = 452.0
    ceu, c0 = _ceu(p, r, (1030, 130))
    a = mistura(c0, p["chao"], 0.3); b = mistura(c0, p["chao"], 0.55)
    longe = re_(TELA[0], H - 26, TELA[2], 60, 0, a)
    for i in range(30): longe += _lasca(TELA[0] + (i + 0.5) * TELA[2] / 30 + r.uniform(-12, 12), H - 18, r.uniform(22, 50), a, c0, i, False)
    # a Régua, lá atrás, com a máquina: só o vulto
    v = escuro(c0, 0.35)
    longe += em(170, H + 4, re_(-70, -50, 140, 46, 6, v) + ci(-44, -4, 18, v) + ci(44, -4, 18, v) + fo("M-20 -50 L-30 -104 L-16 -128 H16 L30 -104 L20 -50 Z", v) + el(0, -126, 20, 8, "#e5374f"), 0.8)
    for i in range(5): longe += em(290 + i * 46, H + 6, el(0, -34, 13, 22, "none", v, 9) + li("M-5 -8 V0 M5 -8 V0", v, 5) + fo("M-13 -58 Q0 -70 13 -58 L10 -50 H-10 Z", v), 0.9 + (i % 2) * 0.12)
    lago = _gelo_chao(p, H, r, 8)
    # a linha de giz e o gelo abrindo nela, para os dois lados
    def fenda(lado):
        x0 = 640 + lado * 150; pts_c = [(x0, Y)]; pts_b = []
        x = x0
        while abs(x - 640) < 760:
            x += lado * r.uniform(40, 80); k = (abs(x - x0) / 620) ** 0.8; pts_c.append((x, Y - 4 - k * r.uniform(22, 40))); pts_b.append((x, Y + 4 + k * r.uniform(30, 58)))
        d = "M" + " L".join(f"{n(px)} {n(py)}" for px, py in pts_c + pts_b[::-1]) + " Z"
        return fo(d, p["agua"], t, 6) + recorte(d, "".join(li(f"M{n(x0 + lado * (120 + i * 110))} {n(Y + 4)} q{n(lado * 14)} -7 {n(lado * 28)} 0 t{n(lado * 28)} 0", claro(p["agua"], 0.4), 4) for i in range(5)))
    lago += op(0.8, li(f"M{n(TELA[0])} {n(Y)} H{n(TELA[0] + TELA[2])}", "#ffffff", 9)) + li(f"M{n(TELA[0])} {n(Y)} H{n(TELA[0] + TELA[2])}", "#ffffff", 5, 'stroke-dasharray="26 5 9 4"')
    lago += fenda(-1) + fenda(1)
    for i in range(7): lago += li(f"M{n(640 + r.uniform(-130, 130))} {n(Y + r.uniform(-4, 4))} l{n(r.uniform(-40, 40))} {n(r.uniform(20, 60))} l{n(r.uniform(-30, 30))} {n(r.uniform(10, 40))}", t, 3.4)
    # onde os dois se encostam, o mundo fica em branco
    raios = "".join(fo(f"M640 {n(Y - 130)} L{n(640 + math.cos(i * math.tau / 14) * 420)} {n(Y - 130 + math.sin(i * math.tau / 14) * 300)} L{n(640 + math.cos((i + 0.42) * math.tau / 14) * 420)} {n(Y - 130 + math.sin((i + 0.42) * math.tau / 14) * 300)} Z", "#ffffff") for i in range(14))
    lago += op(0.16, raios) + op(0.4, el(640, Y - 130, 190, 170, "#ffffff")) + op(0.7, el(640, Y - 130, 120, 130, "#ffffff"))
    frente = em(470, 486, el(0, 4, 40, 9, t).replace("/>", ' opacity="0.2"/>') + fo("M-36 -18 Q0 -38 36 -18 L26 6 H-26 Z", "#263a7a", t, 5) + el(0, 8, 36, 9, "#10142a", t, 5) + ci(0, -10, 6, "#ffd23f", t, 3), 1.0, -8)   # o quepe que ele esqueceu
    frente += fo(f"M{n(TELA[0])} 800 V600 L-30 570 L20 650 L70 630 L110 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} 800 V580 L1290 560 L1240 650 L1200 800 Z", t)
    return [ceu, longe, lago, frente]

def _porao(noite):
    """Embaixo do assoalho da Vó, do lado do avesso: a casa do Menos Nove, forrada de carta queimada."""
    p = PALETAS["avesso_dentro"]; t = p["tinta"]; r = random.Random(9); R = 372.0; T = 96.0
    fundo = parede(p["parede"], R, t, 18, 0)
    # quarenta anos de cartas coladas
    for i in range(54):
        x = 60 + (i % 9) * 140 + r.uniform(-34, 34); y = T + 50 + (i // 9) * 46 + r.uniform(-12, 12); w = r.uniform(50, 86); h = r.uniform(34, 52)
        if 520 < x < 760 and y > 250: continue
        carta = fo(f"M{n(-w / 2)} {n(-h / 2)} H{n(w / 2 - 8)} L{n(w / 2)} {n(-h / 2 + 9)} V{n(h / 2 - 4)} L{n(w / 2 - 10)} {n(h / 2)} H{n(-w / 2 + 6)} L{n(-w / 2)} {n(h / 2 - 9)} Z", "#fffdf2", "#5a3a22", 3.4)
        carta += "".join(li(f"M{n(-w / 2 + 9)} {n(-h / 2 + 10 + k * 9)} h{n(w * r.uniform(0.3, 0.7))}", t, 2.2) for k in range(int(h / 13)))
        carta += fo(f"M{n(w / 2 - 8)} {n(-h / 2)} L{n(w / 2)} {n(-h / 2 + 9)} V{n(-h / 2)} Z M{n(-w / 2)} {n(h / 2 - 9)} L{n(-w / 2 + 6)} {n(h / 2)} H{n(-w / 2)} Z", "#2a1a12")
        fundo += em(x, y, carta, 1.0, r.uniform(-12, 12))
    fundo += li(f"M60 {n(T + 110)} H1220 M60 {n(T + 200)} H1220", p["cor3"], 2.4, 'stroke-dasharray="4 7"')
    # o assoalho da Vó, visto por baixo: vigas e tábuas
    teto = re_(TELA[0], TELA[1], TELA[2], T - TELA[1], 0, "#8a5a2e") + li(f"M{n(TELA[0])} {n(T)} H{n(TELA[0] + TELA[2])}", t, 7)
    for i in range(15): teto += li(f"M{n(TELA[0] + i * 100 + 30)} {n(TELA[1])} V{n(T)}", "#5e3a1a", 4)
    for i in range(5): teto += re_(TELA[0] + 60 + i * 310, T - 8, 54, 40, 3, "#6e4522", t, 6)
    teto += recorte(retangulo(TELA[0], TELA[1], TELA[2], T - TELA[1]), pontos(retangulo(TELA[0], T - 40, TELA[2], 40), "#5e3a1a", 9, 2.4))
    if not noite:   # três batidas: a poeira que cai do teto
        for i in range(3): teto += op(0.7, em(590 + i * 50, T + 16 + i * 6, ci(0, 0, 10, "#fff3e0") + ci(12, 8, 7, "#fff3e0") + ci(-10, 9, 6, "#fff3e0") + li("M0 18 v16 M12 22 v10 M-10 22 v12", "#fff3e0", 3)))
    fundo += teto
    chao = piso(R + 2, p["chao"], p["grade"], 8)
    # a mesa de colar: pote de cola, pincel, pedaços
    chao += em(960, 470, op(0.18, el(0, 6, 150, 16, t)) + li("M-110 -70 V0 M110 -70 V0", t, 14) + li("M-110 -68 V-4 M110 -68 V-4", "#8a5a2e", 6) + fora("M-140 -96 H140 L132 -70 H-132 Z", "#b8743a", t, 6, 3, 3)
               + re_(-96, -134, 40, 38, 5, "#ffffff", t, 5) + li("M-76 -134 L-60 -170", t, 6) + g("rotate(-8 20 -100)", re_(-10, -112, 64, 18, 1, "#fffdf2", "#5a3a22", 3.4)) + g("rotate(10 80 -100)", re_(60, -110, 46, 16, 1, "#fffdf2", "#5a3a22", 3.4)), 1.0)
    chao += em(300, 470, op(0.18, el(0, 4, 90, 12, t)) + re_(-80, -46, 160, 44, 6, p["cor1"], t, 6) + re_(-84, -62, 62, 22, 8, "#ffffff", t, 5) + li("M-70 -2 V8 M70 -2 V8", t, 9), 1.0)   # a cama dele
    # a vela: aqui embaixo ela joga sombra
    chao += em(1050, 336, op(0.26, ci(0, -30, 70, "#0b0f24")) + op(0.3, ci(0, -30, 42, "#0b0f24")) + re_(-7, -24, 14, 26, 2, "#fffdf2", t, 4) + fo("M0 -26 Q-9 -38 0 -52 Q9 -38 0 -26 Z", "#0b0f24", t, 3))
    frente = em(640, 470, re_(-44, -40, 88, 16, 5, "#b8743a", t, 6) + li("M-34 -24 L-40 0 M34 -24 L40 0", t, 10) + li("M-34 -24 L-40 0 M34 -24 L40 0", "#8a5a2e", 4))     # o banquinho
    frente += li(f"M704 440 L668 {n(T + 6)}", t, 13) + li(f"M704 438 L668 {n(T + 8)}", "#c08a3a", 5.5)     # o cabo de vassoura, erguido
    escurece = op(0.56, tudo("#101a4a")) if noite else ""
    frente += fo(f"M{n(TELA[0])} {n(TELA[1])} h60 V800 h-60 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} {n(TELA[1])} h-60 V800 h60 Z", t)
    return [fundo + escurece, chao + escurece, frente + (op(0.4, tudo("#101a4a")) if noite else "")]

def tresBatidas(): return _porao(False)
def dezoito(): return _porao(True)

def cartaLeilao():
    """O último lote: uma carta em papel bom, selo caro. Você reconhece a letra antes de ler."""
    p = PALETAS["penhor_dentro"]; t = p["tinta"]; r = random.Random(100); R = 400.0
    ouro = p["cor2"]; v = p["parede"]
    fundo = tudo(escuro(v, 0.25))
    for i in range(24): fundo += re_(TELA[0] + i * TELA[2] / 24, TELA[1], TELA[2] / 48, R - TELA[1], 0, escuro(v, 0.36))
    for x, y, w, h in [(120, 90, 130, 170), (1010, 70, 170, 130), (1040, 230, 110, 130)]:
        fundo += re_(x, y, w, h, 3, ouro, t, 6) + re_(x + 14, y + 14, w - 28, h - 28, 0, escuro(v, 0.5), t, 4) + re_(x + w - 34, y + h - 4, 40, 22, 2, "#fffdf2", t, 3.4) + li(f"M{n(x + w - 26)} {n(y + h + 7)} h22", "#e8213a", 3)
    # cortina de palco, aberta
    for lado in (-1, 1):
        x = 640 + lado * 700; d = f"M{n(x)} {n(TELA[1])} H{n(x - lado * 250)} Q{n(x - lado * 300)} {n(200)} {n(x - lado * 180)} {n(R)} H{n(x)} Z"
        fundo += fo(d, p["cor1"], t, 6) + recorte(d, "".join(li(f"M{n(x - lado * (40 + k * 50))} {n(TELA[1])} Q{n(x - lado * (60 + k * 60))} 200 {n(x - lado * (30 + k * 36))} {n(R)}", escuro(p["cor1"], 0.25), 5) for k in range(5)))
    fundo += re_(TELA[0], TELA[1], TELA[2], 54, 0, p["cor1"], t, 6) + "".join(ci(TELA[0] + 30 + i * 64, TELA[1] + 56, 32, p["cor1"], t, 6) for i in range(23)) + re_(TELA[0], TELA[1], TELA[2], 50, 0, p["cor1"])
    fundo += re_(TELA[0], R - 10, TELA[2], 14, 0, ouro, t, 5)
    chao = re_(TELA[0], R + 4, TELA[2], 500, 0, p["chao"]) + "".join(op(0.5, li(f"M{n(640 + i * 150 * 0.5)} {n(R + 4)} L{n(640 + i * 150 * 1.6)} 800", p["grade"], 5)) for i in range(-9, 10))
    chao += fo(f"M440 {n(R + 4)} H840 L1010 800 H270 Z", p["caminho"]) + op(0.5, li(f"M440 {n(R + 4)} L270 800 M840 {n(R + 4)} L1010 800", t, 5))
    # o canhão de luz na carta
    chao += op(0.14, fo(f"M470 {n(TELA[1])} H590 L640 470 H250 Z", "#fff3c4"))
    # o púlpito, na frente do leiloeiro
    pulp = em(900, 480, op(0.2, el(0, 6, 90, 14, t)) + fo("M-60 0 L-48 -120 H48 L60 0 Z", ouro, t, 6) + li("M-26 -16 L-20 -104 M26 -16 L20 -104", t, 4) + fora("M-78 -160 H78 L66 -116 H-66 Z", p["cor1"], t, 6, 4, 4) + re_(-20, -176, 40, 16, 5, "#8a4a1e", t, 5) + ci(0, -60, 16, "#fffdf2", t, 4) + li("M-7 -60 h14", t, 4))
    # a carta: papel bom, selo caro, e a letra dela
    carta = g("translate(10 12)", op(0.3, re_(-150, -190, 300, 380, 4, t))) + re_(-150, -190, 300, 380, 4, "#fffdf2", t, 6)
    carta += re_(74, -172, 58, 70, 2, ouro, t, 4) + re_(80, -166, 46, 58, 0, "#fffdf2", t, 2.6) + fo("M103 -150 l6 12 l13 2 l-9 9 l2 13 l-12 -6 l-12 6 l2 -13 l-9 -9 l13 -2 Z", p["cor1"], t, 2.6) + "".join(li(f"M40 {n(-160 + k * 12)} q10 -6 20 0 t20 0", t, 2.4) for k in range(4))
    y = -120
    for k, w in enumerate([120, 230, 250, 210, 240, 180, 250, 224, 140]):
        d = f"M-126 {n(y + k * 30)} " + " ".join(f"q{n(r.uniform(5, 9))} {n(r.uniform(-9, -4))} {n(r.uniform(10, 16))} 0 t{n(r.uniform(8, 14))} 0" for _ in range(int(w / 26)))
        carta += li(d, "#2a3a8c", 3.6)
    carta += em(96, 150, li("M-14 0 H14 M0 -14 V14", "#2a3a8c", 4) + li("M-14 -14 l5 8 M14 -14 l-5 8 M-22 2 h-10 M-22 8 h-9 M22 2 h10 M22 8 h9", "#2a3a8c", 2.6) + ci(-5, -4, 1.8, "#2a3a8c") + ci(5, -4, 1.8, "#2a3a8c"), 1.0, -8)   # o + que virou gatinho
    carta += ci(-96, 150, 22, p["cor1"], t, 4) + li("M-106 150 h20 M-96 140 v20", escuro(p["cor1"], 0.3), 4)
    frente_carta = em(440, 262, carta, 0.92, -7)
    # a plateia, de costas
    plateia = ""
    for i in range(12):
        x = TELA[0] + 40 + i * 122 + r.uniform(-16, 16); h = r.uniform(70, 130); plateia += el(x, 800 - h, 44, 56, t) + fo(f"M{n(x - 70)} 800 Q{n(x - 60)} {n(800 - h + 60)} {n(x)} {n(800 - h + 56)} Q{n(x + 60)} {n(800 - h + 60)} {n(x + 70)} 800 Z", t)
        if i % 4 == 1: plateia += re_(x + 40, 800 - h - 60, 40, 30, 3, "#fffdf2", t, 4) + li(f"M{n(x + 60)} {n(800 - h - 30)} V{n(800 - h + 30)}", t, 7)
    return [fundo, chao, pulp, frente_carta, plateia]

def _predio(x, y, w, h, cor, t, r, letreiro=""):
    """Prédio de Vermelho: alto, apertado, de janela apagada e neve em cima."""
    s = op(0.22, el(x + w / 2, y + 4, w * 0.6, 12, t)) + fora(retangulo(x, y - h, w, h), cor, t, 6, 5, 5) + recorte(retangulo(x, y - h, w, h), pontos(retangulo(x + w * 0.6, y - h, w, h), escuro(cor, 0.24), 9, 2.2))
    cols = max(2, int(w / 54)); lin = max(2, int((h - 90) / 62))
    for i in range(cols):
        for k in range(lin):
            X = x + 16 + i * (w - 32) / cols; Y = y - h + 26 + k * 62; ww = (w - 32) / cols - 12
            s += re_(X, Y, ww, 40, 3, "#f2c14e" if r.random() < 0.14 else "#1a0a14", t, 4) + li(f"M{n(X + ww / 2)} {n(Y)} v40", t, 3) + fo(f"M{n(X - 4)} {n(Y + 40)} h{n(ww + 8)} v6 q{n(-ww / 2 - 4)} 8 {n(-ww - 8)} 0 Z", "#ffffff", t, 2.6)
    s += fo(f"M{n(x + w * 0.4)} {n(y)} v-56 q{n(w * 0.1)} -16 {n(w * 0.2)} 0 v56 Z", "#1a0a14", t, 4)
    s += fo(f"M{n(x - 8)} {n(y - h)} q{n(w * 0.2)} -22 {n(w * 0.42)} -8 q{n(w * 0.3)} -20 {n(w * 0.58 + 16)} 8 v12 q{n(-w * 0.25)} 10 {n(-w * 0.5)} 2 q{n(-w * 0.3)} 12 {n(-w * 0.5 - 16)} -2 Z", "#ffffff", t, 5)
    if letreiro:      # letreiro que apaga em vez de acender
        lw = 26 * len(letreiro) + 54
        s += g(f"translate({n(x + w / 2 - lw / 2)} {n(y - h * 0.46)})", op(0.34, el(lw / 2, 22, lw * 0.7, 44, "#05070f")) + re_(0, 0, lw, 44, 6, "#1a0a14", t, 5) + li("M12 22 h16", "#5a2030", 6) + glifo(letreiro, 36, 8, 28, "#5a2030", 5) + "".join(ci(8 + i * (lw - 16) / 6, -6, 3.4, "#05070f") for i in range(7)))
    return s

def _lampiao_escuro(x, y, e, t):
    s = op(0.32, ci(0, -150, 70, "#05070f")) + op(0.34, ci(0, -150, 44, "#05070f")) + op(0.2, el(0, 0, 24, 6, t)) + li("M0 0 V-128", t, 9) + li("M0 -4 V-126", "#8fa0c6", 3.4) + re_(-12, -8, 24, 10, 3, t)
    s += fora("M-16 -130 L-11 -168 H11 L16 -130 Z", "#0b0f24", t, 5, 2, 2) + li("M-16 -170 H16 M0 -170 V-180", t, 5) + fo("M-18 -172 q18 -14 36 0 Z", "#ffffff", t, 3)
    return em(x, y, s, e)

def vermelhoVista():
    """Vermelho. Lampião que escurece, letreiro que apaga, e gente com pressa de chegar atrasada."""
    p = PALETAS["vermelho"]; t = p["tinta"]; r = random.Random(100); H = 352.0
    ceu, c = _ceu(p, r, (1040, 130))
    b = mistura(c, p["parede"], 0.3); longe = ""
    x = TELA[0] - 20
    while x < TELA[0] + TELA[2] + 40:
        w = r.uniform(70, 120); h = r.uniform(120, 260)
        longe += re_(x, H + 34 - h, w, h, 0, b) + fo(f"M{n(x - 4)} {n(H + 34 - h)} q{n(w / 2)} -16 {n(w + 8)} 0 v8 h{n(-w - 8)} Z", mistura("#ffffff", c, 0.5))
        longe += "".join(re_(x + 12 + (i % 3) * 26, H + 34 - h + 24 + (i // 3) * 40, 12, 18, 1, mistura(b, "#05070f", 0.5)) for i in range(int(h / 40) * 3 - 3))
        x += w + r.uniform(2, 16)
    longe += re_(TELA[0], H + 26, TELA[2], 40, 0, b)
    meio = re_(TELA[0], H + 24, TELA[2], TELA[3], 0, p["chao"]) + caderno(H + 24, p["grade"])
    rua = "M-140 446 H1420 V800 H-140 Z"
    meio += fo(rua, p["caminho"], t, 5) + recorte(rua, pontos(retangulo(TELA[0], 600, TELA[2], 220), escuro(p["caminho"], 0.14), 11, 2.4))
    for x, w, h, cor, let in [(-60, 230, 330, p["parede"], ""), (190, 200, 390, mistura(p["cor1"], t, 0.25), "100"), (410, 170, 300, p["parede"], ""), (800, 190, 360, mistura(p["cor1"], t, 0.15), "60"), (1010, 220, 310, p["parede"], ""), (1250, 200, 380, mistura(p["cor1"], t, 0.3), "")]:
        meio += _predio(x, 438, w, h, cor, t, r, let)
    for x in (150, 620, 780, 1220): meio += _lampiao_escuro(x, 448, 1.0, t)
    # montinhos de neve, e o carrinho de sorvete (aqui embaixo, vende bem)
    for x, e in [(60, 1.2), (400, 0.9), (720, 1.4), (1000, 1.0), (1340, 1.3)]: meio += em(x, 452, fo("M-40 0 Q-30 -22 0 -18 Q30 -26 44 0 Z", "#ffffff", t, 3.4), e)
    car = op(0.2, el(0, 4, 70, 10, t)) + ci(-30, -14, 16, t) + ci(-30, -14, 7, "#c6d2ea") + ci(34, -14, 16, t) + ci(34, -14, 7, "#c6d2ea") + fora("M-56 -18 V-70 H56 V-18 Z", "#fffdf2", t, 5, 3, 3) + re_(-56, -52, 112, 10, 0, p["cor1"])
    car += li("M0 -70 V-150", t, 6) + fora("M-70 -150 Q0 -200 70 -150 Z", p["cor1"], t, 5, 3, 3) + li("M-36 -150 Q-30 -180 0 -186 M36 -150 Q30 -180 0 -186", "#ffffff", 5) + fora("M-10 -84 l10 22 l10 -22 Z", "#d99a55", t, 3, 1.5, 1.5) + ci(0, -90, 10, "#ffb0cc", t, 3)
    meio += em(940, 486, car, 1.0)
    frente = ""
    for x, v, e in [(90, "13", 1.6), (330, "5", 1.5), (1090, "60", 1.6), (1300, "7", 1.9)]:
        frente += em(x, 800, li(f"M{-30 * len(v) - 46} -74 h30", t, 22) + glifo(v, -30 * len(v), -150, 150, t, 30) + fo("M-40 -150 H40 L28 -160 Q22 -190 0 -190 Q-22 -190 -28 -160 Z", t), e)
    return [ceu, longe, meio, frente]

def _cama_pensao(x, y, p, t, e=1.0, feita=False, vira=1):
    s = op(0.2, el(0, 6, 120, 14, t)) + li("M-100 0 V-40 M100 0 V-30", t, 10) + fora("M-108 -40 V-112 Q-108 -126 -94 -126 H-86 V-40 Z", "#c08a3a", t, 5, 3, 3)
    s += fora("M-92 -34 H104 V-62 Q104 -72 94 -72 H-92 Z", "#fffdf2", t, 5, 3, 3) + fora("M-40 -72 H104 V-44 Q40 -34 -40 -46 Z", p["cor3"] if feita else p["cor1"], t, 4.4, 3, 3)
    s += fora("M-88 -74 Q-88 -94 -64 -92 Q-44 -94 -44 -74 Z", "#ffffff", t, 4, 2, 2)
    if not feita: s += li("M0 -60 q20 10 44 0 M30 -52 q16 8 40 2", t, 3)
    return g(f"translate({n(x)} {n(y)}) scale({n(e * vira)} {n(e)})", s)

def circoPensao():
    """O quarto da pensão, com as camas afastadas. Aqui embaixo não tem circo. E daí?"""
    p = PALETAS["vermelho_dentro"]; t = p["tinta"]; R = 350.0
    fundo = parede(p["parede"], R, t, 18, 100, escuro(p["parede"], 0.18))
    for i in range(11):
        for k in range(2): fundo += op(0.35, em(TELA[0] + 60 + i * 130 + k * 65, 50 + k * 90, li("M-10 0 h20", claro(p["parede"], 0.35), 6)))     # papel de parede de tracinho
    fundo += janela(540, 60, 200, 150, p, "#1c1430") + "".join(ci(560 + (i * 67 % 170), 76 + (i * 41 % 120), 2.6, "#d9c8c0") for i in range(9))
    # a porta, entreaberta: alguém assiste de quepe na mão
    fundo += re_(1040, 70, 160, R - 70, 6, t) + re_(1052, 82, 136, R - 84, 2, "#140a12") + fora(f"M1040 76 L990 96 V{n(R + 14)} L1040 {n(R)} Z", "#c08a3a", t, 6, 3, 3) + ci(1002, 226, 6, p["cor2"], t, 3)
    fundo += em(260, 150, re_(-50, -40, 100, 80, 3, "#c08a3a", t, 5) + re_(-40, -30, 80, 60, 1, "#fffdf2", t, 3) + li("M-24 10 q24 -40 48 0", t, 3.4))
    # o lençol pendurado de cortina de circo
    fundo += li("M330 40 H980", t, 5) + fora("M340 40 H500 q-20 110 -70 190 q-60 -70 -90 -190 Z", p["cor1"], t, 5, 4, 4) + fora("M970 40 H810 q20 110 70 190 q60 -70 90 -190 Z", p["cor1"], t, 5, 4, 4)
    for xx in (380, 430, 860, 910): fundo += li(f"M{xx} 44 q-4 60 {'-' if xx < 640 else ''}20 120", "#fffdf2", 6)
    chao = piso(R + 2, p["chao"], p["grade"], 9)
    # o risco de giz que divide o quarto, e a cama feita do lado de lá
    chao += li(f"M930 {n(R + 4)} L1010 800", "#fffdf2", 9, 'stroke-dasharray="26 8"') + li(f"M930 {n(R + 4)} L1010 800", t, 2, 'stroke-dasharray="2 30"')
    chao += _cama_pensao(1190, 452, p, t, 1.0, True, -1)
    chao += _cama_pensao(120, 430, p, t, 0.9) + g("rotate(-8 150 500)", _cama_pensao(150, 500, p, t, 1.05))
    chao += el(640, 478, 250, 44, mistura(p["cor2"], p["chao"], 0.5), t, 5) + el(640, 478, 200, 32, mistura(p["cor1"], p["chao"], 0.55))      # o picadeiro: um tapete
    chao += em(350, 470, re_(-26, -30, 52, 30, 3, "#c08a3a", t, 4) + re_(-18, -22, 36, 10, 1, "#fffdf2", t, 2.6))      # a bilheteria: um caixote
    # os três sapatos, no ar, na ordem
    sap = lambda x, y, a: em(x, y, fora("M-18 4 V-10 H-4 V-2 Q12 -4 18 4 V10 H-18 Z", "#2a2f45", t, 3.4, 2, 2) + li("M-18 7 H18", "#fffdf2", 2.4), 1.0, a)
    ar = sap(770, 190, -30) + sap(826, 150, 40) + sap(876, 206, 160) + li("M760 220 q-6 10 -2 20 M884 236 q6 10 2 20", "#fffdf2", 3)
    frente = fo(f"M{n(TELA[0])} 800 V580 Q10 550 70 650 L110 800 Z", t) + lustre(640, 40, p, 0.9)
    return [fundo, chao, ar, frente]

def cofreRinque():
    """O cofre da Casa é um rinque. No fim do gelo, uma mesinha, duas xícaras e ela servindo chá."""
    p = PALETAS["penhor_dentro"]; t = p["tinta"]; R = 300.0; r = random.Random(4)
    fundo = parede(p["parede"], R, t, 14, 0)
    # a parede de gavetas: cada uma é uma dívida
    for i in range(22):
        for k in range(6):
            x = TELA[0] + 10 + i * 64; y = 6 + k * 46
            if 500 < x < 760 and k > 0: continue
            fundo += re_(x, y, 58, 40, 3, mistura(p["parede"], t, 0.2 + (i + k) % 3 * 0.07), t, 3.4) + re_(x + 20, y + 16, 18, 8, 2, p["cor2"], t, 2.4)
    # a porta do cofre, aberta
    fundo += ci(640, 190, 132, t) + ci(640, 190, 116, "#140a12") + ci(640, 190, 116, "none", "#8fa0c6", 8)
    fundo += g("translate(790 190)", el(0, 0, 44, 124, "#8fa0c6", t, 7) + el(6, 0, 30, 104, "#5a6a8e", t, 4) + ci(8, 0, 16, p["cor2"], t, 4) + li("M8 -16 V16 M-8 0 H24", t, 4))
    fundo += re_(600, 150, 80, 64, 3, "#fffdf2", t, 4) + li("M612 168 H668 M612 182 H668 M612 196 H650", t, 3) + ci(662, 204, 6, p["cor1"], t, 2.4)      # o original
    gelo = "#cfe6f2"
    chao = re_(TELA[0], R + 2, TELA[2], TELA[3], 0, gelo) + li(f"M{n(TELA[0])} {n(R + 2)} H{n(TELA[0] + TELA[2])}", t, 6)
    # o reflexo do cofre no chão encerado, e os riscos de patim de quem tentou chegar depressa
    chao += op(0.3, el(640, R + 150, 110, 150, "#140a12")) + op(0.5, fo(f"M520 {n(R + 2)} H760 L900 800 H380 Z", "#ffffff"))
    for i in range(12):
        x = TELA[0] + 80 + r.random() * (TELA[2] - 160); y = R + 40 + r.random() * 380
        chao += li(f"M{n(x)} {n(y)} q{n(r.uniform(30, 90))} {n(r.uniform(-14, 14))} {n(r.uniform(90, 200))} {n(r.uniform(-8, 20))}", "#ffffff", 3.4) + (li(f"M{n(x + 40)} {n(y + 12)} l14 6 l-8 10", mistura(gelo, t, 0.35), 2.6) if i % 3 == 0 else "")
    # a mesinha, as duas xícaras, o bule
    mesa = op(0.2, el(0, 6, 90, 12, t)) + li("M0 0 V-70", t, 12) + li("M0 -2 V-68", p["cor2"], 5) + el(0, 0, 36, 8, p["cor2"], t, 4) + fora("M-76 -70 Q0 -92 76 -70 Q0 -52 -76 -70 Z", "#fffdf2", t, 5, 3, 3)
    xic = lambda x: em(x, -78, fora("M-12 -14 H12 Q12 2 0 2 Q-12 2 -12 -14 Z", "#fffdf2", t, 3.4, 1.5, 1.5) + li("M12 -10 q10 2 0 10", t, 3) + el(0, 4, 18, 4, "#fffdf2", t, 2.6) + li("M-4 -22 q-6 -8 0 -16 M4 -24 q6 -8 0 -14", "#ffffff", 3))
    mesa += xic(-40) + xic(44) + em(0, -84, fora("M-16 0 Q-22 -26 0 -28 Q22 -26 16 0 Z", p["cor1"], t, 4, 2, 2) + li("M16 -18 q14 -4 16 -16 M-16 -8 q-12 -2 -10 -16", t, 4) + ci(0, -31, 4, p["cor2"], t, 2.4))
    chao += em(700, 452, mesa, 1.15)
    frente = fo(f"M{n(TELA[0])} 800 V600 Q0 580 60 660 L90 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} 800 V610 Q1290 590 1250 670 L1230 800 Z", t)
    return [fundo, chao, frente]

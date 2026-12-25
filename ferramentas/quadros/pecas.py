"""Peças de cenário que se repetem nos quadros. Tudo devolve SVG em texto. O pé de cada peça é (x, y)."""
import math, random
from quadros import *

def nuvem(x, y, e, cor="#ffffff", sombra=""):
    d = "M-70 0 Q-92 0 -90 -20 Q-88 -40 -64 -38 Q-56 -66 -22 -60 Q-6 -84 24 -66 Q54 -74 62 -44 Q92 -44 90 -18 Q90 0 68 0 Z"
    return em(x, y, fo(d, cor) + (recorte(d, pontos("M-100 -22 H100 V10 H-100 Z", sombra, 8, 2.1)) if sombra else ""), e)

def sinais_no_ceu(cor, semente, quantos=16, ate=300.0):
    """As marquinhas de conta que sobraram no céu do caderno."""
    r = random.Random(semente); s = ""
    for _ in range(quantos):
        x = TELA[0] + r.random() * TELA[2]; y = TELA[1] + r.random() * (ate - TELA[1]); t = r.choice([10, 13, 17]); k = r.choice("+=-")
        if k == "+": s += re_(x - t, y - 2.5, t * 2, 5, 0, cor) + re_(x - 2.5, y - t, 5, t * 2, 0, cor)
        elif k == "=": s += re_(x - t * 1.6, y - 6, t * 3.2, 4.5, 0, cor) + re_(x - t * 1.6, y + 4, t * 3.2, 4.5, 0, cor)
        else: s += re_(x - t * 1.4, y - 2.5, t * 2.8, 5, 0, cor)
    return op(0.16, s)

def morro(x, y, rx, ry, cor): return fo(f"M{n(x - rx)} {n(y)} A{n(rx)} {n(ry)} 0 0 1 {n(x + rx)} {n(y)} Z", cor)

def casinha(x, y, w, h, cor):
    """Silhueta de casa, para o horizonte."""
    return fo(f"M{n(x)} {n(y)} v{n(-h)} l{n(-w * 0.08)} 0 l{n(w * 0.26)} {n(-h * 0.55)} h{n(w * 0.64)} l{n(w * 0.26)} {n(h * 0.55)} l{n(-w * 0.08)} 0 v{n(h)} Z", cor)

def copa(x, y, e, cor):
    """Silhueta de árvore, para o horizonte."""
    return re_(x - 4 * e, y - 60 * e, 8 * e, 60 * e, 0, cor) + ci(x, y - 74 * e, 30 * e, cor) + ci(x - 20 * e, y - 54 * e, 20 * e, cor) + ci(x + 21 * e, y - 52 * e, 21 * e, cor)

def caderno(y0, cor, linhas=9, colunas=17, fuga=(640.0, -900.0)):
    """A grade do chão: quadriculado de caderno, deitado, indo até o horizonte y0."""
    s = ""
    for i in range(1, linhas + 1):
        y = y0 + (TELA[1] + TELA[3] - y0) * (i / linhas) ** 1.7; s += li(f"M{n(TELA[0])} {n(y)} H{n(TELA[0] + TELA[2])}", cor, 2 + 2.5 * i / linhas)
    for i in range(-colunas, colunas + 1):
        xb = fuga[0] + i * 150; yb = TELA[1] + TELA[3]; k = (y0 - fuga[1]) / (yb - fuga[1])
        s += li(f"M{n(fuga[0] + (xb - fuga[0]) * k)} {n(y0)} L{n(xb)} {n(yb)}", cor, 3)
    return s

def casa(x, y, w, h, cor, p, porta=0.5, velha=False, tw=6.0, placa=""):
    """Fachada como as do mapa, maior e com mais detalhe. (x, y) é o canto de baixo à esquerda; h é a altura até a cumeeira."""
    t = p["tinta"]; pa = h * 0.5; s = ""
    s += op(0.16, el(x + w / 2 + 14, y + 4, w * 0.56, 16, t))
    s += re_(x + 10, y - pa, w - 20, pa, 4, "#ffffff", t, tw)
    s += recorte(retangulo(x + 10, y - pa, w - 20, pa), pontos(retangulo(x + w * 0.62, y - pa, w, pa), claro(cor, 0.35), 9, 2.2) + op(0.4, li(f"M{n(x + 14)} {n(y - 16)} H{n(x + w - 14)}", cor, 7)))
    telha = f"M{n(x - 6)} {n(y - pa + 6)} L{n(x + w * 0.14)} {n(y - h)} H{n(x + w * 0.86)} L{n(x + w + 6)} {n(y - pa + 6)} Z"
    s += fora(telha, cor, t, tw, 5, 5)
    fiadas = max(3, int((h - pa) / 26)); corpo = ""
    for i in range(fiadas):
        yy = y - pa + 6 - (i + 1) * (h - pa + 6) / (fiadas + 1); k = (i + 1) / (fiadas + 1) * w * 0.2
        corpo += li(f"M{n(x - 6 + k + 6)} {n(yy)} H{n(x + w + 6 - k - 6)}", t, 3.4)
        xx = x + 26 + (i % 2) * 22
        while xx < x + w - 20: corpo += li(f"M{n(xx)} {n(yy)} v13", t, 3.4); xx += 44
    s += op(0.55, recorte(telha, corpo))
    if not velha: s += re_(x + w * 0.7, y - h - 40, 30, 44, 2, "#ffffff", t, tw) + re_(x + w * 0.7 - 5, y - h - 48, 40, 13, 4, cor, t, tw)
    lp = min(58.0, w * 0.2); px = x + w * porta - lp / 2; ap = pa * 0.74
    for jx in ([0.2, 0.8] if 0.35 < porta < 0.65 else [0.17, 0.43] if porta > 0.65 else [0.57, 0.83]):
        X = x + w * jx - 22; Y = y - pa * 0.78
        s += re_(X, Y, 44, 46, 3, "#ffe58a" if not velha else t, t, tw - 1) + li(f"M{n(X + 22)} {n(Y)} v46 M{n(X)} {n(Y + 22)} h44", t, 4) + re_(X - 6, Y + 44, 56, 9, 3, "#ffffff", t, tw - 1.5)
        if not velha: s += fo(f"M{n(X + 3)} {n(Y + 3)} h17 v17 h-17 Z", "#fff6c8")
        else: s += li(f"M{n(X - 8)} {n(Y - 6)} l60 60 M{n(X + 52)} {n(Y - 6)} l-60 60", t, 9) + li(f"M{n(X - 8)} {n(Y - 6)} l60 60 M{n(X + 52)} {n(Y - 6)} l-60 60", "#b98a55", 4)
    s += fo(f"M{n(px)} {n(y - 4)} V{n(y - ap + lp / 2)} Q{n(px)} {n(y - ap)} {n(px + lp / 2)} {n(y - ap)} Q{n(px + lp)} {n(y - ap)} {n(px + lp)} {n(y - ap + lp / 2)} V{n(y - 4)} Z", cor if not velha else "#8a6a4a", t, tw)
    s += ci(px + lp - 12, y - ap * 0.45, 4.5, "#ffd23f", t, 3) + re_(px - 9, y - 9, lp + 18, 11, 3, "#c6d2ea", t, tw - 1)
    if placa: s += re_(px + lp / 2 - 17, y - ap - 34, 34, 26, 4, "#fffdf2", t, 4) + glifo(placa, px + lp / 2 - 6 * len(placa), y - ap - 30, 18, t, 3.4)
    return s

def arvore(x, y, e, cor, t, v=0, tw=6.0):
    """Árvore de fatores: o tronco se divide como uma conta de fatoração."""
    copas = [[[0, -66, 27], [-17, -46, 19], [18, -44, 20]], [[-9, -62, 24], [16, -54, 22], [-2, -40, 17]], [[0, -58, 30]], [[-14, -52, 22], [14, -66, 23], [18, -42, 17]]][v % 4]
    w = tw / e; tr = "M0 -2 V-26 M0 -22 L-15 -42 M0 -26 L16 -44"
    s = op(0.16, el(4, 0, 26, 7, t)) + li(tr, "#ffffff", 7.5 + w * 1.6) + li(tr, t, 7.5)
    for c in copas: s += ci(c[0], c[1], c[2] + w * 1.1, "#ffffff")
    for c in copas: s += ci(c[0], c[1], c[2], t)
    for c in copas: s += ci(c[0], c[1], c[2] - w, cor)
    for c in copas:
        r = c[2] - w; d = f"M{n(c[0] - r)} {n(c[1])} a{n(r)} {n(r)} 0 1 0 {n(2 * r)} 0 a{n(r)} {n(r)} 0 1 0 {n(-2 * r)} 0 Z"
        s += recorte(d, op(0.3, pontos(f"M{n(c[0] - r * 0.2)} {n(c[1] - r)} h{n(r * 1.4)} v{n(r * 2.2)} h{n(-r * 2.6)} Z", t, 6, 1.8))) + op(0.6, li(f"M{n(c[0] - r * 0.6)} {n(c[1] - r * 0.2)} q3 -9 11 -11", "#ffffff", 3))
    return em(x, y, s, e)

def poste(x, y, e, p, aceso=True, tw=6.0):
    t = p["tinta"]; w = tw / e
    s = op(0.2, el(0, -1, 17, 5, t)) + (op(0.3, ci(0, -97, 30, p["cor2"])) + op(0.3, ci(0, -97, 19, p["cor2"])) if aceso else "") + li("M0 -2 V-82", t, 5 + w) + li("M0 -6 V-80", p["cor2"], 3.4) + re_(-9, -7, 18, 8, 3, t)
    s += fora("M-13 -84 L-9 -108 H9 L13 -84 Z", "#fff3c4" if aceso else "#c6d2ea", t, w, 1.5, 1.5) + li("M-13 -110 H13 M0 -110 V-117", t, w)
    return em(x, y, s, e)

def cerca(x1, x2, y, p, alt=44.0, passo=58.0, tw=5.0):
    t = p["tinta"]; s = li(f"M{n(x1)} {n(y - alt * 0.72)} H{n(x2)} M{n(x1)} {n(y - alt * 0.36)} H{n(x2)}", t, tw + 5) + li(f"M{n(x1)} {n(y - alt * 0.72)} H{n(x2)} M{n(x1)} {n(y - alt * 0.36)} H{n(x2)}", "#ffffff", 4.4)
    x = x1
    while x <= x2 + 1: s += li(f"M{n(x)} {n(y)} V{n(y - alt)}", t, tw + 7) + li(f"M{n(x)} {n(y - 6)} V{n(y - alt + 5)}", p["cor2"], 5); x += passo
    return s

def tufo(x, y, e, cor, t=""):
    d = "M-16 0 Q-18 -16 -24 -22 Q-10 -18 -8 -6 Q-6 -24 -2 -34 Q4 -22 4 -6 Q8 -20 18 -24 Q14 -12 14 0 Z"
    return em(x, y, fo(d, cor, t, 4 / e), e)

def flor(x, y, e, cor, t, miolo="#ffd23f"):
    s = li("M0 0 Q-3 -16 0 -30", t, 4.4) + "".join(ci(math.cos(i * math.tau / 5) * 8, -34 + math.sin(i * math.tau / 5) * 8, 6, cor, t, 3) for i in range(5)) + ci(0, -34, 4.4, miolo, t, 2.6)
    return em(x, y, s, e)

def cartaz_oito(x, y, e, t, gira=0.0):
    """O cartaz do regime: um oito deitado, de olhos fechados."""
    s = re_(-30, -84, 60, 74, 2, "#fffdf2", t, 4.4) + li("M-17 -56 C-30 -72 -30 -40 -17 -56 C-4 -72 17 -40 4 -56 M17 -56 C30 -72 30 -40 17 -56 C4 -72 -17 -40 -4 -56", "#e8213a", 5) + li("M-18 -57 h7 M11 -57 h7", t, 2.6) + li("M-18 -30 H18 M-18 -21 H8", t, 3.4)
    return em(x, y, s, e, gira)

def rasgo(x, y1, y2, r, dente=26.0, lado=1):
    """Borda de papel rasgado, descendo de y1 a y2 em torno de x. Devolve só os pontos (para compor um caminho)."""
    pts = []; y = y1
    while y < y2: pts.append((x + lado * r.uniform(-dente, dente) * 0.6, y)); y += r.uniform(dente * 0.5, dente * 1.3)
    pts.append((x, y2)); return pts

def piso(y0, cor, t, tabuas=9, fuga=(640.0, -500.0), tw=4.0):
    """Assoalho em perspectiva, do rodapé y0 até a base da tela."""
    s = re_(TELA[0], y0, TELA[2], TELA[1] + TELA[3] - y0, 0, cor)
    for i in range(-tabuas, tabuas + 1):
        xb = fuga[0] + i * 170; yb = TELA[1] + TELA[3]; k = (y0 - fuga[1]) / (yb - fuga[1])
        s += op(0.5, li(f"M{n(fuga[0] + (xb - fuga[0]) * k)} {n(y0)} L{n(xb)} {n(yb)}", t, tw))
    return s

def janela(x, y, w, h, p, fora_="#bfe9fb", grade=False, tw=6.0):
    t = p["tinta"]; s = re_(x - 10, y - 10, w + 20, h + 20, 4, p["cor2"], t, tw) + re_(x, y, w, h, 2, fora_, t, tw - 1.5)
    s += recorte(retangulo(x, y, w, h), op(0.7, li(f"M{n(x + w * 0.15)} {n(y + h * 0.75)} L{n(x + w * 0.55)} {n(y + h * 0.1)} M{n(x + w * 0.4)} {n(y + h * 0.95)} L{n(x + w * 0.85)} {n(y + h * 0.25)}", "#ffffff", 9)))
    if grade:
        for i in range(1, 5): s += li(f"M{n(x + w * i / 5)} {n(y)} v{n(h)}", t, tw + 1)
        s += li(f"M{n(x)} {n(y + h / 2)} h{n(w)}", t, tw + 1)
    else: s += li(f"M{n(x + w / 2)} {n(y)} v{n(h)} M{n(x)} {n(y + h / 2)} h{n(w)}", t, tw - 1)
    return s + re_(x - 16, y + h + 8, w + 32, 12, 3, "#ffffff", t, tw - 1)

def parede(cor, y_rodape, t, tabuas=22, lambri=0.0, cor_lambri=""):
    """Parede de fundo, com as tábuas em pé e, se quiser, um lambri embaixo. Vai até o rodapé."""
    s = tudo(cor)
    for i in range(tabuas + 1): s += re_(TELA[0] + TELA[2] * i / tabuas, TELA[1], TELA[2] / tabuas / 2, y_rodape - TELA[1], 0, escuro(cor, 0.05))
    if lambri: s += re_(TELA[0], y_rodape - lambri, TELA[2], lambri, 0, cor_lambri or escuro(cor, 0.14)) + li(f"M{n(TELA[0])} {n(y_rodape - lambri)} H{n(TELA[0] + TELA[2])}", t, 5)
    return s + re_(TELA[0], y_rodape - 14, TELA[2], 16, 0, escuro(cor, 0.3)) + li(f"M{n(TELA[0])} {n(y_rodape - 14)} H{n(TELA[0] + TELA[2])} M{n(TELA[0])} {n(y_rodape + 2)} H{n(TELA[0] + TELA[2])}", t, 5)

def lousa(x, y, w, h, t, linhas, giz="#e4f3ee", alt=48.0):
    """Lousa com contas a giz. linhas: textos com algarismos e sinais."""
    s = re_(x - 14, y - 14, w + 28, h + 28, 3, "#c08a3a", t, 6) + re_(x, y, w, h, 0, "#1f5b53", t, 4.5)
    s += recorte(retangulo(x, y, w, h), op(0.12, pontos(retangulo(x, y, w, h), "#ffffff", 13, 3)) + op(0.16, fo(f"M{n(x + w * 0.5)} {n(y + h * 0.1)} q{n(w * 0.3)} {n(h * 0.2)} {n(w * 0.1)} {n(h * 0.5)} q{n(-w * 0.3)} {n(h * 0.1)} {n(-w * 0.1)} {n(-h * 0.5)} Z", "#ffffff")))
    for i, l in enumerate(linhas): s += glifo(l, x + 34, y + 22 + i * (alt + 20), alt, giz, 5.5)
    return s + re_(x + w * 0.3, y + h + 14, w * 0.4, 10, 2, "#c08a3a", t, 4.5) + re_(x + w * 0.36, y + h + 6, 26, 8, 2, "#ffffff", t, 3)

def carteira(x, y, e, p, vira=1):
    t = p["tinta"]; s = li("M-34 -36 V0 M34 -36 V0", t, 9) + fora("M-48 -66 H48 L54 -34 H-54 Z", p["cor2"], t, 6, 3, 3) + li("M-24 -52 h16 M6 -56 v12 M0 -50 h12", t, 3.4)
    s += li("M-64 -20 V0 M-96 -20 V0", t, 8) + re_(-102, -30, 46, 12, 4, p["cor2"], t, 5) + fo("M-100 -30 L-106 -78 H-82 L-80 -30 Z", p["cor1"], t, 5)
    return g(f"translate({n(x)} {n(y)}) scale({n(e * vira)} {n(e)})", s)

def mesa_de_conta(x, y, p, acesa=True, tw=6.0):
    """A mesa de pedra, com dois lugares para as mãos e o + no meio. (x, y) é o meio do tampo."""
    t = p["tinta"]; s = op(0.2, el(x, y + 118, 250, 26, t))
    s += fo(f"M{n(x - 150)} {n(y + 30)} L{n(x - 132)} {n(y + 116)} Q{n(x)} {n(y + 140)} {n(x + 132)} {n(y + 116)} L{n(x + 150)} {n(y + 30)} Z", "#7c8bab", t, tw)
    s += recorte(f"M{n(x - 150)} {n(y + 30)} L{n(x - 132)} {n(y + 116)} Q{n(x)} {n(y + 140)} {n(x + 132)} {n(y + 116)} L{n(x + 150)} {n(y + 30)} Z", pontos(retangulo(x + 20, y, 200, 160), "#5a6a8e", 10, 2.6) + li(f"M{n(x - 90)} {n(y + 70)} l14 22 M{n(x - 40)} {n(y + 96)} l-8 18 M{n(x + 60)} {n(y + 80)} l10 20", "#5a6a8e", 4))
    s += el(x, y + 14, 250, 64, "#8fa0c6", t, tw) + el(x, y, 250, 64, "#c6d2ea", t, tw)
    for lado in (-1, 1): s += el(x + lado * 132, y + 2, 52, 22, "#a9b6d6", t, 4) + el(x + lado * 132, y + 2, 30, 12, "#8fa0c6")
    mais = f"M{n(x)} {n(y - 26)} V{n(y + 26)} M{n(x - 44)} {n(y)} H{n(x + 44)}"
    if acesa: s += op(0.35, el(x, y, 96, 44, p["cor2"])) + op(0.5, el(x, y, 66, 30, claro(p["cor2"], 0.4)))
    return s + li(mais, t, 22) + li(mais, p["cor2"] if acesa else "#8fa0c6", 11) + (li(mais, "#ffffff", 3.4) if acesa else "")

def feixe(x1, x2, y1, x3, x4, y2, cor="#ffffff", o=0.16):
    """Luz entrando: um polígono claro, sem degradê."""
    return op(o, fo(f"M{n(x1)} {n(y1)} H{n(x2)} L{n(x4)} {n(y2)} H{n(x3)} Z", cor))

def teia(x, y, e, cor, vira=1):
    s = "".join(li(f"M0 0 L{n(math.cos(a) * 90)} {n(math.sin(a) * 90)}", cor, 2.4) for a in [0.08, 0.45, 0.8, 1.15, 1.5]) + "".join(li(f"M{n(r)} {n(r * 0.08)} Q{n(r * 0.74)} {n(r * 0.62)} {n(r * 0.07)} {n(r)}", cor, 2.4) for r in [30, 52, 74])
    return g(f"translate({n(x)} {n(y)}) scale({n(e * vira)} {n(e)})", op(0.6, s))

def fogao(x, y, e, p, panela=True):
    t = p["tinta"]; s = re_(-60, -110, 120, 108, 6, "#ffffff", t, 6) + re_(-42, -64, 84, 44, 4, t) + re_(-32, -56, 64, 28, 3, p["cor2"]) + li("M-22 -42 q6 -12 12 0 t12 0 t12 0", "#fff3c4", 4)
    s += fo("M-40 -110 V-148 H40 V-110 Z", p["cor1"], t, 6) + li("M-52 -144 H52", t, 7) + re_(-12, -330, 24, 184, 2, "#c6d2ea", t, 5) + ci(-36, -90, 5, t) + ci(-18, -90, 5, t) + ci(36, -90, 5, t)
    if panela: s += re_(-28, -176, 56, 30, 6, "#8fa0c6", t, 5) + li("M-34 -168 h-10 M34 -168 h10", t, 6) + li("M-10 -186 q8 -12 0 -24 q-8 -12 0 -24 M12 -190 q8 -12 0 -24", "#ffffff", 5)
    return em(x, y, s, e)

def prato(x, y, e, t, fumaca=True):
    s = el(0, 0, 34, 11, "#ffffff", t, 4) + el(0, -2, 22, 6, "#ffcf57", t, 3)
    if fumaca: s += li("M-6 -14 q6 -8 0 -16 q-6 -8 0 -16 M8 -16 q6 -8 0 -16", "#ffffff", 4)
    return em(x, y, s, e)

def mesa_cozinha(x, y, w, p, tw=6.0):
    t = p["tinta"]; s = op(0.18, el(x, y + 8, w * 0.56, 14, t)) + li(f"M{n(x - w * 0.4)} {n(y - 60)} V{n(y)} M{n(x + w * 0.4)} {n(y - 60)} V{n(y)}", t, 14) + li(f"M{n(x - w * 0.4)} {n(y - 58)} V{n(y - 4)} M{n(x + w * 0.4)} {n(y - 58)} V{n(y - 4)}", "#c08a3a", 6)
    return s + el(x, y - 66, w / 2, 30, "#e9dcc0", t, tw) + el(x, y - 74, w / 2, 30, "#ffffff", t, tw) + op(0.5, li(f"M{n(x - w * 0.36)} {n(y - 72)} q{n(w * 0.36)} 22 {n(w * 0.72)} 0", p["cor1"], 3.4, 'stroke-dasharray="2 9"'))

def poltrona(x, y, e, p):
    t = p["tinta"]; s = op(0.18, el(0, 2, 90, 16, t)) + fora("M-62 -10 V-150 Q-62 -186 0 -186 Q62 -186 62 -150 V-10 Z", p["cor1"], t, 6, 4, 4) + re_(-84, -104, 38, 100, 16, p["cor1"], t, 6) + re_(46, -104, 38, 100, 16, p["cor1"], t, 6) + re_(-46, -82, 92, 56, 12, "#ffffff", t, 5)
    s += recorte("M-62 -10 V-150 Q-62 -186 0 -186 Q62 -186 62 -150 V-10 Z", pontos(retangulo(10, -190, 60, 110), escuro(p["cor1"], 0.25), 9, 2.2)) + ci(-22, -140, 4, t) + ci(22, -140, 4, t) + ci(0, -116, 4, t)
    return em(x, y, s, e)

def cortina(x, y, w, h, cor, t, lado=1):
    d = f"M{n(x)} {n(y)} h{n(w)} q{n(-w * 0.2 * lado)} {n(h * 0.5)} {n(w * 0.1 * lado)} {n(h)} l{n(-w * 0.25)} {n(-10)} l{n(-w * 0.25)} {n(10)} l{n(-w * 0.25)} {n(-10)} l{n(-w * 0.35)} {n(10)} Z"
    return fo(d, cor, t, 5) + recorte(d, "".join(li(f"M{n(x + w * k)} {n(y)} v{n(h)}", escuro(cor, 0.2), 4) for k in [0.25, 0.5, 0.75]))

def prateleira(x, y, w, p, potes=5):
    t = p["tinta"]; s = re_(x, y, w, 12, 3, "#c08a3a", t, 5) + li(f"M{n(x + 18)} {n(y + 12)} l-8 22 M{n(x + w - 18)} {n(y + 12)} l8 22", t, 5)
    for i in range(potes):
        X = x + 26 + i * (w - 52) / max(1, potes - 1); c = [p["cor1"], p["cor3"], "#ffffff", p["cor2"]][i % 4]; h = [44, 34, 52, 30][i % 4]
        s += re_(X - 15, y - h, 30, h, 6, c, t, 4.5) + re_(X - 17, y - h - 8, 34, 10, 3, "#c08a3a", t, 4) + re_(X - 9, y - h * 0.62, 18, 12, 1, "#fffdf2", t, 2.6)
    return s

def lustre(x, comprimento, p, e=1.0):
    t = p["tinta"]; y = TELA[1] + comprimento
    s = li(f"M{n(x)} {n(TELA[1])} V{n(y - 36 * e)}", t, 5) + op(0.22, ci(x, y, 120 * e, "#fff3c4")) + op(0.3, ci(x, y, 76 * e, "#fff3c4"))
    return s + fo(f"M{n(x - 50 * e)} {n(y)} Q{n(x - 44 * e)} {n(y - 44 * e)} {n(x)} {n(y - 46 * e)} Q{n(x + 44 * e)} {n(y - 44 * e)} {n(x + 50 * e)} {n(y)} Z", p["cor1"], t, 6) + el(x, y + 2, 22 * e, 10 * e, "#fff3c4", t, 4.5)

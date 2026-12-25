"""Prólogo: a Vila da Unidade."""
import random
from quadros import *
from pecas import *

def _vila(p, placas=True):
    t = p["tinta"]; r = random.Random(11); H = 356.0
    ceu = tudo(p["cor3"]) + sinais_no_ceu("#ffffff", 3)
    sol = (905, 262)
    ceu += ci(*sol, 250, claro(p["cor3"], 0.12)) + ci(*sol, 186, claro(p["cor3"], 0.26)) + ci(*sol, 122, p["cor2"]) + ci(sol[0] - 14, sol[1] - 14, 84, claro(p["cor2"], 0.4))
    ceu += nuvem(330, 120, 1.5, "#ffffff", claro(p["cor3"], 0.45)) + nuvem(760, 70, 0.9, "#ffffff", claro(p["cor3"], 0.45)) + nuvem(1210, 170, 1.2, "#ffffff", claro(p["cor3"], 0.45)) + nuvem(40, 230, 0.8, claro(p["cor3"], 0.6))
    a = escuro(p["cor3"], 0.1); b = escuro(p["cor3"], 0.24)
    longe = "".join(morro(x, H + 30, rx, ry, a) for x, rx, ry in [(60, 380, 170), (520, 300, 120), (900, 420, 190), (1330, 330, 150)])
    for i in range(11):
        x = -40 + i * 132 + r.uniform(-20, 20)
        longe += casinha(x, H + 34, r.uniform(84, 120), r.uniform(46, 70), b) if i % 3 else copa(x + 40, H + 34, r.uniform(0.9, 1.4), b)
    longe += re_(TELA[0], H + 24, TELA[2], 40, 0, b)
    # o chão do caderno, a rua, as casas em fila
    meio = re_(TELA[0], H + 30, TELA[2], TELA[3], 0, p["chao"]) + caderno(H + 30, p["grade"])
    rua = f"M{n(TELA[0])} 522 Q300 496 640 516 T{n(TELA[0] + TELA[2])} 500 V590 Q960 612 640 598 T{n(TELA[0])} 612 Z"
    meio += fo(rua, p["caminho"], t, 5) + recorte(rua, pontos(retangulo(TELA[0], 568, TELA[2], 80), escuro(p["caminho"], 0.12), 11, 2.4))
    for x, y in [(380, 552), (700, 566), (1010, 546), (530, 536), (1180, 570)]: meio += li(f"M{x} {y} h10 M{x + 22} {y - 8} h6", escuro(p["caminho"], 0.3), 4)
    cores = [p["cor1"], p["cor2"], p["cor3"], p["cor1"], p["cor2"]]
    for i in range(5):
        x = 236 + i * 262; meio += casa(x, 484 - (i % 2) * 6, 216, 250 + (i * 37 % 3) * 16, cores[i], p, [0.3, 0.5, 0.7, 0.5, 0.3][i], placa=str([1, 4, 5, 6, 7][i]) if placas else "")
        meio += poste(x + 238, 500, 1.25, p)
    meio += cerca(470, 1380, 664, p)
    # à esquerda da primeira casa não tem nada: o papel acaba
    pts = rasgo(150, TELA[1] - 4, TELA[1] + TELA[3] + 4, r, 30)
    borda = f"M{n(TELA[0] - 4)} {n(TELA[1] - 4)} " + " ".join(f"L{n(x)} {n(y)}" for x, y in pts) + f" L{n(TELA[0] - 4)} {n(TELA[1] + TELA[3] + 4)} Z"
    meio += g("translate(9 5)", op(0.22, fo(borda, t))) + fo(borda, "#ffffff") + li(" ".join(("M" if i == 0 else "L") + f"{n(x)} {n(y)}" for i, (x, y) in enumerate(pts)), t, 5)
    meio += em(214, 500, li("M0 0 V-58", t, 11) + li("M0 -4 V-56", "#c08a3a", 4.4) + fora("M34 -92 H-30 L-46 -76 L-30 -60 H34 Z", "#fffdf2", t, 5, 3, 3), 1.0, -5)
    # primeiro plano
    frente = arvore(1322, 744, 4.5, p["arvores"][0], t, 0, 7) + arvore(1120, 762, 2.3, p["arvores"][2], t, 3, 6)
    frente += em(318, 770, li("M0 0 V-150", t, 14) + li("M0 -4 V-146", "#c08a3a", 5.6), 1.0, 3) + cartaz_oito(312, 690, 1.5, t, 4)
    for i in range(16):
        x = TELA[0] + 40 + i * 92 + r.uniform(-24, 24)
        frente += tufo(x, 760 + r.uniform(-8, 6), r.uniform(1.4, 2.4), p["mato"], t) if i % 3 else flor(x, 756, r.uniform(1.5, 2.1), [p["cor1"], p["cor2"]][i % 2], t)
    return [ceu, longe, meio, frente]

def _espelho(camadas):
    """A mesma pintura vista do Avesso: tudo do lado errado, até o que está escrito."""
    return [g("translate(1280 0) scale(-1 1)", c) for c in camadas]

def vilaManha():
    """A primeira casa à direita do nada, na manhã da Contagem."""
    return _vila(PALETAS["vila"])

def avessoVista():
    """A Vila do Avesso: você conhece cada telhado, e estão todos do lado errado."""
    return _espelho(_vila(PALETAS["avesso"], False))

def mesaSoma():
    """A escola velha, depois da soma: do outro lado da mesa não tem ninguém."""
    return _escola(PALETAS["pomar_dentro"])

def escolaAvesso():
    """A escola do Avesso, onde a Una volta a falar. A mesma sala, do outro lado."""
    return _espelho(_escola(PALETAS["avesso_dentro"]))

def _escola(p):
    t = p["tinta"]; R = 340.0
    fundo = parede(p["parede"], R, t, 20, 84)
    fundo += lousa(178, 44, 470, 190, t, ["1×1=1", "2×1=2", "3×1="], alt=38)
    fundo += em(303, 196, ci(0, 0, 5.5, t) + li("M0 0 L-15 -9 M0 0 L13 -13 M0 0 L17 6 M0 0 L-7 14", t, 2.2))    # o buraco de bala no igual
    fundo += janela(880, 50, 250, 184, p, "#fff0b8", True) + teia(TELA[0], TELA[1], 1.5, "#e4f3ee") + teia(TELA[0] + TELA[2], TELA[1], 1.2, "#e4f3ee", -1)
    fundo += fo("M720 100 l22 -8 l12 18 l-16 22 l-20 -10 Z", escuro(p["parede"], 0.16)) + li("M754 110 l26 14 l-6 26 M736 122 l-10 30", t, 2.8)
    chao = piso(R + 2, p["chao"], p["mato"], 8)
    chao += feixe(890, 1120, R + 2, 520, 1000, 800, "#fff0b8", 0.34) + "".join(feixe(890 + i * 50, 898 + i * 50, R + 2, 520 + i * 104, 540 + i * 104, 800, p["chao"], 0.9) for i in range(1, 5))
    chao += carteira(236, 452, 1.25, p) + carteira(110, 384, 0.95, p) + carteira(1180, 420, 1.1, p, -1) + carteira(1050, 376, 0.9, p, -1)
    chao += em(1130, 470, li("M-30 0 L30 -8", t, 12) + li("M-30 0 L30 -8", "#c08a3a", 5) + re_(-64, -4, 40, 12, 3, p["cor2"], t, 5), 1.0, 14)    # uma cadeira caída
    mesa = mesa_de_conta(640, 436, p)
    frente = fo(f"M{n(TELA[0])} 800 V600 Q-10 590 60 640 L120 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} 800 V560 L1290 548 L1250 640 L1230 800 Z", t) + fo("M1180 800 l10 -90 h60 l-6 90 Z", t)
    return [fundo, chao, mesa, frente]

def abracoVo():
    """A cozinha da Vó Nove. A panela no chão, e ninguém olha para a panela."""
    p = PALETAS["vila_dentro"]; t = p["tinta"]; R = 352.0
    fundo = parede(p["parede"], R, t, 16, 96, claro(p["parede"], 0.3))
    for i in range(9):
        for k in range(3): fundo += op(0.4, em(TELA[0] + 60 + i * 160 + (k % 2) * 80, 30 + k * 80, fo("M0 -12 L9 0 L0 12 L-9 0 Z", claro(p["parede"], 0.4))))
    fundo += janela(120, 70, 220, 160, p) + cortina(92, 50, 110, 200, p["cor3"], t, 1) + cortina(368, 50, -110, 200, p["cor3"], t, -1) + li("M86 48 H374", t, 9)
    fundo += prateleira(440, 150, 260, p, 5) + fogao(850, R - 6, 0.95, p, False)
    fundo += em(770, 96, ci(0, 0, 40, "#fffdf2", t, 6) + li("M0 0 V-25 M0 0 L16 8", t, 5) + ci(0, 0, 4, t) + "".join(ci(math.cos(i * math.tau / 9) * 31, math.sin(i * math.tau / 9) * 31, 2.6, t) for i in range(9)))    # relógio de nove horas
    # a gaveta que dá prisão perpétua, aberta
    X = 965.0
    fundo += re_(X, R - 150, 150, 146, 4, "#c08a3a", t, 6) + li(f"M{n(X)} {n(R - 100)} H{n(X + 150)} M{n(X)} {n(R - 50)} H{n(X + 150)}", t, 5) + ci(X + 75, R - 124, 5, t) + ci(X + 75, R - 26, 5, t) + fora(retangulo(X - 12, R - 92, 174, 36), "#d99a55", t, 6, 3, 3) + re_(X + 2, R - 108, 18, 22, 3, p["cor3"], t, 4) + re_(X + 30, R - 100, 34, 12, 1, "#fffdf2", t, 3.4)
    chao = piso(R + 2, p["chao"], p["grade"], 8)
    chao += el(650, 470, 320, 60, p["cor1"], t, 6) + el(650, 470, 282, 46, claro(p["cor1"], 0.25)) + op(0.6, li("M378 470 A272 42 0 0 1 922 470", "#ffffff", 4, 'stroke-dasharray="3 14"'))
    chao += mesa_cozinha(236, 476, 280, p) + prato(166, 396, 1.0, t) + prato(248, 408, 1.0, t) + prato(316, 394, 1.0, t, False)
    chao += poltrona(1196, 478, 0.95, p)
    # a panela caída e a sopa de letrinhas
    panela = op(0.9, fo("M-150 26 Q-120 -6 -40 6 Q20 -14 70 10 Q130 14 120 40 Q40 58 -60 50 Q-140 52 -150 26 Z", "#ffcf57", t, 5)) + g("translate(96 6) rotate(-74)", re_(-34, -34, 68, 56, 10, "#8fa0c6", t, 6) + el(0, -34, 34, 11, "#5a6a8e", t, 5) + li("M-40 -18 h-14 M40 -18 h14", t, 7))
    panela += "".join(em(x, y, li(d, t, 4), 1.0, a) for x, y, d, a in [(-96, 28, "M-6 8 V-8 H2 Q8 -8 8 -2 Q8 3 2 3 H-6", -12), (-52, 34, "M-6 -8 V3 Q-6 8 0 8 Q6 8 6 3 V-8", 8), (-8, 26, "M-7 -8 H7 M0 -8 V8", -6)])
    frente_chao = em(930, 478, panela, 0.95)
    frente = lustre(560, 92, p, 1.1) + fo(f"M{n(TELA[0])} {n(TELA[1])} h70 V800 h-70 Z", t) + fo(f"M{n(TELA[0] + 70)} {n(TELA[1])} h26 V800 h-26 Z", "#c08a3a", t, 6)
    return [fundo, chao, frente_chao, frente]

def ponteOito():
    """A ponte na saída da Vila. Do outro lado, a estrada, a placa e o resto do mundo."""
    p = PALETAS["vila"]; t = p["tinta"]; r = random.Random(8); H = 356.0
    ceu = tudo(p["cor3"]) + sinais_no_ceu("#ffffff", 5) + nuvem(240, 110, 1.3, "#ffffff", claro(p["cor3"], 0.45)) + nuvem(900, 70, 1.6, "#ffffff", claro(p["cor3"], 0.45)) + nuvem(1240, 190, 0.9, claro(p["cor3"], 0.6))
    a = escuro(p["cor3"], 0.1); b = escuro(p["cor3"], 0.22)
    longe = "".join(morro(x, H + 30, rx, ry, a) for x, rx, ry in [(120, 420, 150), (640, 360, 110), (1150, 460, 200)])
    # lá longe, torta e cor-de-rosa: Desparelha
    for i in range(7): longe += em(980 + i * 34, H - 96 + abs(3 - i) * 9, fo("M0 0 V-22 L11 -38 L22 -22 V0 Z", mistura("#ff4b8b", a, 0.55)), 1.0, [-8, 6, -4, 9, -6, 5, -9][i])
    longe += li(f"M900 {n(H + 20)} Q960 {n(H - 30)} 1010 {n(H - 60)} T1080 {n(H - 96)}", claro(a, 0.3), 6, 'stroke-dasharray="14 10"')
    longe += "".join(copa(x, H + 34, e, b) for x, e in [(60, 1.5), (190, 1.0), (430, 1.3), (760, 1.1), (1290, 1.6)]) + re_(TELA[0], H + 24, TELA[2], 40, 0, b)
    # as duas margens, e o rio entre elas
    meio = re_(TELA[0], H + 30, TELA[2], TELA[3], 0, p["agua"])
    for i in range(9): meio += li(f"M{n(300 + r.uniform(0, 620))} {n(410 + i * 44 + r.uniform(-8, 8))} q24 -8 48 0 t48 0", claro(p["agua"], 0.4), 4.4)
    for lado, x1, x2 in [(-1, TELA[0], 300.0), (1, 980.0, TELA[0] + TELA[2])]:
        margem = f"M{n(x1)} {n(H + 30)} H{n(x2)} Q{n(x2 - lado * 30)} 520 {n(x2 - lado * 80)} 800 H{n(x1)} Z" if lado < 0 else f"M{n(x1)} {n(H + 30)} H{n(x2)} V800 H{n(x1 + 80)} Q{n(x1 + 30)} 520 {n(x1)} {n(H + 30)} Z"
        meio += fo(margem, p["chao"], t, 5) + recorte(margem, caderno(H + 30, p["grade"]))
    meio += casa(-60, 448, 230, 260, p["cor1"], p, 0.6, placa="8") + poste(210, 452, 1.3, p)
    # a placa das léguas, com o recado a faca
    meio += em(1140, 452, li("M0 0 V-190", t, 13) + li("M0 -4 V-186", "#c08a3a", 5) + "".join(g(f"translate(0 {y}) rotate({a_})", fora("M-74 -18 H60 L78 0 L60 18 H-74 Z", "#fffdf2", t, 5, 3, 3) + li("M-60 -4 H40 M-60 7 H10", t, 3.4)) for y, a_ in [(-170, -4), (-124, 3), (-78, -2)]) + li("M-50 -70 l16 6 l14 -5 l16 6", "#e8213a", 3))
    meio += arvore(1290, 450, 2.2, p["arvores"][0], t, 1) + flor(1030, 470, 1.6, p["cor1"], t) + tufo(1210, 480, 1.8, p["mato"], t)
    # a ponte: o guarda-corpo de trás, o tabuleiro
    arco = lambda y: f"M250 {y + 16} Q640 {y - 34} 1030 {y + 16}"
    ponte = li(arco(400), t, 11) + li(arco(400), "#c08a3a", 4.4) + "".join(li(f"M{x} {n(400 + 16 - 50 * (1 - ((x - 640) / 390) ** 2))} v54", t, 9) for x in range(290, 1000, 70))
    tab = "M240 470 Q640 418 1040 470 V500 Q640 448 240 500 Z"
    ponte += fora(tab, "#d99a55", t, 6, 4, 4) + recorte(tab, "".join(li(f"M{x} 400 v120", t, 3.4) for x in range(260, 1040, 44)))
    ponte += fo("M240 500 Q640 448 1040 500 V530 Q640 486 240 530 Z", "#9a6a34", t, 5)
    for x in (300, 980): ponte += li(f"M{x} 520 V800", t, 26) + li(f"M{x} 522 V800", "#9a6a34", 15)
    # o guarda-corpo da frente passa por cima de quem está na ponte
    frente_ponte = li(arco(470), t, 12) + li(arco(470), "#c08a3a", 5) + "".join(li(f"M{x} {n(470 + 16 - 50 * (1 - ((x - 640) / 390) ** 2))} v40", t, 9) for x in range(270, 1020, 70))
    frente = arvore(-20, 770, 4.4, p["arvores"][2], t, 2, 7) + "".join(tufo(TELA[0] + 40 + i * 92, 776 + r.uniform(-6, 6), r.uniform(1.6, 2.4), p["mato"], t) for i in range(4)) + "".join(tufo(1060 + i * 92, 776 + r.uniform(-6, 6), r.uniform(1.6, 2.4), p["mato"], t) for i in range(4))
    return [ceu, longe, meio, ponte, frente_ponte, frente]

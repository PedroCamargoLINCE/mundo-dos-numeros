"""Histórias de lado: a carta para “Um”, a cartomante, o jantar dos amigos, a cortina amarela e o bolo de fubá."""
import math, random
from quadros import *
from pecas import *

MADEIRA = "#c08a3a"; PAPEL = "#fffdf2"; AZUL = "#2a3a8c"

def _letra(x, y, w, r, cor=AZUL, tw=3.6):
    """Uma linha de letra de mão: não dá para ler, dá para reconhecer."""
    return li(f"M{n(x)} {n(y)} " + " ".join(f"q{n(r.uniform(5, 9))} {n(r.uniform(-9, -4))} {n(r.uniform(10, 16))} 0 t{n(r.uniform(8, 14))} 0" for _ in range(max(1, int(w / 26)))), cor, tw)

def _tampo(cor, t, r, veios=16):
    """Tampo de mesa visto de cima: tábuas deitadas, veio e um ou outro nó."""
    s = tudo(cor)
    for i in range(7):
        y = TELA[1] + i * TELA[3] / 6
        s += li(f"M{n(TELA[0])} {n(y)} H{n(TELA[0] + TELA[2])}", escuro(cor, 0.3), 5)
    for _ in range(veios):
        x = r.uniform(TELA[0], TELA[0] + TELA[2] - 300); y = r.uniform(TELA[1], TELA[1] + TELA[3]); w = r.uniform(140, 420)
        s += op(0.5, li(f"M{n(x)} {n(y)} q{n(w / 2)} {n(r.uniform(-14, 14))} {n(w)} 0", escuro(cor, 0.16), 4))
    for x, y in [(150, 120), (1110, 420), (860, 640)]:
        s += op(0.6, el(x, y, 22, 12, escuro(cor, 0.22)) + el(x, y, 34, 20, "none", escuro(cor, 0.16), 3.4))
    return s

def cartaUm():
    """A carta para “Um”, aberta numa mesa. Sem assinatura: no pé da folha, a marca redonda de um copo."""
    p = PALETAS["vila_dentro"]; t = p["tinta"]; r = random.Random(41)
    mesa = _tampo("#d99a55", t, r)
    # a luz da janela atravessa a mesa, e a sombra do caixilho vai junto
    mesa += op(0.16, fo("M180 -60 L760 -60 L1120 800 L420 800 Z", "#fff3c4")) + op(0.1, li("M470 -60 L770 800 M-20 250 L1400 190", t, 18))
    # o envelope: aberto onze vezes e fechado onze vezes
    env = g("translate(8 10)", op(0.28, re_(-170, -110, 340, 220, 6, t))) + re_(-170, -110, 340, 220, 6, "#f3e3c0", t, 6)
    env += fo("M-170 -110 L0 30 L170 -110 Z", "#f8ecd0", t, 5) + li("M-170 110 L-40 -4 M170 110 L40 -4", escuro("#f3e3c0", 0.2), 4)
    for k in range(11): env += op(0.5, li(f"M{n(-150 + k * 5)} {n(-106 + k * 1.2)} l{n(150 - k * 5)} {n(124 - k * 2)}", escuro("#f3e3c0", 0.26), 1.6))   # as onze dobras da aba
    # escrito “Um”, e mais nada: sem rua, sem remetente
    env += li("M-70 44 v26 q0 16 16 16 t16 -16 v-26 M-22 86 v-26 q10 -12 20 0 v26 m0 -26 q10 -12 20 0 v26", AZUL, 5)
    env += op(0.5, li("M-80 100 H40", escuro("#f3e3c0", 0.3), 3))
    envelope = em(1010, 190, env, 0.92, 14)
    # a folha: dobrada em três, a letra de alguém que escreveu devagar
    f = g("translate(10 14)", op(0.3, re_(-190, -250, 380, 500, 4, t))) + re_(-190, -250, 380, 500, 4, PAPEL, t, 6)
    f += op(0.5, li("M-190 -84 H190 M-190 84 H190", escuro(PAPEL, 0.16), 3)) + op(0.5, fo("M-190 -84 H190 V-74 H-190 Z", escuro(PAPEL, 0.05)))
    f += li("M-150 -196 v20 q0 13 13 13 t13 -13 v-20 M-112 -164 v-20 q8 -10 16 0 v20 m0 -20 q8 -10 16 0 v20 M-70 -160 q4 8 -4 14", AZUL, 4)    # “Um,”
    for k, w in enumerate([300, 250, 0, 310, 290, 120, 0, 200]):
        if w: f += _letra(-150, -122 + k * 34, w, r)
    # a marca do copo, onde a assinatura ficaria
    f += op(0.5, ci(96, 176, 44, "none", "#c9a06a", 7)) + op(0.3, ci(96, 176, 37, "none", "#c9a06a", 2.6)) + op(0.5, li("M56 196 q-10 -22 2 -44", PAPEL, 8))
    folha = em(560, 232, f, 0.92, -6)
    # um canto dobrado para cima faz sombra própria
    canto = em(560, 232, g("rotate(-6) scale(0.92)", fo("M190 250 L140 250 L190 200 Z", escuro(PAPEL, 0.1), t, 4)))
    frente = fo(f"M{n(TELA[0])} 800 V620 Q120 600 210 700 L240 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} {n(TELA[1])} V70 Q1300 40 1250 {n(TELA[1])} Z", t)
    return [mesa, envelope, folha + canto, frente]

def _carta_num(x, y, s, cor, t, gira=0.0, e=1.0, costas=False):
    c = g("translate(4 5)", op(0.25, re_(-26, -38, 52, 76, 6, t))) + re_(-26, -38, 52, 76, 6, PAPEL if not costas else cor, t, 4)
    if costas: c += re_(-18, -30, 36, 60, 3, "none", PAPEL, 2.6) + ci(0, 0, 8, PAPEL)
    else: c += glifo(s, -len(s) * 11, -22, 40, cor, 5)
    return em(x, y, c, e, gira)

def madame():
    """Beira de estrada, perto do portão de Parelha. Um caixote, um baralho sem figura: só número."""
    p = PALETAS["parelha"]; t = p["tinta"]; r = random.Random(36); H = 350.0
    ceu = tudo("#d9ecff") + sinais_no_ceu(claro(p["cor3"], 0.55), 36, 14, 250.0)
    ceu += nuvem(240, 110, 1.3) + nuvem(980, 70, 1.0) + nuvem(1180, 190, 0.8)
    ceu += morro(300, H + 10, 520, 150, mistura(p["mato"], "#d9ecff", 0.45)) + morro(1060, H + 10, 460, 110, mistura(p["mato"], "#d9ecff", 0.3))
    # lá longe, o portão de Parelha: duas torres iguais
    for x in (880, 1010):
        ceu += re_(x, 180, 60, H - 176, 3, p["parede"], t, 5) + fo(f"M{x - 8} 180 h76 l-38 -50 Z", p["cor1"], t, 5) + re_(x + 20, 220, 20, 30, 10, t)
    ceu += fo(f"M940 {n(H)} v-80 q35 -40 70 0 v80 Z", mistura(p["parede"], t, 0.25), t, 5) + re_(948, 262, 54, 22, 3, PAPEL, t, 3.4) + glifo("2", 968, 264, 18, t, 2.6)
    chao = re_(TELA[0], H, TELA[2], 520, 0, p["chao"]) + li(f"M{n(TELA[0])} {n(H)} H{n(TELA[0] + TELA[2])}", t, 5)
    chao += fo(f"M900 {n(H)} H1010 L1500 800 H-200 Z", p["caminho"]) + op(0.5, li(f"M900 {n(H)} L-200 800 M1010 {n(H)} L1500 800", t, 5))
    for i in range(26):
        x = r.uniform(TELA[0], TELA[0] + TELA[2]); y = r.uniform(H + 14, 700)
        chao += op(0.6, li(f"M{n(x)} {n(y)} h{n(r.uniform(14, 40))}", p["grade"], 4))
    chao += arvore(40, 424, 1.5, p["arvores"][0], t) + arvore(1210, 392, 1.1, p["arvores"][1], t, 1)
    # a tabuleta: um olho, e dentro do olho um sinal de igual
    chao += em(1090, 470, op(0.2, el(0, 4, 36, 8, t)) + li("M0 0 V-170", t, 10) + li("M0 -2 V-168", MADEIRA, 4) + fora("M-70 -230 H70 V-150 H-70 Z", PAPEL, t, 5, 4, 4)
               + fo("M-44 -190 Q0 -224 44 -190 Q0 -156 -44 -190 Z", "#ffffff", t, 4) + ci(0, -190, 15, p["cor3"], t, 3.4) + li("M-7 -194 H7 M-7 -186 H7", PAPEL, 2.6))
    # o caixote dela, e o pano com o baralho aberto
    chao += em(860, 470, op(0.2, el(0, 6, 80, 12, t)) + fora("M-62 0 V-70 H62 V0 Z", MADEIRA, t, 6, 4, 4) + li("M-62 -46 H62 M-62 -22 H62 M-30 -70 V0 M30 -70 V0", t, 3.4))
    pano = fora("M-260 0 L-200 -96 H200 L260 0 Z", p["cor1"], t, 6, 4, 4) + op(0.6, li("M-232 -12 L-186 -84 H186 L232 -12 Z", p["cor2"], 3.4, 'stroke-dasharray="3 10"'))
    chao += em(540, 508, pano)
    for i, (s, c) in enumerate([("1", p["cor1"]), ("4", p["cor3"]), ("9", p["cor1"]), ("16", p["cor3"]), ("25", p["cor1"])]):
        chao += _carta_num(380 + i * 72, 458 + abs(i - 2) * 5, s, c, t, (i - 2) * 8, 1.05)
    chao += _carta_num(730, 440, "", p["cor3"], t, 16, 1.0, True)       # a próxima, ainda virada
    chao += tufo(110, 500, 1.2, p["mato"], t) + tufo(1010, 510, 1.0, p["mato"], t) + flor(300, 380, 1.0, p["cor2"], t) + flor(960, 500, 0.9, p["cor1"], t)
    # o vento levou uma carta
    chao += _carta_num(560, 250, "36", p["cor2"], t, -28, 0.7)
    frente = fo(f"M{n(TELA[0])} 800 V600 q60 -50 100 30 q40 -70 90 20 q30 -40 60 40 L270 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} 800 V640 q-50 -40 -90 20 q-40 -50 -80 30 L1140 800 Z", t)
    return [ceu, chao, frente]

def _cadeira_costas(x, y, e, t, cor=MADEIRA):
    return em(x, y, op(0.2, el(0, 6, 60, 10, t)) + li("M-40 0 V-150 M40 0 V-150", t, 11) + li("M-40 -2 V-148 M40 -2 V-148", cor, 4.4) + fora("M-50 -160 H50 V-96 H-50 Z", cor, t, 5, 3, 3) + li("M-24 -150 V-104 M0 -150 V-104 M24 -150 V-104", t, 3.4), e)

def amigosJantar():
    """A casa de placa FAMÍLIA. Uma mesa, dois pratos sujos, e os dois que somando dão um no outro."""
    p = PALETAS["parelha_dentro"]; t = p["tinta"]; R = 350.0
    fundo = parede(p["parede"], R, t, 18, 100, mistura(p["parede"], t, 0.2))
    for i in range(11):
        for k in range(2): fundo += op(0.4, glifo("+", TELA[0] + 30 + i * 132 + k * 66, 50 + k * 90, 34, claro(p["parede"], 0.4), 5))
    # a janela: é noite de jantar, e Parelha acende de duas em duas
    fundo += janela(140, 80, 200, 170, p, "#31245f") + "".join(ci(170 + i * 46, 130 + (i % 2) * 54, 7, "#ffd76a") + ci(184 + i * 46, 130 + (i % 2) * 54, 7, "#ffd76a") for i in range(4))
    fundo += cortina(128, 66, 70, 190, p["cor1"], t, 1) + cortina(282, 66, 70, 190, p["cor1"], t, -1)
    # os dois cabides, as duas campainhas
    fundo += re_(900, 110, 240, 14, 4, MADEIRA, t, 5) + "".join(li(f"M{960 + i * 120} 124 v16 q0 12 12 12", t, 5) for i in range(2))
    fundo += fo("M952 150 q-34 70 -22 150 h70 q10 -80 -22 -150 Z", p["cor3"], t, 5) + fo("M1072 150 q-30 60 -20 130 h64 q10 -70 -20 -130 Z", p["cor2"], t, 5)
    # o retrato dos dois, tirado no cartório
    fundo += fora(retangulo(560, 70, 170, 120), MADEIRA, t, 5, 4, 4) + re_(572, 82, 146, 96, 2, PAPEL, t, 3.4) + glifo("220", 584, 104, 34, p["cor2"], 4) + glifo("284", 650, 124, 34, p["cor3"], 4)
    fundo += lustre(640, 40, p, 1.1)
    chao = piso(R + 2, p["chao"], p["grade"], 8)
    chao += el(640, 486, 430, 60, mistura(p["cor1"], p["chao"], 0.55), t, 5) + el(640, 486, 380, 46, "none", p["caminho"], 4)
    # a mesa posta: a toalha desce na frente e esconde as pernas dos dois
    m = op(0.2, el(0, 14, 330, 26, t)) + li("M-250 0 V-40 M250 0 V-40", t, 16) + li("M-250 -2 V-38 M250 -2 V-38", MADEIRA, 7)
    m += fora("M-300 -30 V-112 Q0 -132 300 -112 V-30 Q250 -8 200 -30 Q150 -8 100 -30 Q50 -8 0 -30 Q-50 -8 -100 -30 Q-150 -8 -200 -30 Q-250 -8 -300 -30 Z", PAPEL, t, 6, 4, 4)
    m += el(0, -116, 300, 26, PAPEL, t, 6) + op(0.5, el(0, -116, 270, 19, "none", p["cor1"], 3, ) )
    # dois pratos sujos: ervilha só de um lado, molho na borda
    for lado in (-1, 1):
        m += el(lado * 150, -116, 62, 13, "#ffffff", t, 4) + el(lado * 150, -117, 42, 8, "none", escuro("#ffffff", 0.12), 2.6)
        m += op(0.8, fo(f"M{lado * 150 - 30} -116 q14 -7 30 -2 q-12 8 -30 2 Z", p["cor2"]))
        m += "".join(ci(lado * 150 + lado * (8 + k * 9), -118 + (k % 2) * 4, 3.6, "#5fb85a", t, 1.6) for k in range(4))
        m += li(f"M{lado * 150 + lado * 74} -124 l{lado * 40} 10", t, 4) + em(lado * 240, -122, re_(-9, -40, 18, 40, 3, "#d9f2ff", t, 3.4) + re_(-9, -14, 18, 14, 3, p["cor1"], t, 3.4))
    # no meio, o guardanapo com a conta, e a travessa vazia
    m += em(0, -120, g("rotate(-8)", fora("M-44 -12 H44 V14 H-44 Z", PAPEL, t, 3.4, 2, 2) + li("M-34 -4 h10 m6 0 h8 m6 0 h12 m6 0 h8 M-34 6 h14 m6 0 h20", AZUL, 2.6)))
    mesa = em(640, 492, m)
    frente = fo(f"M{n(TELA[0])} 800 V600 Q60 570 130 660 L170 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} 800 V630 L1270 606 L1220 800 Z", t) + fo(f"M{n(TELA[0])} {n(TELA[1])} h46 V800 h-46 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} {n(TELA[1])} h-46 V800 h46 Z", t)
    return [fundo + chao, mesa, frente]

def cortinaAmarela():
    """O Crivo de manhã. Ele parado no lote vazio; lá em cima a janela abriu inteira e o vento levou a cortina para o lado dele."""
    p = PALETAS["crivo"]; t = p["tinta"]; r = random.Random(166); H = 356.0
    ceu = tudo("#ffe9c9") + op(0.5, re_(TELA[0], TELA[1], TELA[2], 190, 0, "#ffd9a8")) + ci(250, 150, 70, "#fff3c4") + op(0.3, ci(250, 150, 110, "#fff3c4"))
    ceu += nuvem(560, 90, 1.1, "#fff8ec") + nuvem(60, 250, 0.8, "#fff8ec")
    # os telhados do Crivo, lá atrás, e os varais entre eles
    x = TELA[0]
    while x < 760:
        w = r.uniform(90, 150); h = r.uniform(80, 170); c = mistura(p["parede"], "#ffe9c9", r.uniform(0.45, 0.65))
        ceu += re_(x, H - h, w, h + 6, 2, c, t, 4) + fo(f"M{n(x - 6)} {n(H - h)} h{n(w + 12)} l-{n(w / 2 + 6)} -{n(r.uniform(26, 44))} Z", mistura(p["cor1"], "#ffe9c9", 0.4), t, 4) + re_(x + w * 0.3, H - h + 22, 22, 26, 2, mistura(t, c, 0.5))
        x += w + r.uniform(4, 22)
    ceu += li("M40 236 q170 46 330 0", t, 2.6) + "".join(fo(f"M{90 + i * 52} {n(249 + math.sin(i * 0.9 + 0.4) * 9 + 4)} h30 v34 h-30 Z", [PAPEL, p["cor3"], p["cor2"], PAPEL, p["cor1"]][i], t, 3) for i in range(5))
    chao = re_(TELA[0], H, TELA[2], 520, 0, p["chao"]) + li(f"M{n(TELA[0])} {n(H)} H{n(TELA[0] + TELA[2])}", t, 5)
    for i in range(-8, 9): chao += op(0.45, li(f"M{n(640 + i * 90)} {n(H)} L{n(640 + i * 260)} 800", p["grade"], 4))
    # a faixa de sol no chão da rua: a primeira que esta cidade viu
    chao += op(0.75, fo(f"M-80 {n(H + 60)} L900 {n(H + 30)} L960 {n(H + 86)} L-80 {n(H + 150)} Z", "#fff3c4"))
    # o lote vazio: quatro estacas, um barbante, capim, e o número pintado numa tábua
    for xx in (150, 520): chao += li(f"M{xx} 486 V430", t, 9) + li(f"M{xx} 484 V432", MADEIRA, 3.6)
    chao += li("M150 440 Q335 456 520 440", PAPEL, 3) + em(215, 486, li("M0 0 V-60", t, 8) + fora("M-34 -98 H34 V-56 H-34 Z", PAPEL, t, 4, 3, 3) + li("M-28 -66 L28 -88", p["cor1"], 5), 1.0, -4)
    chao += tufo(250, 492, 1.0, p["arvores"][1], t) + tufo(470, 500, 1.2, p["arvores"][1], t) + tufo(90, 500, 0.9, p["arvores"][0], t)
    # a casa da mãe: estreita, alta, de porta fechada. A janela de cima está aberta de par em par
    c = fora(f"M0 0 V-470 H330 V0 Z", p["parede"], t, 7, 6, 5) + recorte("M0 0 V-470 H330 V0 Z", "".join(li(f"M0 {-40 - k * 44} H330", escuro(p["parede"], 0.12), 3) for k in range(10)))
    c += fo("M-26 -470 H356 L300 -540 H30 Z", escuro(p["cor1"], 0.2), t, 7) + re_(238, -590, 40, 70, 2, escuro(p["parede"], 0.2), t, 5)
    c += fora("M36 -150 H92 V-112 H36 Z", PAPEL, t, 4, 3, 3) + glifo("83", 44, -144, 26, t, 3.4)
    c += re_(112, -170, 106, 170, 4, escuro(MADEIRA, 0.15), t, 6) + ci(198, -84, 6, p["cor2"], t, 3) + re_(96, -8, 138, 12, 2, "#e9dcc0", t, 4)
    c += re_(70, -410, 190, 150, 3, mistura(t, p["parede"], 0.3), t, 6) + re_(54, -262, 222, 14, 3, PAPEL, t, 4)           # o vão da janela
    c += fora("M70 -410 L10 -424 V-250 L70 -260 Z", p["cor3"], t, 5, 3, 3) + fora("M260 -410 L320 -424 V-250 L260 -260 Z", p["cor3"], t, 5, 3, 3)   # as duas folhas, abertas
    c += re_(40, -232, 250, 12, 3, MADEIRA, t, 4) + "".join(em(64 + i * 50, -232, fo("M-12 0 q0 -22 12 -22 t12 22 Z", [p["cor1"], p["cor2"], PAPEL, p["cor1"], p["cor2"]][i], t, 3) + li("M0 -22 v-10", p["cor3"], 3)) for i in range(5))
    casa_ = em(900, 492, c)
    # a cortina amarela, para fora e para o lado dele
    d = "M968 86 H1164 Q1100 150 1010 168 Q900 196 770 150 Q700 128 640 176 Q690 96 790 92 Q890 96 968 86 Z"
    cort = fora(d, "#ffd23f", t, 6, 5, 5) + recorte(d, "".join(li(f"M{1140 - k * 44} 86 Q{1040 - k * 60} 150 {760 - k * 34} {150 - k * 6}", escuro("#ffd23f", 0.16), 4) for k in range(5)))
    cort += op(0.5, li("M660 160 q40 -30 80 -24", PAPEL, 4))
    frente = fo(f"M{n(TELA[0])} 800 V610 L40 596 L70 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} {n(TELA[1])} V800 h-60 V{n(TELA[1])} Z", t)
    return [ceu, chao + casa_, cort, frente]

def boloFuba():
    """A cozinha de Dona Noventa e Cinco. O bolo ainda está morno, e na parede tem o retrato de uma velha que ninguém sabe quem é."""
    p = PALETAS["desparelha_dentro"]; t = p["tinta"]; R = 350.0
    fundo = parede(p["parede"], R, t, 20, 110, mistura(p["parede"], t, 0.16))
    for i in range(15): fundo += op(0.5, re_(TELA[0] + i * 96, R - 110, 48, 96, 0, claro(p["parede"], 0.25)))           # azulejo de meia parede
    fundo += janela(150, 76, 180, 160, p) + cortina(140, 62, 200, 70, PAPEL, t, 1) + "".join(ci(160 + i * 26, 134, 4, p["cor1"]) for i in range(7))
    # o retrato: moldura boa, sem um grão de pó. O vidro reflete a janela bem em cima do número
    q = fora("M-80 -104 H80 V104 H-80 Z", "#e0a93a", t, 6, 5, 5) + re_(-64, -88, 128, 176, 2, "#e9dcc0", t, 4)
    q += recorte(retangulo(-64, -88, 128, 176), el(0, 86, 62, 70, mistura(t, "#e9dcc0", 0.35)) + ci(0, -6, 34, mistura(t, "#e9dcc0", 0.35)) + ci(0, -46, 17, mistura(t, "#e9dcc0", 0.35))
                 + op(0.75, fo("M-70 40 L20 -96 L64 -96 L-30 60 Z", "#ffffff")) + op(0.5, fo("M0 70 L74 -50 L74 -10 L26 80 Z", "#ffffff")))
    q += li("M0 -104 v-18", t, 3) + ci(0, -124, 5, t)
    fundo += em(500, 150, q)
    fundo += prateleira(860, 120, 280, p, 5) + prateleira(900, 230, 240, p, 4)
    fundo += fogao(1130, R + 2, 1.2, p)
    chao = piso(R + 2, p["chao"], p["grade"], 8)
    # a mesa, a toalha xadrez, e o bolo com três fatias a menos
    m = op(0.2, el(0, 12, 300, 24, t)) + li("M-230 0 V-60 M230 0 V-60", t, 16) + li("M-230 -2 V-58 M230 -2 V-58", MADEIRA, 7)
    dT = "M-280 -44 V-108 Q0 -126 280 -108 V-44 Q0 -24 -280 -44 Z"
    m += fora(dT, PAPEL, t, 6, 4, 4) + recorte(dT, "".join(re_(-280 + i * 56, -130, 28, 120, 0, mistura(p["cor1"], PAPEL, 0.55)) for i in range(11)) + op(0.5, re_(-290, -92, 580, 20, 0, mistura(p["cor1"], PAPEL, 0.3))))
    m += el(0, -112, 280, 24, PAPEL, t, 6)
    bolo = el(0, 4, 100, 20, "#ffffff", t, 4.4)                                            # o prato
    bolo += fo("M-76 0 V-44 A76 16 0 0 1 76 -44 V0 A76 16 0 0 1 -76 0 Z", "#f2b13b", t, 5) + el(0, -44, 76, 16, "#ffd76a", t, 5)
    bolo += fo("M0 -44 L60 -34 V10 L0 0 Z", "#ffe9a8", t, 4) + fo("M0 -44 L60 -34 L76 -44 A76 16 0 0 0 30 -58 Z", "#fff6da") + li("M0 -44 L30 -58", t, 4)   # as fatias que saíram
    bolo += "".join(ci(-50 + i * 22, -24 + (i % 2) * 8, 2.6, escuro("#f2b13b", 0.25)) for i in range(4))
    bolo += li("M-20 -70 q8 -10 0 -22 q-8 -10 0 -22 M-50 -66 q8 -10 0 -20", "#ffffff", 4)   # ainda morno
    m += em(-20, -122, bolo)
    m += em(170, -114, el(0, 0, 44, 10, "#ffffff", t, 4) + fo("M-22 -4 L18 -12 L22 2 L-18 6 Z", "#ffd76a", t, 3.4))      # a fatia servida
    m += em(96, -110, g("rotate(-14)", re_(-40, -4, 60, 8, 2, "#dfe7ee", t, 3) + re_(18, -6, 30, 12, 4, MADEIRA, t, 3)))   # a faca
    m += em(-210, -112, fora("M-34 -12 H34 V12 H-34 Z", PAPEL, t, 3.4, 2, 2) + li("M-34 -4 H34 M-34 4 H34 M-12 -12 V12 M12 -12 V12", p["cor3"], 2.6))   # o pano de prato
    chao += _cadeira_costas(300, 470, 1.0, t)
    mesa = em(690, 490, m)
    frente = fo(f"M{n(TELA[0])} 800 V590 Q30 560 90 640 L130 800 Z", t) + fo(f"M{n(TELA[0] + TELA[2])} 800 V620 L1280 600 L1230 800 Z", t) + fo(f"M{n(TELA[0])} {n(TELA[1])} h44 V800 h-44 Z", t)
    return [fundo + chao, mesa, frente]

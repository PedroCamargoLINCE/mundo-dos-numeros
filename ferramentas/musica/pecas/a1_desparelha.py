"""Ato 1: a estrada e Desparelha. Ímpar anda em cinco por quatro, e o tema deles é 1 3 5 7 9. A torre anda em treze, o Onze em onze."""
from partitura import Peca
import levadas as L


def estrada():
    p = Peca("estrada", 106, 62, "mixolidia", sala="campo", balanco=.08, grade=4)
    p.sec("A", "1 7 4 1 1 7 4 5m").sec("B", "4 1 7 1 4 1 5m 1").sec("C", "6 4 1 7 6 4 5m 5M").sec("P", "1 7 1 7"); p.forma("P A B C A2 B2", P=.65, A=.85, B2=1.08)
    a = "1 1 2 3 5 - - . | 4 - 2 - 0 - - . | 1 1 2 4 6 - 5 4 | 3 - - - . . . . | 1 1 2 3 5 - 8 - | 7 - 9 - 7 - 5 . | 6 6 5 4 6 - 8 - | 9 - - - . . . . "
    b = "8 - 6 - 4 - 6 8 | 5 - 3 - 1 - . . | 7 - 5 - 4 - 2 4 | 3 - - - 5 - . . | 6 6 8 6 4 - 4 - | 3 3 5 3 1 - 1 - | 2 - 2 4 5 - 2 - | 1 - - - - . . ."
    c = "10 - 8 - 6 - 8 - | 8 - 6 - 4 - . . | 5 - 8 - 10 - 9 8 | 9 - - - 7 - . . | 10 - 8 - 6 - 8 - | 11 - 10 - 8 - . . | 9 - 7 - 5 - 7 - | #7 - - - 9 - . ."
    p.v("P", "gaita", -1, "5 - - - 8 - - - | 7 - - - - - . . | 5 - - - 3 - - - | 2 - - - - - . .", oit=1, cam="melodia").v("A", "gaita", 0, a, oit=1, pan=.1).v("B*", "rabeca", 0, b, oit=0, pan=-.05).v("C", "gaita", 0, c, oit=0, pan=.1).v("A2", "rabeca", 0, a, oit=1, pan=-.05).v("A2", "gaita", -6, "3 - - - 5 - - - | 2 - - - 4 - - - | 6 - - - 8 - - - | 5 - - - - - . . | 3 - - - 5 - - - | 4 - - - 2 - - - | 4 - - - 6 - - - | 7 - - - - - . .", oit=1, pan=.35).v("B2", "assobio", -5, b, oit=2, pan=.3, cam="melodia")
    p.v("*", "viola", -7, "1 5 8 5 10 8 5 8", rel=True, pan=-.3).v("* -P", "violao", -10, "[1 5 8] . . [3 5 8] . [3 5 8]' [3 5 8] .", rel=True, oit=0, pan=.38).v("* -P", "baixo", -4, "1 . . 5 1 . 5 . | 1 . . 5 1 . . >", rel=True, oit=-1).v("P", "baixo", -7, "1 - - - - - - .", rel=True, oit=-1).v("C", "cordas", -12, "[1 3 5] - - - - - - -", rel=True, oit=1)
    p.v("*", "ganza", -14, "xogoxogoxogoxogo", 4, pan=.4).v("* -P", "conga", -10, "x..om.x.x..om.xb", 4, pan=-.25).v("* -P", "bumbo", -9, "x..x..o.x..x....", 4).v("B* A2 C", "palmas", -16, "..x...x.", pan=-.4); L.perigo(p)
    p.v("A* P", "assobio", -3, ". . . . . . . . | . . . . . . . . | . . . . . . . . | 5 - 3 - 1 1 2 3", oit=2, cam="una", pan=.2); return p


def desparelha(): # cinco por quatro: ninguém dança, todo mundo tenta
    p = Peca("desparelha", 158, 60, "mixolidia", tempos=5, sala="rua", alvo=-16.5)
    p.sec("A", "1 1 7 1 1 1 7 5m").sec("B", "4 4 1 1 7 5m 1 1").sec("C", "6 6 2M 2M 4 4 5M 5M"); p.forma("A A2 B C A3 B2", A=.88, C=.85, B2=1.1)
    a = "1 . 3 . 5 . 7 . 9 . | 8 . 7 5 . . 3 - - . | 2 . 4 . 7 . 9 . 11 . | 10 . 8 5 . . 5 - - . | 1 . 3 . 5 . 7 . 9 . | 8 . 9 10 . . 8 - - . | 7 . 9 . 7 . 4 . 2 . | 5 - - - 4 . 2 . . ."
    b = "6 6 6 8 . . 6 . 4 . | 6 6 6 8 . . 11 - - . | 5 5 5 8 . . 5 . 3 . | 5 5 5 8 . . 10 - - . | 9 . 7 . 4 . 7 . 9 . | 7 . 5 . 2 . 5 . 7 . | 8 . 1 1 2 3 5 . 8 . | 8 - - - . . . . . ."
    c = "8 - - 10 - - 8 - 6 - | 5 - - 6 - - 8 - - . | 9 - - 11 - - #11 - 9 - | 6 - - 9 - - #4 - - . | 8 - - 6 - - 4 - 6 - | 8 - - 11 - - 8 - - . | 7 - - 9 - - 12 - 11 - | #7 - - 9 - - 5 - - ."
    c = c.replace("11 - - #11 - 9", "13 - - #11 - 9")
    p.v("A", "acordeao", 0, a, oit=1, pan=-.12, curto=.8).v("A2", "saxAlto", 0, a, oit=0, pan=.1, curto=.85, cam="melodia").v("A2", "marimba", -6, a, oit=1, pan=.35).v("B*", "acordeao", 0, b, oit=1, pan=-.12, curto=.8).v("B2", "metais", -6, "[1 3 5]! . . [1 3 5]' . . [1 3 5]' . . .", rel=True, oit=1, pan=.3).v("C", "clarinete", 0, c, oit=0, pan=.05).v("A3", "acordeao", 0, a, oit=1, pan=-.12, curto=.8).v("A3", "saxAlto", -4, "3 - - - - 5 - - - - | 5 - - - - - - - - . | 4 - - - - 2 - - - - | 3 - - - - - - - - . | 3 - - - - 5 - - - - | 5 - - - - 3 - - - . | 4 - - - - 7 - - - - | 5 - - - - 4 - - - .", oit=0, pan=.3)
    p.v("*", "viola", -8, "1' . [3 5 8]' 1' . [3 5 8]' 1' . [3 5 8]' .", rel=True, pan=.38).v("*", "baixo", -4, "1 . . 5 . . 1 . 5 . | 1 . . 5 . . 1 . . >", rel=True, oit=-1)
    p.v("*", "bumbo", -7, "x..x..x... | x..x..x.o.").v("*", "palma", -12, "......x.x. | ......x.xx", pan=-.3).v("*", "pandeiro", -14, "xoxxoxxoxo", pan=.45).v("*", "conga", -12, "o.xm.xb.x.", pan=-.4).v("C A3 B2", "agogo", -18, "x.xb.bx.b.", pan=.6).v("*", "lapis", -14, "o.xo.xo.x.", pan=-.5)
    p.v("A*", "assobio", -2, ". . . . . . . . . . | . . . . . . . . . . | . . . . . . . . . . | . . . . . . . . . . | 1 . 1 . 2 . 3 . 5 . | 8 - - - - - - - . .", oit=2, cam="una", pan=.2)
    p.v("*", "lapis", -8, "x.xx.xx.x.", pan=.4, cam="perigo").v("*", "tremulo", -7, "[1 5] - - - - - - - - -", rel=True, oit=-1, cam="perigo").v("*", "tique", -13, "x.x.x.x.x.", pan=-.4, cam="perigo"); return p


def lutaImpar(): # a briga de rua de Desparelha: o mesmo cinco, com o cotovelo
    p = Peca("lutaImpar", 172, 57, "dorica", tempos=5, sala="rua", alvo=-15.5)
    p.sec("A", "1 1 4 1 1 1 7 5m").sec("B", "4 4 1 1 b2 b2 5M 5M").sec("C", "6 7 1 1 6 7 5M 5M".replace("6", "3")); p.forma("A A2 B C A3 B2", A=.9, C=.88, B2=1.12)
    a = "8! . 8 7 . 5 3 . 1 . | 3 . 5 7 . 5 3 - . . | 6! . 6 8 . 6 4 . 2 . | 3 . 5 8 . 7 5 - . . | 8! . 8 7 . 5 3 . 5 . | 10 . 8 7 . 5 3 - . . | 9 . 9 7 . 4 2 . 4 . | 5 . 5 7 . 9 5 - . ."
    b = "11! . . 11 10 . 8 . 6 . | 8 . 9 10 . . 8 - . . | 10! . . 10 8 . 7 . 5 . | 7 . 8 5 . . 3 - . . | b9! . . b9 8 . 6 . 4 . | 6 . 4 b2 . . 4 - . . | 5 . #7 . 9 . 11 . 9 . | #7 . 9 . 5 - - . . ."
    c = "5 - - 7 - - 10 - 9 - | 7 - - 9 - - 11 - 9 - | 8 - - 10 - - 12 - 10 - | 8 - - 5 - - 3 - - . | 5 - - 7 - - 10 - 12 - | 11 - - 9 - - 7 - 9 - | #7 - - 9 - - 12 - - - | 11 - 9 - #7 - 5 - . ."
    p.v("A A3", "saxAlto", 0, a, oit=0, pan=-.08, curto=.8, cam="melodia").v("A2", "acordeao", 0, a, oit=1, pan=.1, curto=.8).v("A3", "trompete", -4, a, oit=0, pan=.3, curto=.75, cam="melodia").v("B*", "metais", 0, b, oit=0, pan=-.05, curto=.85, cam="melodia").v("C", "acordeao", 0, c, oit=0, pan=.05)
    p.v("*", "guitarra", -8, "[1 5 8]' . . [3 5 8]' . . [1 5 8]' . [3 5 8]' .", rel=True, pan=.38).v("*", "baixoEletrico", -4, "1 . 1 5 . 5 b7 . 8 . | 1 . 1 5 . 5 b7 . . >", rel=True, oit=-1).v("A2 B* A3", "orgao", -13, "[1 3 5]' . . . . . [1 3 5]' . . .", rel=True, oit=1, pan=-.4)
    p.v("*", "bumbo", -6, "x..x..x.o. | x..x..x.xx").v("*", "caixa", -8, "..g..x..x. | ..g..x..xx", vira="x.xx.xx.xx").v("*", "chimbal", -14, "xoxxoxxoxo", pan=.3).v("*", "conga", -12, "x.mx.bx.xb", pan=-.35).v("A2 B* A3", "prato", -12, "x......... | .......... | .......... | ..........")
    p.v("A*", "assobio", -1, "1 . 1 . 2 . 3 . 5 . | 8 - - - - - - . . . | . . . . . . . . . . | . . . . . . . . . .", oit=2, cam="una", pan=.2).v("*", "viola", -3, "1 3 5 8 10 1 3 5 8 10", rel=True, oit=1, cam="cinco", pan=-.35).v("*", "tuba", -2, "1 . . 5' . . 1 . 5' .", rel=True, oit=-1, cam="treze", pan=.25).v("*", "timpano", -4, "1 . 1 1 . 1 1 . 1 .", rel=True, oit=-1, cam="aperto").v("*", "tremulo", -6, "[1 5 8] - - - - - - - - -", rel=True, oit=1, cam="aperto")
    return p


def taverna(): # O Sobrante, casa cheia, cadeira faltando
    p = Peca("taverna", 124, 58, "dorica", tempos=5, sala="bar", alvo=-18, balanco=.12)
    p.sec("A", "1 4 1 5m 1 4 7 1").sec("B", "3 7 4 1 4 1 5M 1").sec("C", "4 4 1 1 2 2 5M 5M"); p.forma("A B A2 C B2", A=.88, C=.9)
    a = "5 - 5 4 3 - 1 - . . | 4 - 6 - 8 - 6 - . . | 5 - 5 4 3 - 1 - 2 3 | 2 - - - . . . . . . | 5 - 5 4 3 - 5 - 8 - | 9 - 8 - 6 - 4 - . . | 7 - 5 - 4 - 2 - 4 - | 3 - - - . . . . . . "
    b = "10 - 9 - 7 - 5 - . . | 9 - 7 - 4 - 2 - . . | 8 - 6 - 4 - 6 8 - . | 8 - - - 7 - 5 - . . | 6 6 8 6 4 - 6 - 4 - | 5 5 8 5 3 - 5 - 3 - | 2 - #7 - 4 - 5 - 7 - | 8 - - - 1 . . . . ."
    c = "8 - - 6 4 - 6 - 8 - | 11 - 10 - 8 - 6 - . . | 5 - - 7 8 - 10 - 8 - | 7 - 5 - 3 - . . . . | 9 - - 6 4 - 6 - 9 - | 11 - 9 - 6 - 4 - . . | #7 - - 9 11 - 9 - 7 - | 5 - - - - - . . . ."
    p.v("A", "clarinete", 0, a, oit=0, curto=.9).v("B*", "acordeao", 0, b, oit=0, pan=-.08).v("A2", "sax", 0, a, oit=0, pan=.05, cam="melodia").v("A2", "clarinete", -6, "3 - - - - - - - - . | 6 - - - - - - - - . | 3 - - - - 5 - - - - | 4 - - - - - - - . .", oit=1, pan=-.3).v("C", "pianoBar", 0, c, oit=1, pan=.05).v("B2", "clarinete", -5, b, oit=1, pan=.3, cam="melodia")
    p.v("* -C", "pianoBar", -9, "1 . [3 5 7]' . 1 . [3 5 7]' . [3 5 7]' .", rel=True, oit=0, pan=.32).v("C", "violao", -9, "1 . [3 5 7]' . 1 . [3 5 7]' . [3 5 7]' .", rel=True, oit=0, pan=.32).v("*", "baixo", -5, "1 - . 3 5 - 1 - . . | 1 - . 5 8 - 5 - 3 >", rel=True, oit=-1)
    p.v("*", "vassourinha", -12, "x.gxg.x.gx", pan=-.15).v("*", "bumboSeco", -11, "x.....x...").v("*", "lapis", -16, "x..o..x.o.", pan=.45).v("A2 B2", "palma", -17, "......x.x.", pan=-.4)
    p.v("A*", "assobio", -3, ". . . . . . . . . . | . . . . . . . . . . | . . . . . . . . . . | . . . . . . . . . . | . . . . . . . . . . | . . . . . . . . . . | . . . . . . . . . . | . . . . 1 1 2 3 5 -", oit=2, cam="una", pan=.2); return p


def porao(): # embaixo da cidade: goteira, eco e a música de outro lugar
    p = Peca("porao", 72, 45, "frigia", sala="porao", alvo=-20.5, eco=1.4)
    p.sec("A", "1 1 2 1 1 1 6 5d").sec("B", "4m 4m 2 2 1 1 5M 1"); p.forma("A B A2 B2", A=.8, A2=.95)
    p.v("A", "clarinete", -1, "1 - - - - - 3 - | 2 - - - 1 - - . | 4 - - - 2 - - . | 1 - - - - - . . | 5 - - - 4 - 3 - | 5 - - - - - . . | 6 - - - 4 - 3 - | 2 - - - - - . .", oit=1).v("B B2", "corne", 0, "8 - - - 6 - 4 - | 5 - 4 - 6 - - . | 4 - - - 2 - 6 - | 4 - - - - - . . | 5 - - 6 5 - 3 - | 1 - - - - - . . | 2 - - - 4 - 5 - | 1 - - - - - . .", oit=1, cam="melodia").v("A2", "violoncelo", 0, "1 - - - - - 3 - | 2 - - - 1 - - . | 4 - - - 2 - - . | 1 - - - - - . . | 5 - - - 4 - 3 - | 8 - - - - - . . | 6 - - - 4 - 3 - | 2 - - - - - . .", oit=0, cam="melodia")
    p.v("*", "contrabaixo", -5, "1 - - - - - - - | 1 - - - 1 - - .", rel=True, oit=0).v("*", "halo", -11, "[1 5] - - - - - - -", rel=True, oit=1).v("*", "caixinha", -11, ". . 12 . . . . . | . . . . . 8 . . | . 15 . . . . 12 . | . . . . . . . .", oit=2, pan=.55).v("*", "marimba", -11, ". . . . 8 . 5 . | . . . . . . . . | . . 6 . 5 . 1 . | . . . . . . . .", oit=1, pan=-.45)
    p.v("*", "bloco", -17, "x....... | ...b.... | .....x.. | ......b.", pan=.6).v("*", "bumbao", -15, "........ | x.......", pan=-.3); L.perigo(p)
    p.v("A*", "assobio", -4, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 1 - 1 - 2 - 3 - | 5 - - - - - . . | . . . . . . . . | . . . . . . . .", oit=3, cam="una", pan=.3); return p


def lutaPorao(): # o que anda no bueiro: restos, coisa que ninguém quis
    p = Peca("lutaPorao", 116, 45, "cigana", sala="porao", alvo=-15.5, eco=.7)
    p.sec("A", "1 1 2 1 1 1 2 1").sec("B", "4m 4m 1 1 2 2 1 1").sec("C", "1 2 1 2 4m 2 1 1"); p.forma("A A2 B C A3 B2", A=.88, C=.85, B2=1.1)
    a = "1 . 1 2 3 . 2 1 | 5 . 4 3 2 - 1 . | 2 . 2 4 6 . 4 2 | 3 . 2 . 1 - . . | 8 . 8 7 8 . 5 3 | 5 . 4 3 5 - - . | 6 . 5 4 2 . 4 2 | 1 . 1 . 1 - . ."
    b = "8 - - 6 b3 - 4 - | 6 - 8 - 11 - . . | 10 - - 9 8 - 7 8 | 5 - 3 - 1 - . . | 9 - - 8 6 - 4 6 | 9 - 11 - 9 - . . | 8 7 8 5 6 5 3 2 | 1 . . 1 1 . . ."
    p.v("A A3", "fagote", 0, a, oit=1, pan=-.1, cam="melodia", curto=.8).v("A2", "clarinete", 0, a, oit=2, pan=.1, curto=.8).v("A2 A3", "fagote", -5, a, oit=1, pan=-.25, curto=.75).v("B*", "violino", 0, b, oit=2, cam="melodia").v("A3", "clarinete", -3, a, oit=2, pan=.25, cam="melodia", curto=.8).v("C", "marimba", 0, "1 5 8 5 10 8 5 3 | 2 4 6 9 6 4 2 4 | 1 5 8 5 10 8 5 8 | 9 6 4 2 4 6 9 11 | 8 6 4 6 11 8 6 4 | 9 6 4 2 6 4 2 1 | 1 1 2 3 5 . 8 . | 8 . . . . . . .", oit=1)
    p.v("*", "saxGrave", -7, "1' . . 1' . 1' . . | 1' . . 1' . 1' 5' .", rel=True, oit=0, pan=.25).v("*", "baixoEletrico", -4, "1 . . 1 . 1 . 8' | 1 . . 1 . 1 5 >", rel=True, oit=0).v("*", "abafada", -9, ". . [1 5]' . . . [1 5]' .", rel=True, oit=1, pan=-.38)
    p.v("*", "bumbo", -6, "x..x..x....x..x.", 4).v("*", "caixa", -8, "....x..g....x.gg", 4, vira="x.xx..x.xx.xxxxx").v("*", "bloco", -11, "x.b.x..bx.b.xx.b", 4, pan=.45).v("*", "mesa", -10, "..x..x..", pan=-.4).v("A2 A3 B2", "prato", -13, "x....... | ........ | ........ | ........")
    p.v("A* B*", "assobio", -1, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 1 1 2 3 5 - 8 - | - - - - . . . . | . . . . . . . . | . . . . . . . .", oit=3, cam="una", pan=.2)
    p.v("*", "viola", -3, "1 3 5 8 10 8 5 3 | [1 5 8]' . [1 5 8]' [3 5 8]t - - - .", rel=True, oit=1, cam="cinco", pan=-.35).v("*", "tuba", -2, "1 . 5' . 1 . 5' .", rel=True, oit=-1, cam="treze", pan=.25).v("*", "timpano", -4, "1 . 1 1 . 1 1 .", rel=True, oit=0, cam="aperto").v("*", "tremulo", -6, "[1 5 8] - - - - - - -", rel=True, oit=1, cam="aperto"); return p


def somados(): # duas vozes que andam juntas, porque são uma pessoa só
    p = Peca("somados", 66, 60, "maior", tempos=3, sala="igreja", alvo=-20)
    p.sec("A", "1 5 6 4 1 5 4 5").sec("B", "6 3m 4 1 2 5 1 1").sec("C", "4 1 2 6 4 1 2M 5"); p.forma("A B C A2 B2", A=.82, C=.9)
    a = "1 1 2 3 5 - | 5 - 4 - 2 - | 1 1 2 3 8 - | 6 - - - . . | 5 5 6 8 10 - | 9 - 7 - 5 - | 6 - 5 - 4 - | 5 - - - - . "
    b = "8 - 8 7 6 - | 7 - 5 - 3 - | 6 - 6 5 4 - | 5 - 3 - 1 - | 2 2 3 4 6 - | 5 - 4 - 2 - | 1 - - - - - | . . . . . ."
    c = "8 - 6 - 4 - | 5 - - - 3 - | 6 - 4 - 2 - | 3 - - - . . | 6 - 8 - 11 - | 10 - 8 - 5 - | 6 - #4 - 2 - | 5 - - - . ."
    baixa = lambda t: " | ".join(" ".join(str(int(x) - 2) if x.lstrip("-").isdigit() else x for x in q.split()) for q in t.split("|"))  # noqa: E731
    p.v("A", "clarinete", 0, a, oit=0, pan=-.2).v("A", "flauta", -1, a, oit=1, pan=.2).v("B", "clarinete", 0, b, oit=0, pan=-.2).v("B", "flauta", -1, b, oit=1, pan=.2).v("C", "violoncelo", 0, c, oit=0, pan=-.2, cam="melodia").v("C", "violino", -1, c, oit=1, pan=.2, cam="melodia").v("A2", "violoncelo", 0, a, oit=0, pan=-.25, cam="melodia").v("A2", "violino", -1, a, oit=1, pan=.25, cam="melodia").v("B2", "flauta", 0, b, oit=1, pan=.2).v("B2", "clarinete", -1, b, oit=0, pan=-.2)
    p.v("*", "harpa", -8, "1 5 8 10 8 5", rel=True, oit=-1, pan=.3).v("*", "coro", -11, "[1 3 5] - - - - -", rel=True, oit=0).v("*", "contrabaixo", -9, "1 - - - - .", rel=True, oit=-2).v("*", "celesta", -15, ". . . . 15 . | . . . . . . | . . 12 . . . | . . . . . .", oit=1, pan=.5)
    return p


def torre(): # treze casas por compasso, uma engrenagem com um dente a mais
    p = Peca("torre", 150, 57, "menor", tempos=6.5, sala="porao", alvo=-18)
    p.sec("A", "1 1 6 6 4 4 5 5").sec("B", "1 1 3 3 4 5 1 1").sec("C", "6 7 1 1 4 4 5M 5M"); p.forma("A B C A2 B2", A=.82, B2=1.1)
    a = "5 - - - - - 8 - - - - - . | 7 - - - - - 5 - - - - - . | 6 - - - - - 10 - - - 9 - 8 | 6 - - - - - - - - - . . . | 4 - - - - - 6 - - - 8 - 9 | 8 - - - - - 6 - - - - - . | 7 - - - - - 9 - - - 7 - 5 | 7 - - - - - - - - - . . . "
    b = "8 - - - 7 - 5 - - - - - . | 10 - - - 8 - 5 - - - - - . | 7 - - - 5 - 3 - - - - - . | 5 - - - 7 - 10 - - - - - . | 11 - - - 8 - 6 - - - 4 - 6 | 9 - - - 7 - 5 - - - 4 - 2 | 3 - - - 2 - 1 - - - - - - | - - - - . . . . . . . . ."
    c = "8 - 6 - 3 - 6 - - - - - . | 9 - 7 - 4 - 7 - - - - - . | 10 - 8 - 5 - 8 - - - 7 - 8 | 5 - - - - - 3 - - - . . . | 11 - 8 - 6 - 8 - - - - - . | 6 - 4 - 6 - 11 - - - 10 - 9 | #7 - 9 - 7 - 5 - - - - - . | 5 - #7 - 9 - 12 - - - . . ."
    p.v("A", "celesta", 0, a, oit=1, pan=.2).v("B B2", "flauta", 0, b, oit=1, pan=.1).v("C", "violino", 0, c, oit=0, pan=-.1, cam="melodia").v("A2", "oboe", 0, a, oit=0, pan=.1).v("A2 B2", "celesta", -8, "1 5 8 10 8 5 1 5 8 10 8 5 3", rel=True, oit=1, pan=.4)
    p.v("*", "marimba", -6, "1 . 3 . 5 . 8 . 5 . 3 . 5 | 1 . 3 . 5 . 10 . 5 . 3 . 5", rel=True, oit=0, pan=-.3).v("*", "pizz", -8, "1 . . . . . 5 . . . 1 . .", rel=True, oit=-1, pan=.2).v("*", "contrabaixo", -7, "1 - - - - - - - - - - . .", rel=True, oit=-1).v("C A2 B2", "cordas", -12, "[1 3 5] - - - - - - - - - - - -", rel=True, oit=0)
    p.v("*", "tique", -10, "x.o.x.o.x.o.o", pan=.5).v("*", "lapis", -13, "..x...x...x..", pan=-.5).v("*", "bloco", -14, "x.....b...x..", pan=.3).v("*", "sinos", -14, "1 . . . . . . . . . . . . | . . . . . . . . . . . . . | . . . . . . . . . . . . . | . . . . . . . . . . . . .", rel=True, oit=0).v("C B2", "bumbao", -11, "x.........o..")
    p.v("*", "lapis", -8, "x.xx.xx.xx.xx", pan=.4, cam="perigo").v("*", "tremulo", -7, "[1 5] - - - - - - - - - - - -", rel=True, oit=0, cam="perigo")
    p.v("A*", "assobio", -3, "1 - 1 - 2 - 3 - 5 - - - - | . . . . . . . . . . . . . | . . . . . . . . . . . . . | . . . . . . . . . . . . . | . . . . . . . . . . . . . | . . . . . . . . . . . . . | . . . . . . . . . . . . . | . . . . . . . . . . . . .", oit=2, cam="una", pan=.2); return p


def onze(): # onze casas: dois lados que não se olham há trinta anos
    p = Peca("onze", 178, 53, "harmonica", tempos=5.5, sala="salao", alvo=-15)
    p.sec("A", "1 1 4 5 1 1 6 5").sec("B", "4 4 1 1 2d 5 1 5").sec("C", "6 6 3M 3M 4 4 5 5"); p.forma("A A2 B C A3 B2", A=.9, C=.85, B2=1.12)
    a = "1 . 1 . 3 2 1 . 5 - . | 4 . 4 . 3 2 1 . 2 - . | 4 . 4 . 6 5 4 . 8 - . | 7 . 5 . 4 3 2 . 5 - . | 1 . 1 . 3 2 1 . 5 - . | 8 . 8 . 7 6 5 . 3 - . | 6 . 8 . 6 5 4 . 6 - . | 7 - - - 5 . 2 . 7 . . "
    b = "11 - 10 - 9 8 6 . 4 - . | 8 - 6 - 4 5 6 . 8 - . | 10 - 9 - 8 7 5 . 3 - . | 5 - 8 - 5 4 3 . 1 - . | 2 . 4 . 6 . 9 . 8 6 4 | 5 . 7 . 9 . 11 . 9 7 5 | 1 1 2 3 5 . 8 - - - . | 7 - - - - . 5 . 7 . ."
    c = "8 - - 10 - - 13 - 12 10 - | 8 - - 6 - - 3 - - - . | b7 - - 9 - - 12 - 10 9 - | 12 - - b14 - - 12 - - - . | 11 - - 13 - - 11 - 10 8 - | 6 - - 8 - - 11 - - - . | 9 - - 7 - - 9 - 11 9 - | 12 - - 11 - - 9 - 7 5 -"
    p.v("A", "metais", 0, a, oit=1, pan=-.35, cam="melodia", curto=.85).v("A2", "violino", 0, a, oit=1, pan=.35, cam="melodia", curto=.85).v("A3", "metais", 0, a, oit=1, pan=-.35, cam="melodia", curto=.85).v("A3", "violino", -1, a, oit=2, pan=.35, cam="melodia", curto=.85).v("B*", "trompete", 0, b, oit=0, pan=-.25, cam="melodia").v("B2", "violino", -2, b, oit=1, pan=.35, cam="melodia").v("C", "trompa", 0, c, oit=0, pan=-.2, cam="melodia").v("C", "acordeao", -4, "3 - - - - - 5 - - - -", rel=True, oit=1, pan=.35)
    p.v("*", "cordasVivas", -8, "1' . 5' . 1' . 5' 1' . 5' .", rel=True, oit=0, pan=.3).v("*", "orgao", -13, "[1 3 5]' . . . [1 3 5]' . . [1 3 5]' . . .", rel=True, oit=1, pan=-.35).v("*", "baixoEletrico", -5, "1 . 1 . 5 . . 1 . 5 . | 1 . 1 . 5 . . 1 . 5 >", rel=True, oit=-1).v("*", "tuba", -8, "1' . . . 1' . . 1' . . .", rel=True, oit=-1)
    p.v("*", "bumbao", -6, "x...x..x... | x...x..x.x.").v("*", "marcha", -9, "x.gxx.gxxgg | x.gxx.gxxxx", pan=.1, vira="xxxxxxxxxxx").v("*", "pandeiro", -14, "xoxoxoxxoxo", pan=-.45).v("*", "prato", -12, "x.......... | ........... | ........... | ...........")
    p.v("*", "tremulo", -6, "[1 5 8] - - - - - - - - - -", rel=True, oit=1, cam="aperto").v("*", "timpano", -4, "1 . 1 . 1 . . 1 . 1 .", rel=True, oit=-1, cam="aperto").v("*", "assobio", -1, ". . . . . . . . . . . | . . . . . . . . . . . | . . . . . . . . . . . | . . . . . . . . . . . | 1 1 2 . 3 . 5 . 8 - - | - - - . . . . . . . . | . . . . . . . . . . . | . . . . . . . . . . .", oit=2, cam="una", pan=.2).v("*", "viola", -3, "1 3 5 8 10 8 5 3 5 3 5", rel=True, oit=1, cam="cinco", pan=-.35)
    L.virada(p)
    return p


def comicio(): # o Presidente Onze antes da luta: hino de quem não perde eleição
    p = Peca("comicio", 104, 58, "maior", sala="rua", alvo=-17)
    p.sec("A", "1 5 6 3m 4 1 2M 5").sec("B", "4 5 3m 6 2 5 1 1"); p.forma("A B A2 B2", A=.9, B2=1.1)
    a = "5 - 5 - 8 - - 8 | 7 - 9 - 7 - 5 - | 6 - 6 - 10 - - 8 | 7 - - - 5 - . . | 6 - 8 - 11 - - 10 | 8 - 5 - 3 - 5 - | 6 - 9 - 8 - #11 - | 9 - - - - - . ."
    b = "11 - - 10 8 - 6 - | 9 - - 7 5 - 7 - | 7 - - 5 3 - 5 - | 6 - - 8 6 - . . | 4 - 6 - 9 - 8 - | 7 - 9 - 11 - 9 - | 8 - - 8 8 - 8 - | 8 - - - . . . ."
    p.v("A*", "trompete", 0, a, oit=0, pan=-.1, cam="melodia").v("B*", "trompete", 0, b, oit=0, pan=-.1, cam="melodia").v("A2", "flautim", -7, a, oit=1, pan=.3, cam="melodia").v("*", "trombone", -6, "3 - 3 - 5 - 5 - | 3 - - - 5 - - -", rel=True, oit=0, pan=.3).v("*", "tuba", -4, "1' . 5' . 1' . 5' . | 1' . 5' . 1' 3 5 >", rel=True, oit=-1).v("*", "trompa", -9, ". [3 5]' . [3 5]' . [3 5]' . [3 5]'", rel=True, oit=0, pan=-.3)
    L.marcha(p, "*", 1); p.v("*", "prato", -13, "x....... | ........ | ....x... | ........").v("A2 B2", "coro", -10, "[1 3 5] - - - - - - -", rel=True, oit=0); return p


def lutoSobrante(): # a cadeira do Sobrante, vazia. A valsa que ele pediu, sem ninguém dançando
    p = Peca("lutoSobrante", 72, 62, "maior", tempos=3, sala="palco", alvo=-21)
    p.sec("A", "1 1 5 5 5 5 1 1 1 1 4 4m 1 5 1 1"); p.forma("A A2", A=.8)
    a = "1 1 2 | 3 - 5 | 5 - - | 4 - . | 2 2 4 | 5 - 7 | 8 - - | 5 - . | 1 1 2 | 3 - 5 | 8 - - | b6 - . | 5 - 3 | 2 - 4 | 1 - - | - - ."
    p.v("A", "viola", 0, a, 1, oit=0, pan=-.05).v("A2", "acordeao", 0, a, 1, oit=1, pan=.05).v("A2", "viola", -7, "1 5 8 | 10 8 5", 1, rel=True, oit=0, pan=-.3).v("A", "violao", -8, "1 . . | . 5 .", 1, rel=True, oit=-1, pan=.3).v("*", "contrabaixo", -8, "1 - - | - - .", 1, rel=True, oit=-2).v("A2", "violoncelo", -8, "1 - - | 5 - -", 1, rel=True, oit=-1).v("A2", "cordas", -13, "[3 5 8] - -", 1, rel=True, oit=0); return p

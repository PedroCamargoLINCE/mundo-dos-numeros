"""Prólogo: a Vila da Unidade. Tudo pequeno, de madeira, um pouco certinho demais. O tema da Una mora aqui."""
from partitura import Peca
import levadas as L


def casa():
    p = Peca("casa", 82, 62, "maior", tempos=3, sala="quarto", alvo=-19.5)
    p.sec("A", "1 6 4 5 1 6 2 5").sec("B", "4 1 2 5 1 5 1 1").sec("C", "6 3m 4 1 2 6 5M 5")
    p.forma("A B A2 C B2", C=.85)
    a = "1 1 2 3 5 - | 8 - 7 - 5 - | 6 - 5 - 4 - | 5 - - - . . | 1 1 2 3 5 - | 8 - 10 - 8 - | 9 - 8 - 6 - | 7 - - - . . "
    b = "6 6 8 - 6 - | 5 5 8 - 5 - | 4 4 6 - 4 - | 5 - 3 - 2 - | 1 1 2 3 5 - | 4 - 2 - 7 - | 8 - - - - - | . . . . . ."
    c = "3 - 5 - 6 - | 7 - 5 - . . | 6 - 8 - 6 4 | 5 - 3 - . . | 4 - 6 - 9 - | 8 - 6 - . . | 7 - 9 - 7 - | 5 - - - . ."
    p.v("A", "caixinha", 0, a, oit=1, pan=.08).v("B", "caixinha", 0, b, oit=1, pan=.08).v("A2", "violao", 0, a, oit=0, pan=-.05, cam="melodia").v("A2", "caixinha", -8, ". . . . . . | . . . . 12 . | . . . . . . | . . 9 . 12 .", oit=1, pan=.4, cam="melodia").v("C", "clarinete", -1, c, oit=0, pan=.05).v("B2", "caixinha", 0, b, oit=1, pan=.08).v("B2", "clarinete", -6, "8 - - - 6 - | 5 - - - - - | 6 - - - 4 - | 5 - - - - - | 3 - - - 5 - | 4 - - - 2 - | 3 - - - - - | . . . . . .", oit=0, pan=-.3)
    p.v("* -A2", "violao", -7, "1 . 5 . 8 . | 1 . 5 . 10 .", rel=True, oit=-1, pan=-.25).v("A2", "violoncelo", -8, "1 - - - - - | 3 - - - - -", rel=True, oit=-1, pan=.25).v("C B2", "cordas", -12, "[1 5 10] - - - - -", rel=True, oit=-1)
    p.v("*", "baixo", -10, "1 - - - - .", rel=True, oit=-2).v("*", "tique", -20, "x.o.o.", pan=.55)
    return p


def vila(): # polca de coreto, com a banda em fila
    p = Peca("vila", 112, 60, "maior", sala="rua", balanco=.1)
    p.sec("A", "1 5 1 5 1 6 4 5/1").sec("B", "4 1 4 5 2 6 4/5 1").sec("C", "6 3m 4 1 2M 5 2M 5").sec("P", "1 5 1 5")
    p.forma("A A2 B C P A3 B2", A=.85, C=.88, P=.75, B2=1.1)
    a = "1 1 2 . 1 1 2 . | 3 2 1 2 -2 - - . | 1 1 2 . 3 3 4 . | 5 4 3 4 2 - - . | 1 1 2 . 1 1 2 . | 3 5 4 3 6 - 5 . | 4 4 3 2 3 3 2 1 | 2 2 1 0 1 - . ."
    a2 = "8 8 9 . 8 8 9 . | 10 9 8 9 5 - - . | 8 8 9 . 10 10 11 . | 12 11 10 11 9 - - . | 8 8 9 . 8 8 9 . | 10 12 11 10 13 - 12 . | 11 11 10 9 10 10 9 8 | 9 9 8 7 8 - . ."
    b = "6 - 5 - 4 - 3 4 | 5 - 3 - 1 - . . | 6 - 5 - 4 - 3 2 | 2 - - - 5 - . . | 4 - 3 - 2 - 4 - | 3 - 5 - 8 - 7 5 | 6 6 5 4 2 2 4 2 | 1 - 1 - 1 1 2 -"
    c = "8 - 10 - 8 6 5 6 | 7 - 5 - 3 - . . | 6 - 8 - 6 4 3 4 | 5 - 3 - 1 - . . | 6 - 9 - 6 #4 3 #4 | 5 - 7 - 9 - . . | 8 - 6 - #4 - 2 - | 5 - 4 - 2 - 0 -"
    p.v("A", "marimba", 0, a, oit=1, pan=-.12).v("A2", "clarinete", 0, a, oit=1, pan=.08, curto=.85).v("A2 A3", "marimba", -7, "1 5 3 5 1 5 3 5", rel=True, oit=1, pan=-.35).v("B*", "clarinete", 0, b, oit=1, pan=.08, curto=.92).v("C", "acordeao", 0, c, oit=0, pan=-.08, curto=.9)
    p.v("P", "assobio", -1, "1 1 2 3 5 - - - | . . . . . . . . | 1 1 2 3 5 - 8 - | 7 - - - - - . .", oit=2, cam="melodia").v("A3", "marimba", 0, a2, oit=1, pan=-.05).v("A3", "clarinete", -5, "3 - - . 3 - - . | 5 - - - 7 - - . | 3 - - . 5 - - . | 7 - - - 5 - - . | 3 - - . 3 - - . | 6 - - - 8 - - . | 6 - - - 5 - - - | 4 - - - 3 - . .", oit=1, pan=.3).v("B2", "flauta", -4, b, oit=2, pan=.3, cam="melodia")
    p.v("*", "violao", -8, ". [3 5 8]' . [3 5 8]' . [3 5 8]' . [3 5 8]'", rel=True, pan=.35).v("A2 B* A3", "banjo", -13, "[1 3 5]' . [1 3 5] [3 5 8]' . [1 3 5]' [3 5 8] .", rel=True, oit=1, pan=-.45).v("*", "tuba", -5, "1' . . . 5' . . . | 1' . . . 5' . 5' >", rel=True, oit=-1).v("C P", "cordas", -13, "[1 3 5] - - - - - - -", rel=True, oit=1)
    p.v("*", "caixa", -13, "..x...xg | ..x..gxg", pan=.1, vira="..x.xxxx").v("* -P", "bumbo", -9, "x...x... | x...x.o.").v("*", "lapis", -11, "x.ox.oxo | x.ox.xox", pan=.25).v("A2 B* A3", "guizo", -19, "x.x.x.x.", pan=-.45)
    L.perigo(p); return p


def vilaCalada(): # a mesma vila depois que alguém somou: ninguém canta, as janelas fecham
    p = Peca("vilaCalada", 84, 60, "menor", sala="rua", alvo=-20)
    p.sec("A", "1 5 1 5 1 6 4 5").sec("B", "4 1 4 5 6 3 4 5M"); p.forma("A B A2", B=.9)
    a = "1 - 1 - 2 - . . | 3 2 1 2 -2 - - . | 1 - 1 - 2 - . . | 5 4 3 4 2 - - . | 1 - 1 - 2 - . . | 3 5 4 3 6 - - . | 4 - 3 - 2 - 1 - | 2 - - - . . . ."
    b = "6 - 5 - 4 - 3 4 | 5 - 3 - 1 - . . | 6 - 5 - 4 - 3 2 | 2 - - - . . . . | 8 - 6 - 5 - 4 - | 5 - 3 - 2 - 1 - | 4 - 3 - 1 - 4 - | #7 - - - 5 - . ."
    p.v("A", "marimba", 0, a, oit=1, pan=-.1).v("B", "clarinete", 0, b, oit=0, pan=.1).v("A2", "violao", 0, a, oit=0, cam="melodia").v("A2", "clarinete", -7, "5 - - - - - - - | 5 - - - 2 - - -", oit=0, pan=.3)
    p.v("*", "violoncelo", -8, "1 - - - - - - - | 5 - - - - - - -", rel=True, oit=-1, pan=-.2).v("*", "contrabaixo", -8, "1 - - . . . . .", rel=True, oit=-2).v("*", "violao", -9, "1 . 5 . 8 . 5 .", rel=True, oit=-1, pan=.3).v("*", "mesa", -15, "x....... | x...o...", pan=.2).v("*", "tique", -18, "x...x...", pan=-.4)
    p.v("*", "assobio", -3, "1 1 2 3 5 - - - | - - - - . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una", pan=.2); L.perigo(p); return p


def pomar(): # árvores que dão fatores
    p = Peca("pomar", 76, 65, "lidia", tempos=3, sala="campo", alvo=-19.5)
    p.sec("A", "1 2M 1 5 6 2M 6 5").sec("B", "1 5 1 5 6 2M 1 1").sec("C", "6 3m 6 2M 5 1 2M 5"); p.forma("A B C A2 B2", A=.85, C=.9)
    a = "1 - 1 - 2 - | 3 - 2 - . . | 5 - - - 8 - | 7 - - - . . | 6 - 5 - 3 - | 4 - 2 - - . | 1 - 3 - 6 - | 5 - - - - . "
    b = "1 - 1 - 2 - | 2 - 5 - 7 - | 8 - - - 10 - | 9 - - - . . | 8 - 6 - 5 - | 4 - 6 - 2 - | 1 - - - - - | . . . . . ."
    c = "10 - 8 - 6 - | 7 - - - 5 - | 8 - 6 - 3 - | 4 - - - 2 - | 5 - 7 - 9 - | 10 - 8 - 5 - | 6 - 4 - 2 - | 5 - - - . ."
    p.v("A", "flauta", 0, a, oit=1, pan=.1).v("B B2", "flauta", 0, b, oit=1, pan=.1).v("C", "oboe", 0, c, oit=0, pan=-.1).v("A2", "oboe", 0, a, oit=1, pan=-.1).v("A2", "flauta", -6, "5 - - - 8 - | 6 - - - . . | 8 - - - 10 - | 9 - - - . . | 8 - - - 6 - | 6 - - - . . | 6 - - - 8 - | 7 - - - - .", oit=1, pan=.35).v("B2", "violoncelo", -5, "3 - - - 5 - | 5 - - - 2 - | 3 - - - 5 - | 5 - - - - . | 6 - - - 3 - | 4 - - - 6 - | 5 - - - - - | - - - . . .", oit=0, pan=-.3)
    p.v("*", "harpa", -8, "1 5 8 10 12 10 8 5 10 8 5 3 | 1 5 9 10 12 10 9 5 10 9 5 3", 4, rel=True, oit=-1, pan=-.3).v("*", "cordas", -12, "[1 5 9] - - - - -", rel=True, oit=0).v("*", "contrabaixo", -7, "1 - - - - .", rel=True, oit=-2).v("*", "celesta", -15, ". . . . . . | . . 12 . 14 . | . . . . . . | . 15 . 12 . .", oit=1, pan=.5)
    p.v("B* A2", "caxixi", -21, "o.g.o.", pan=-.45, cam="ritmo").v("*", "assobio", -3, ". . . . . . | . . . . . . | 1 1 2 3 5 - | 9 - - - - - | . . . . . . | . . . . . . | . . . . . . | . . . . . .", oit=2, cam="una", pan=.2)
    return p


def escola(): # ninguém entra ali há quarenta anos
    p = Peca("escola", 66, 57, "menor", sala="igreja", alvo=-20.5, eco=.9)
    p.sec("A", "1 6 3 7 4 1 2d 5M").sec("B", "1 6 3 7 4 5M 1 1").sec("C", "6 7 1 1 4 6 5M 5M"); p.forma("A B C B2", A=.8, C=.95, B2=.9)
    a = "8 - - - 5 - - - | 3 - - - . . . . | 5 - 4 - 3 - 2 - | 2 - - - . . . . | 6 - - - 4 - 3 - | 3 - - - 1 - . . | 2 - 3 - 4 - 2 - | 5 - - - - - . . "
    b = "8 - 5 - 3 - 2 - | 1 - 1 - . . . . | 5 - 3 - 2 - 1 - | 0 - - - . . . . | 1 - 1 - 2 - 3 - | 5 - - - 4 - 2 - | 1 - - - - - - - | . . . . . . . ."
    c = "3 - 5 - 8 - 6 - | 7 - - - 9 - 7 - | 8 - - - 10 - 9 - | 8 - - - 5 - . . | 6 - 8 - 11 - 10 - | 8 - - - 6 - 3 - | #7 - - - 5 - 2 - | 5 - - - - - . ."
    p.v("A", "piano", 0, a, oit=1, pan=-.05).v("B", "celesta", 0, b, oit=1, pan=.1).v("C", "violoncelo", 0, c, oit=0, cam="melodia").v("B2", "piano", 0, b, oit=1, pan=-.05).v("B2", "assobio", -8, "1 1 2 3 5 - - - | . . . . . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="melodia", pan=.3)
    p.v("*", "cordas", -9, "[1 3 5] - - - - - - -", rel=True, oit=0).v("*", "piano", -11, "1 . . . 5 . . .", rel=True, oit=-1, pan=.2).v("C B2", "coro", -13, "[1 5] - - - - - - -", rel=True, oit=1).v("*", "tique", -19, "x.o.x.o.", pan=.5).v("C", "timpano", -16, "1 . . . . . . .", rel=True, oit=-1, cam="ritmo")
    return p


def lembranca(): # o tema da Una inteiro, sem ninguém por perto: é a música das memórias
    p = Peca("lembranca", 72, 67, "maior", sala="palco", alvo=-20)
    p.sec("A", "1 6 4 5 1 3m 4 5").sec("B", "6 3m 4 1 2 1 4 5").sec("F", "4 5 1 1", .8); p.forma("A B A2 F", A=.8)
    a = "1 1 2 3 5 - - - | 8 - - - - - . . | 1 1 2 3 6 - - - | 5 - - - - - . . | 1 1 2 3 5 - 8 - | 7 - - - 5 - - . | 6 - 5 - 4 - 3 - | 2 - - - - - . ."
    b = "3 - 5 - 6 - - - | 7 - 5 - 3 - - . | 4 - 6 - 8 - - - | 5 - - - 3 - - . | 4 - 4 3 2 - 4 - | 3 - 5 - 8 - - . | 9 - 8 - 6 - 4 - | 5 - - - - - . ."
    p.v("A", "assobio", 0, a, oit=1, cam="melodia").v("B", "violino", 0, b, oit=0, cam="melodia", pan=-.1).v("A2", "assobio", 0, a, oit=1, cam="melodia").v("A2", "violoncelo", -5, "5 - - - - - 3 - | 3 - - - - - 1 - | 1 - - - - - 3 - | 2 - - - - - . . | 3 - - - 5 - - - | 5 - - - 3 - - - | 4 - - - 1 - - - | 0 - - - - - . .", oit=-1, pan=-.25).v("F", "caixinha", 0, "1 1 2 3 5 - - - | . . . . . . . . | 8 - - - - - - - | . . . . . . . .", oit=1, cam="melodia")
    p.v("*", "piano", -7, "1 5 8 10 12 10 8 5", rel=True, oit=-1, pan=.15).v("B A2", "cordas", -12, "[1 5 10] - - - - - - -", rel=True, oit=-1).v("*", "contrabaixo", -8, "1 - - - - - - .", rel=True, oit=-2)
    return p

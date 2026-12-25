"""Título, lutas comuns, perigo: o que não é de lugar nenhum.

O tema da Una é 1 1 2 3 5 8: um mais um, e daí em diante. Está em quase tudo. O instrumento dela é o assobio, e só dela.
"""
from partitura import Peca
import levadas as L

UNA = "1 1 2 3 5 - 8 -"


def titulo():
    p = Peca("titulo", 100, 55, "maior", sala="palco", balanco=.06, grade=4)
    p.sec("I", "1 4 1 5", .7).sec("A", "1 6 1 5 4 1 2 5").sec("B", "1 6 4 5M7 4 2 5 1").sec("C", "6 3M 6 1 4 1 2M 5").sec("F", "4 5 1 1", .75)
    p.forma("I A B C A2 B2 F", A=.85, B=1., C=.8, B2=1.12)
    a = "1 1 2 3 5 - 8 - | 7 - 5 - 6 - - . | 1 1 2 3 5 - 8 - | 9 - 8 - 5 - - . | 6 6 5 3 4 - 6 - | 5 - 3 - 1 - - . | 2 2 3 4 6 - 5 4 | 5 - - - . . . ."
    b = "8 8 9 10 12 - 10 - | 9 - 8 - 6 - - . | 4 4 5 6 8 - 9 - | 9 - 7 - 5 - - - | 6 8 6 5 4 - 3 - | 2 3 4 6 5 - 4 - | 2 - 3 - 4 - 2 - | 1 - - - . . . ."
    c = "6 - 8 - 10 - 9 8 | 7 - - #5 3 - . . | 6 - 8 - 13 - 12 10 | 12 - 10 - 8 - . . | 9 - 8 - 6 - 4 - | 5 - 8 - 10 - 8 - | 9 - 6 - #4 - 6 - | 7 - 9 - 5 - . ."
    p.v("I", "assobio", 0, "1 1 2 3 5 - 8 - | - - - - 6 - - - | 1 1 2 3 5 - 8 - | 9 - - - - - . .", oit=2, cam="melodia").v("I F", "viola", -7, "1 5 8 10 12 10 8 5", rel=True, passos=2)
    p.v("A*", "viola", 0, a, oit=1, pan=-.08).v("B*", "viola", -1, b, oit=1, pan=-.08).v("B*", "violino", -5, b, oit=1, pan=.25, cam="melodia").v("C", "clarinete", 0, c, oit=1, pan=.1).v("A2", "flauta", -6, a, oit=2, pan=.25, cam="melodia")
    p.v("F", "assobio", 0, "1 1 2 3 5 - - - | 7 - - - 9 - - - | 8 - - - - - - - | . . . . . . . .", oit=2, cam="melodia").v("F", "violoncelo", -5, "4 - - - 6 - - - | 2 - - - 5 - - - | 1 - - - - - - - | - - - - . . . .", oit=0)
    p.v("A* B* C", "violao", -9, "1 . [3 5 8] . 1 [3 5 8] . [3 5 8] | 1 . [3 5 8] [3 5 8] . [3 5 8] . [3 5 8]", rel=True, pan=.3).v("A2 B*", "cavaco", -13, ". [3 5 8] [3 5 8] . . [3 5 8] . [3 5 8] | [3 5 8] . [3 5 8] . . [3 5 8] [3 5 8] .", rel=True, oit=1, pan=-.45)
    p.v("A* B* C", "baixo", -4, "1 - . 1 5 - 1 .| 1 - . 5 1 - . >", rel=True, oit=-1).v("I F", "baixo", -6, "1 - - - 5 - - -", rel=True, oit=-1)
    p.v("C B2 F", "cordas", -10, "[1 5 10] - - - - - - -", rel=True, oit=0).v("B2", "violoncelo", -7, "3 - - - 5 - 3 - | 3 - - - 1 - 3 -", rel=True, oit=0, pan=-.3)
    p.v("A B* A2", "carrilhao", -17, ". . . . . . . . | . . . . 13 12 10 8 | . . . . . . . . | . . . . 12 11 9 5", oit=2, pan=.5)
    L.choro(p, "A* C", 1); L.samba(p, "B*", 0, cheio=False); p.v("A* B* C", "lapis", -14, "g.x.g.xx", pan=-.35)
    return p


def perigo():
    p = Peca("perigo", 108, 50, "frigia", sala="porao", alvo=-17.5)
    p.sec("A", "1 1 2 1 1 1 2 5d").sec("B", "6 6 4 4 2 2 5d 5M")
    p.forma("A B A2 B2", A=.85, B=.95, A2=1., B2=1.12)
    L.maquina(p, "*", 2); p.v("*", "timpano", -5, "1 . . . . . 1 . | 1 . . 1 . . 1 .", rel=True, oit=-1, cam="ritmo").v("A2 B2", "surdo", -7, "x..x..x.x..x..xx", 4)
    p.v("*", "contrabaixo", -4, "1' . 1' 1' . 1' 1' . | 1' . 1' 1' . 1' 5' .", rel=True, oit=-1).v("*", "pulso", -9, "1 1 1 1 1 1 1 1 | 1 1 1 1 1 1 2 2", oit=1, curto=.35, pan=.35)
    p.v("*", "tremulo", -9, "[1 5] - - - - - - -", rel=True, oit=-1).v("A", "clarinete", 0, "1 - - - 2 - 1 - | 5 - - - - - . . | 6 - - 5 4 - 2 - | 3 - - - - - . . | 1 - - - 2 - 1 - | 8 - - - 7 - 5 - | 6 - - - 4 - 2 - | 1 - - - . . . .", oit=1)
    p.v("B B2", "trompa", 0, "8 - - - 6 - 3 - | 8 - - 7 6 - - . | 6 - - - 4 - 1 - | 4 - - 3 1 - - . | 4 - - 3 2 - 4 - | 6 - - - 2 - - . | 5 - 7 - 9 - 7 - | #7 - - - 5 - . .", oit=0, cam="melodia")
    p.v("A2", "violino", 0, "1 - - - 2 - 1 - | 5 - - - - - . . | 6 - - 5 4 - 2 - | 3 - - - - - . . | 8 - - 7 8 - 9 - | 10 - - 8 7 - 5 - | 6 - - - 4 - 2 - | 1 - - - . . . .", oit=1, cam="melodia").v("B2", "violino", -4, "10t - - - 8t - - - | 10t - - - 8t - - -", oit=1, cam="melodia", ate=4)
    p.v("A2 B2", "regua", -8, "1 . . . . . . . | . . . . . . . . | 2 . . . . . . . | . . . . 1 . . .", oit=0, pan=-.25)
    return p


def _corpo_luta(p, sola="sanfona"):
    """Camadas que o jogo acende: quem está de pé toca, e o aperto entra quando alguém está por um fio."""
    p.v("*", "assobio", -2, "1 1 2 3 5 - 8 - | . . . . . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una", pan=.2)
    p.v("*", "viola", -3, "1 3 5 8 10 8 5 3 | [1 5 8]' . [1 5 8]' [3 5 8]t - - - .", rel=True, oit=1, cam="cinco", pan=-.35)
    p.v("*", "tuba", -2, "1 . 5' . 1 . 5' . | 1 . 5' . 1 3 5 >", rel=True, oit=-1, cam="treze", pan=.25).v("*", "trombone", -7, ". 5' . 5' . 5' . 5' | . 5' . 5' . . . .", rel=True, oit=0, cam="treze", pan=.4)
    p.v("*", "timpano", -4, "1 . 1 1 . 1 1 . ", rel=True, oit=-1, cam="aperto").v("*", "tremulo", -6, "[1 5 8] - - - - - - -", rel=True, oit=1, cam="aperto").v("*", "tique", -9, "xoxoxoxo", cam="aperto", pan=.5)


def luta(): # baião de briga
    p = Peca("luta", 136, 57, "nordestina", sala="bar", alvo=-15.5)
    p.sec("A", "1 1 1 2 1 2 2 1").sec("B", "6 5m 6 5m 2 2 5m 1").sec("C", "1 1 b7 b7 4M 4M 1 1").sec("D", "6 6 2 2 5m 5m 1 1")
    p.forma("A A2 B C D A3 B2", A=.9, A2=1., C=.85, D=.95, A3=1.05, B2=1.1)
    a = "1 1 2 3 5 . 4 3 | 5 4 3 2 3 - - . | 1 1 2 3 5 . 6 5 | 7 6 5 4 6 - - . | 8 . 8 7 . 6 5 . | 7 . 7 6 . 5 4 . | 6 5 4 3 5 4 3 2 | 1 . 1 . 1 - . ."
    a2 = "8 8 9 10 12 . 11 10 | 12 11 10 9 10 - - . | 8 8 9 10 12 . 13 12 | 14 13 12 11 13 - - . | 12 . 12 10 . 9 8 . | 11 . 11 9 . 8 6 . | 6 8 9 8 6 5 4 2 | 1 . 5 . 8 - . ."
    b = "3 - 3 4 3 - 1 . | 2 - 2 b3 2 - 0 . | 3 - 3 4 3 - 1 . | 2 b3 4 5 7 - 5 . | 6 . 6 4 . 6 8 . | 9 . 8 . 6 . 4 . | 5 5 7 5 4 4 b3 2 | 1 1 2 3 5 - 8 -"
    c = "5! . 5 6 7 . 8 . | 7 6 5 . 3 - . . | 4! . 4 5 b6 . 7 . | 6 5 b4 . 2 - . . | b4 . 6 . 8 . 6 . | 9 8 6 . b4 - . . | 5 . 3 . 1 . 3 . | 5 - - - . . . ."
    d = "10 - 9 8 6 - 5 6 | 8 - 6 5 3 - . . | 9 - 8 6 #4 - 6 8 | 9 - - - 11 - . . | 9 - 7 5 9 - 7 5 | 11 - 9 7 5 - . . | 8 7 8 5 6 5 3 2 | 1 . 1 1 1 . . ."
    p.v("A A3", "sanfona", 0, a, oit=1, pan=-.1, curto=.85).v("A2", "rabeca", 0, a2, oit=0, pan=.05).v("A2", "pife", -7, a, oit=2, pan=-.3, cam="melodia").v("B*", "sanfona", 0, b, oit=1, pan=-.1, curto=.88)
    p.v("A3", "rabeca", -5, a, oit=1, pan=.35, cam="melodia").v("B2", "pife", -6, b, oit=2, pan=.35, cam="melodia").v("C", "guitarraSuja", -1, c, oit=0, pan=.1, curto=.8, cam="melodia").v("D", "sanfona", 0, d, oit=1, pan=-.1).v("D", "trompete", -5, "3 - - - 5 - - - | 3 - - - - - . .", rel=True, oit=1, pan=.3)
    p.v("* -C", "violao", -8, "[1 5 8]' . . [3 5 8]' . . [3 5 8]' . ", rel=True, oit=0, pan=.38).v("C", "abafada", -7, "1 1 1 5 1 1 5 1", rel=True, oit=0, pan=-.38).v("C", "abafada", -9, "5 1 1 1 5 1 1 1", rel=True, oit=0, pan=.38)
    p.v("*", "baixoEletrico", -4, "1 . . 1 . . 5 . | 1 . . 1 . 5 1 >", rel=True, oit=-1)
    p.v("A2 A3 B2", "metais", -8, "[1 3 5]! . . . . . . . | . . . . . . [1 3 5]' [1 3 5]'", rel=True, oit=1, pan=-.35)
    L.baiao(p, "*", 1); p.v("A2 B* D A3", "caixa", -10, "....x..o....x.oo", 4, pan=.1, vira="..x.x.xxx.xxxxxx").v("C", "tom", -8, "x..x..b.x..xb.c.", 4).v("A2 C A3 B2", "prato", -11, "x....... | ........ | ........ | ........")
    _corpo_luta(p); return p


def chefe(): # quem manda aqui
    p = Peca("chefe", 148, 52, "harmonica", sala="salao", alvo=-15)
    p.sec("A", "1 1 4 5 1 1 6 5").sec("B", "4 4 1 1 2d 5 1 5").sec("C", "6 6 3M 3M 4 4 5 5").sec("P", "1 1 1 5", .7)
    p.forma("P A A2 B C A3 B2", A=.9, A2=1., C=.88, A3=1.06, B2=1.12)
    a = "1 . 2 . 3 . 4 . | 5 - - - 5 . . . | 4 . 5 . 6 . b7 . | 8 - - - 7 . 5 . | 1 . 2 . 3 . 4 . | 5 - - - 8 . . . | 6 . 8 . 10 . 8 . | 7 - 6 - 5 - . ."
    b = "8 8 9 10 11 - 13 - | 11 - 9 - 8 - 6 . | 8 8 9 10 12 - 15 - | 12 - 10 - 8 - - . | 9 9 11 13 11 - 9 - | 7 - 9 - 11 - 9 - | 8 - 7 - 8 - 5 - | 7 - - - - - . ."
    c = "10 - - 8 10 - 13 - | 12 - 10 - 8 - . . | b14 - - 12 9 - b7 9 | 10 - - - b7 - . . | 11 - - 10 8 - 6 - | 8 - 11 - 13 - 11 - | 12 - 11 - 9 - 7 - | 5 - 7 - 9 - 11 -"
    p.v("A A3", "metais", 0, a, oit=1, cam="melodia", pan=-.05).v("A2", "violino", 0, a, oit=1, cam="melodia", pan=-.2).v("A2", "metais", -4, "8 . . . . . 8 . | 8 . . 7 . . 5 .", oit=0, pan=.25).v("A3", "violino", -4, a, oit=2, pan=.25, cam="melodia")
    p.v("B*", "violino", 0, b, oit=0, pan=-.15, cam="melodia").v("B2", "trompete", -3, b, oit=0, pan=.2, cam="melodia").v("C", "trompa", 0, c, oit=0, cam="melodia").v("C", "coro", -6, "[1 3 5] - - - - - - -", rel=True, oit=1)
    p.v("P", "regua", -2, "1 . . . . . . . | . . . . 1 . . . | 1 . . . . . . . | 1 . 1 . 5 . . .", rel=True, oit=0, cam="melodia").v("*", "cordasVivas", -7, "[1 5]' [1 5]' [3 8]' [1 5]' [1 5]' [3 8]' [1 5]' [1 5]'", rel=True, oit=0, pan=.2)
    p.v("*", "contrabaixo", -5, "1' 1' . 1' 1' . 1' 5'", rel=True, oit=-1).v("*", "baixoEletrico", -7, "1 1 . 1 1 . 1 5 | 1 1 . 1 1 . 5 >", rel=True, oit=-1).v("A* B* C", "orgao", -13, "[1 3 5]' . . [1 3 5]' . . [1 3 5]' .", rel=True, oit=1, pan=.4)
    p.v("*", "bumbao", -6, "x...x... | x...x.xx").v("*", "timpano", -7, "1 . . . . . 5 . | 1 . . 1 . . 5 5", rel=True, oit=-1, cam="ritmo").v("A* B* C", "caixaClara", -9, "..g.x.ggo.g.x.xg", 4, pan=.1, vira="x.xxx.xxx.xxxxxx").v("*", "lapis", -12, "xoxxoxxo", pan=.4).v("A* B* C", "prato", -11, "x....... | ........ | ........ | ........")
    p.v("*", "coro", -4, "[1 5 8] - - - - - - -", rel=True, oit=1, cam="aperto").v("*", "tremulo", -6, "[1 5 8] - - - - - - -", rel=True, oit=1, cam="aperto").v("*", "assobio", -2, ". . . . . . . . | 1 1 2 3 5 - 8 - | . . . . . . . . | . . . . . . . .", oit=2, cam="una", pan=.2)
    p.v("*", "viola", -3, "1 3 5 8 5 3 1 3 | 1 3 5 8 [1 5 8]t - - .", rel=True, oit=1, cam="cinco", pan=-.35).v("*", "tuba", -2, "1 . 5' . 1 . 5' . | 1 . 5' . 1 3 5 >", rel=True, oit=-1, cam="treze", pan=.25)
    L.virada(p)
    return p


def fuga(): # frevo de quem deve
    p = Peca("fuga", 168, 57, "harmonica", sala="rua", alvo=-15.5)
    p.sec("A", "1 1 5 5 1 1 5 1").sec("B", "4 4 1 1 2d 5 1 5").sec("C", "6 6 3M 3M 6 6 5 5")
    p.forma("A A2 B C A3 B2", A=.92, C=.85, B2=1.1)
    a = "1 2 3 5 4 3 2 3 | 1 . 5 . 8 . 5 . | 7 6 5 4 5 4 2 4 | 5 . 2 . 7 . . . | 1 2 3 5 4 3 2 3 | 5 . 8 . 10 . 8 . | 9 8 7 5 4 2 7 9 | 8 . . 8 8 . . ."
    b = "11 10 9 8 6 8 9 10 | 11 . 8 . 6 . 4 . | 10 9 8 7 5 7 8 9 | 10 . 8 . 5 . 3 . | 6 . 6 5 4 . 4 3 | 2 4 7 9 11 9 7 5 | 8 7 8 5 3 5 1 3 | 5 . 7 . 5 . . ."
    c = "10 - - 9 8 - 6 - | 8 - 10 - 13 - . . | 12 - - 10 9 - b7 - | 9 - b7 - 5 - . . | 10 - - 9 8 - 6 - | 8 - 10 - 13 - . . | 12 - 11 - 9 - 11 - | 12 . 12 . 12 . . ."
    p.v("A A3", "clarinete", 0, a, oit=1, pan=-.15, curto=.7).v("A2", "saxAlto", 0, a, oit=0, pan=.1, curto=.75).v("A2 A3", "flautim", -6, a, oit=2, pan=.3, cam="melodia", curto=.7).v("B*", "clarinete", 0, b, oit=1, pan=-.15, curto=.7).v("B*", "trombone", -5, "4 - - - 6 - - - | 8 - - - 6 - 4 - | 3 - - - 5 - - - | 8 - - - 5 - - - | 6 - - - 4 - - - | 7 - - - 5 - - - | 3 - - - 1 - - - | 5 - - - . . . .", oit=0, pan=.35)
    p.v("C", "trompete", -1, c, oit=0, cam="melodia").v("C", "clarinete", -8, "1 3 5 3 8 5 3 5", rel=True, oit=1, pan=-.4, curto=.6)
    p.v("*", "metais", -8, ". . [3 5 8]' . . [3 5 8]' . . | [3 5 8]' . . [3 5 8]' . . [3 5 8]' .", rel=True, oit=1, pan=.25).v("*", "banjo", -11, ". [3 5 8]' . [3 5 8]' . [3 5 8]' . [3 5 8]'", rel=True, oit=1, pan=-.4).v("*", "tuba", -5, "1' . 5' . 1' . 5' . | 1' . 5' . 1' . 5' >", rel=True, oit=-1)
    L.frevo(p, "*", 1); p.v("A* B* C", "prato", -12, "x....... | ........ | ........ | ........").v("A2 B2", "estalo", -13, "..x...x.", pan=.5)
    p.v("*", "assobio", -1, ". . . . . . . . | . . . . . . . . | 1 1 2 3 5 - 8 - | . . . . . . . .", oit=2, cam="una", pan=.2).v("*", "timpano", -4, "1 . . 1 . . 1 .", rel=True, oit=-1, cam="perigo").v("*", "tremulo", -5, "[1 5] - - - - - - -", rel=True, oit=1, cam="perigo")
    return p


def corrida(): # galope em cima de um colchão
    p = Peca("corrida", 184, 60, "mixolidia", sala="rua", alvo=-15)
    p.sec("A", "1 1 4 1 5m 4 1 5m").sec("B", "1 1 4 1 7M 5m 1 1").sec("C", "6 6 2 2 4 4 5M 5M")
    p.forma("A A2 B C A3 B2", C=.88, B2=1.1)
    a = "5 . 5 5 6 . 5 . | 3 . 1 . 3 . 5 . | 8 . 8 8 9 . 8 . | 5 . 3 . 5 - . . | 9 . 9 9 11 . 9 . | 8 . 6 . 4 . 6 . | 5 5 3 3 1 1 3 3 | 2 . 5 . 5 . . ."
    b = "10 . 10 9 8 . 5 . | 10 . 10 9 8 . 5 . | 11 . 11 10 8 . 6 . | 10 9 8 7 5 . 3 . | 7 . 9 . 7 . 4 . | 5 . 7 . 9 . 11 . | 1 1 2 3 5 . 8 . | 8 . 8 . 8 . . ."
    c = "8 - - 6 10 - - 8 | 13 - - - 12 - 10 - | 9 - - 6 11 - - 9 | 13 - - - 11 - 9 - | 8 - - 6 11 - - 8 | 13 - 11 - 8 - 6 - | 7 - 9 - 12 - 9 - | #7 - 9 - 12 - - ."
    p.v("A A3", "sanfona", 0, a, oit=1, pan=-.12, curto=.75).v("A2", "banjo", 0, a, oit=1, pan=.12).v("A2", "sanfona", -7, a, oit=1, pan=-.3, curto=.7).v("B*", "sanfona", 0, b, oit=1, pan=-.12, curto=.75).v("B2 A3", "trompete", -5, "8 - - - 10 - - - | 8 - - - - - . .", oit=0, pan=.3).v("C", "trompete", 0, c, oit=0, cam="melodia")
    p.v("*", "viola", -7, "[1 5 8]' . [3 5 8]' [3 5 8]' [1 5 8]' . [3 5 8]' .", rel=True, oit=0, pan=.35).v("*", "baixo", -4, "1 . 5 . 1 . 5 . | 1 . 5 . 1 . 5 >", rel=True, oit=-1).v("C B2", "cordasVivas", -9, "[1 3 5 8] - - - - - - -", rel=True, oit=1)
    p.v("*", "bumbo", -6, "x...x...").v("*", "caixa", -8, "g.x.gxx.g.x.gxxo", 4, vira="x.xxx.xxx.xxxxxx").v("*", "bloco", -11, "x.xxb.xxx.xxb.bb", 4, pan=-.4).v("*", "pandeiro", -14, "xogxxogxxogxxogx", 4, pan=.45).v("A* B* C", "prato", -12, "x....... | ........ | ........ | ........")
    p.v("*", "timpano", -4, "1 . 1 1 . 1 1 .", rel=True, oit=-1, cam="aperto").v("*", "tremulo", -5, "[1 5 8] - - - - - - -", rel=True, oit=1, cam="aperto").v("*", "assobio", -1, ". . . . . . . . | . . . . . . . . | 1 1 2 3 5 - 8 - | . . . . . . . .", oit=2, cam="una", pan=.2)
    return p


def valsa():
    p = Peca("valsa", 132, 62, "maior", tempos=3, sala="salao")
    p.sec("A", "1 1 5 5 5 5 1 1 1 1 4 4 2 5 1 1").sec("B", "4 4 1 1 2 5 1 1 4 4 1 6M7 2 5 1 1").sec("C", "6 6 3M 3M 6 6 1 1 4 4 1 1 2M 2M 5 5")
    p.forma("A B C A2 B2", A=.85, C=.85, B2=1.12)
    a = "1 1 2 | 3 - 5 | 5 - - | 4 - . | 2 2 4 | 5 - 7 | 8 - - | 5 - . | 1 1 2 | 3 - 5 | 8 - - | 6 - . | 4 - 6 | 7 - 5 | 8 - - | - - ."
    b = "10 - 8 | 6 - - | 9 - 8 | 5 - - | 6 - 4 | 2 - 4 | 3 - - | - - . | 8 8 9 | 10 - 8 | 5 5 #6 | 8 - #6 | 4 - 6 | 7 - 9 | 8 - - | - - ."
    c = "10 - 8 | 6 - 8 | 7 - - | #5 - 3 | 10 - 8 | 13 - 10 | 12 - - | 10 - . | 11 - 9 | 8 - 6 | 10 - 8 | 5 - 8 | 9 - 6 | #4 - 6 | 7 - 9 | 5 - ."
    p.v("A", "viola", 0, a, 1, oit=1).v("B", "acordeao", 0, b, 1, oit=1).v("C", "clarinete", 0, c, 1, oit=1).v("A2", "acordeao", 0, a, 1, oit=1).v("A2", "violino", -5, "5 - - | - - - | 7 - - | - - - | 4 - - | - - - | 5 - - | - - - | 5 - - | - - - | 6 - - | - - - | 6 - - | 5 - - | 3 - - | - - -", 1, oit=0, pan=.3).v("B2", "violino", 0, b, 1, oit=1, cam="melodia").v("B2", "acordeao", -4, b, 1, oit=1, pan=-.3, cam="melodia")
    p.v("*", "violao", -9, ". [3 5 8] [3 5 8]", 1, rel=True, pan=.3, curto=.7).v("*", "baixo", -5, "1 - . | 5 - .", 1, rel=True, oit=-1).v("B* C A2", "cordas", -11, "[1 3 5] - -", 1, rel=True, oit=1, pan=-.35)
    p.v("B* A2", "pandeiro", -15, "x.gog.", pan=-.4).v("B* A2", "caixinha", -13, ". . . | . . 12 | . . . | . 13 .", 1, oit=1, pan=.5).v("A2 B*", "bumbo", -12, "x..", 1).v("B2", "palma", -14, "... | ..x", 1, pan=.4)
    p.v("A* B2", "assobio", -2, ". . . | . . . | . . . | . . . | . . . | . . . | 1 1 2 | 3 - 5 | 8 - - | - - . | . . . | . . . | . . . | . . . | . . . | . . .", 1, oit=2, cam="una", pan=.2)
    return p

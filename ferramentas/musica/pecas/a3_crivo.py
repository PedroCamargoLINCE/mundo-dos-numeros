"""Ato 3: O Crivo. Os primos são 2 3 5 7, e a bateria deles só bate nas casas primas do compasso: 2, 3, 5, 7, 11 e 13."""
from partitura import Peca
import levadas as L

CRIVADO = ".xx.x.x...x.x..."


def _luta(p, cinco=True):
    """as camadas de quem está de pé, e a do aperto"""
    if cinco: p.v("*", "viola", -3, "1 3 5 8 10 8 5 3 | [1 5 8]' . [1 5 8]' [3 5 8]t - - - .", rel=True, oit=1, cam="cinco", pan=-.35)
    p.v("*", "tuba", -2, "1 . 5' . 1 . 5' . | 1 . 5' . 1 3 5 >", rel=True, oit=-1, cam="treze", pan=.25).v("*", "timpano", -4, "1 . 1 1 . 1 1 .", rel=True, oit=-1, cam="aperto").v("*", "tremulo", -6, "[1 5 8] - - - - - - -", rel=True, oit=1, cam="aperto")


def baixa(): # samba de quem não foi convidado
    p = Peca("baixa", 98, 57, "harmonica", sala="rua", alvo=-17, balanco=.05, grade=4)
    p.sec("A", "1 1 4 5 1 6 5 1").sec("B", "4 1 5 1 4 1 2d/5 1").sec("C", "6 b7 b3 b3 4 1 2M 5".replace("b7", "5m7").replace("b3", "3M")).sec("P", "1 6 2d 5"); p.forma("P A B A2 C B2", P=.72, A=.86, C=.9, B2=1.12)
    a = "5 - . 5 6 5 3 . | 1 - - . . 1 2 3 | 4 - . 4 6 8 6 . | 5 - - - . . . . | 5 - . 5 8 b7 5 . | 6 - - 8 6 . 3 . | 2 . 4 . 7 . 5 . | 1 - - - . . . . "
    b = "8 . 8 6 . 4 6 . | 8 - 5 - 3 - . . | 7 . 7 5 . 4 2 . | 3 - 5 - 8 - . . | 9 . 8 6 . 4 6 . | 8 . 5 3 . 1 3 . | 4 . 4 6 5 . 4 2 | 1 - - - . . . ."
    c = "10 - . 8 6 . 8 . | 9 - - 7 5 . . . | b7 - . 5 3 . 5 . | b7 - - - . . . . | 8 - . 6 4 . 6 8 | 10 - - 8 5 . . . | 9 . 8 . #6 . #4 . | 5 - 7 - 9 - . ."
    p.v("P", "cavaco", -2, "[1 3 5]' . [1 3 5] [3 5 8]' . [1 3 5]' [3 5 8] .", rel=True, oit=1, cam="melodia", pan=-.2).v("A", "clarinete", 0, a, oit=0, curto=.9).v("B*", "viola", 0, b, oit=1, pan=.08).v("A2", "trombone", 0, a, oit=0, cam="melodia").v("A2", "flauta", -7, "8 5 3 5 8 5 3 5 | 8 . . . 8 9 10 .", rel=True, oit=1, pan=.35).v("C", "clarinete", 0, c, oit=0).v("B2", "clarinete", -5, "3 - - - 5 - - - | 5 - - - 3 - - .", rel=True, oit=1, pan=-.3).v("B2", "vozes", -5, b, oit=1, pan=.2, cam="melodia")
    p.v("*", "violao", -9, "1 . . [3 5 8] . . 1 . [3 5 8] . . 1 . [3 5 8] . . | 1 . . [3 5 8] . 1 . . [3 5 8] . . 1 . . [3 5 8] .", 4, rel=True, oit=0, pan=.35).v("A* B* C", "cavaco", -13, "[1 3 5]' . [1 3 5]' [1 3 5]' . [1 3 5]' . [1 3 5]' [1 3 5]' . [1 3 5]' [1 3 5]' . [1 3 5]' [1 3 5]' .", 4, rel=True, oit=1, pan=-.45).v("*", "baixo", -4, "1 . . 1 5 . . 5 | 1 . . 5 1 . . >", rel=True, oit=-1)
    L.samba(p, "A* B* C", 1); p.v("P", "pandeiro", -11, "xogxxogxxogxxogx", 4, pan=-.4).v("P", "mesa", -10, "..x...x. | ..x..xx."); p.v("B* A2", "cuica", -15, "x..o.x..x..o.xo.", 4, pan=.55); L.perigo(p)
    p.v("A*", "assobio", -3, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . 1 1 2 3 5 -", oit=2, cam="una", pan=.2); return p


def crivo(): # a cidade de noite: tango que anda encostado na parede
    p = Peca("crivo", 84, 50, "harmonica", sala="salao", alvo=-18)
    p.sec("A", "1 1 4 5 1 6 2d/5 1").sec("B", "4 4 1 1 6 4 5 1").sec("C", "6 6 3M 3M 2d 2d 5 5"); p.forma("A B A2 C B2", A=.85, C=.9, B2=1.1)
    a = "2 3 5 7 8 - . . | 8 - - 7 5 - - . | 6 - 4 . 2 - 4 . | 5 - - - - - . . | 2 3 5 7 8 - . . | 10 - - 8 6 - - . | 4 . 6 . 7 . 5 . | 1 - - - - - . . "
    b = "4 6 8 11 - - . . | 11 - 10 8 6 - - . | 3 5 8 10 - - . . | 10 - 9 8 5 - - . | 6 8 10 13 - - . . | 11 - 10 - 8 - 6 - | 7 - 5 - 4 - 2 - | 1 - - - . . . ."
    c = "13 - 12 10 8 - - 6 | 8 - - 10 6 - . . | 12 - 10 b7 5 - - 3 | 5 - - b7 3 - . . | 11 - 9 8 6 - - 4 | 6 - - 8 4 - . . | 7 - 9 - 11 - 9 - | #10 - 9 - 7 - 5 -".replace("#10", "11")
    p.v("A", "bandoneon", 0, a, oit=1, pan=-.08).v("B", "violino", 0, b, oit=1, pan=.05, cam="melodia").v("A2", "piano", 0, a, oit=2, pan=.1, cam="melodia").v("A2", "bandoneon", -6, "5 - - - 3 - - - | 5 - - - - - . .", rel=True, oit=1, pan=-.3).v("C", "violoncelo", 0, c, oit=0, cam="melodia").v("B2", "bandoneon", 0, b, oit=1, pan=-.1).v("B2", "violino", -3, b, oit=2, pan=.25, cam="melodia")
    p.v("*", "piano", -7, "1' . . [5 8 10]' . . [5 8 10]' . | 1' . . [5 8 10]' . [5 8 10]' [5 8 10]' .", rel=True, oit=0, pan=.3).v("*", "contrabaixo", -4, "1' - . 1' - . 5' . | 1' - . 1' - . 5' >", rel=True, oit=-1).v("B* C", "cordas", -12, "[1 5 10] - - - - - - -", rel=True, oit=0).v("A2 B2", "pizz", -12, ". 5 . 8 . 10 . 8", rel=True, oit=1, pan=-.4)
    p.v("*", "tique", -13, CRIVADO, 4, pan=-.45).v("*", "bumboSeco", -9, "x..o..x.").v("* -A", "vassourinha", -13, "..x...x. | ..x...xo", pan=.2); L.perigo(p)
    p.v("A*", "assobio", -4, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 1 1 2 3 5 - 8 -", oit=2, cam="una", pan=.25); return p


def arquivo(): # quase nada, em ordem
    p = Peca("arquivo", 62, 60, "dorica", sala="igreja", alvo=-21.5, eco=.8)
    p.sec("A", "1 4 1 5m 6d 4 5m 1".replace("6d", "7")).sec("B", "1 4 7 5m 4 5m 1 1"); p.forma("A B A2", A=.85)
    p.v("A", "piano", 0, "2 - 3 - 5 - 7 - | . . . . . . . . | 7 - 5 - 3 - 2 - | . . . . . . . . | 2 - 4 - 7 - 9 - | 11 - - - . . 13 - | 12 - 9 - 7 - 5 - | 8 - - - . . . .", oit=0, pan=-.1, cam="melodia").v("B", "clarinete", 0, "5 - - - 3 - 2 - | 1 - - - - - . . | 4 - - - 2 - 4 - | 5 - - - - - . . | 6 - - - 8 - 6 - | 5 - - - 2 - 4 - | 3 - - - - - 2 - | 1 - - - - - . .", oit=0).v("A2", "vibrafone", 0, "2 - 3 - 5 - 7 - | . . . . . . . . | 7 - 5 - 3 - 2 - | . . . . . . . . | 2 - 4 - 7 - 9 - | 11 - - - . . 13 - | 12 - 9 - 7 - 5 - | 8 - - - . . . .", oit=0, pan=.1, cam="melodia")
    p.v("*", "cordas", -11, "[1 5 10] - - - - - - -", rel=True, oit=-1).v("*", "contrabaixo", -8, "1 - - - - - . .", rel=True, oit=-2).v("*", "celesta", -13, ". . . . . . . . | . . 12 . . . 10 . | . . . . . . . . | . . 9 . . . 7 .", oit=1, pan=.45)
    p.v("*", "tique", -18, "x...o...", pan=.5).v("*", "lapis", -17, "........ | .....oo. | ........ | ...oooo.", pan=-.5); return p


def cassino(): # quem toca bateria aqui toca em sete
    p = Peca("cassino", 168, 53, "dorica", tempos=7, sala="bar", alvo=-17, balanco=.3)
    p.sec("A", "1 1 4 1 3 2 1 5m").sec("B", "4 4 1 1 2 5M7 1 1").sec("C", "1 b2 1 b2 4 b7 5M7 5M7".replace("b7", "7")); p.forma("A B C A2 B2", A=.88, C=.86, B2=1.08)
    a = "2 - 3 - 5 - 7 - - - 5 . . . | 8 - 7 5 . 5 3 - - - . . . . | 4 - 6 - 8 - 11 - - - 10 - 8 - | 7 - 5 - - - . . . . . . . . | 7 - 5 - 3 - 5 - 7 - 9 - 7 - | 6 . 4 . 2 - 4 - - - . . . . | 8 - 5 . 3 - 1 - - - . . . . | . . . . . . . . 2 4 5 7 9 11 "
    b = "13 - 11 - 8 - 6 - - - . . . . | 11 - 8 - 6 - 4 - - - . . . . | 10 - 8 - 5 - 3 - - - . . . . | . . 1 2 3 5 8 - - - 7 - 5 - | 6 - 4 - 2 - 4 - 6 - 8 - 9 - | #7 . #7 . 9 - 11 - - - 9 - #7 - | 8 - - - - - - - . . . . . . | . . . . . . . . . . . . . ."
    c = "8 . . 7 5 . 3 . 5 - - . . . | b9 . . 8 b6 . 4 . b6 - - . . . | 8 . . 7 5 . 3 . 1 - - . . . | b9 . . 8 b6 . b9 . 11 - - . . . | 11 - 10 - 8 - 6 - 4 - 6 - 8 - | 9 - 7 - 4 - 2 - - - . . . . | #7 - 9 - 11 - 9 - #7 - 5 - 4 - | 5 - - - . . . . . . . . . ."
    p.v("A", "surdina", 0, a, oit=1, pan=-.12, curto=.9, cam="melodia").v("B*", "sax", 0, b, oit=0, pan=.05, cam="melodia").v("C", "pianoBar", 0, c, oit=1, pan=.1, cam="melodia").v("A2", "vibrafone", 0, a, oit=1, pan=.1, cam="melodia").v("A2", "surdina", -7, "3 - - - - - - - - - . . . . | 5 - - - - - - - - - . . . .", rel=True, oit=1, pan=-.35).v("B2", "surdina", -4, b, oit=0, pan=-.3, cam="melodia")
    p.v("* -C", "piano", -9, ". . [3 7 9]' . . . [3 7 9]' . . [3 7 9]' . . [3 7 9]' . | [3 7 9]' . . . [3 7 9]' . . . . [3 7 9]' . . . .", rel=True, oit=0, pan=.35).v("C", "guitarra", -9, "[1 3 7]' . . . [1 3 7]' . . . [1 3 7]' . . . . .", rel=True, oit=0, pan=.35).v("*", "baixo", -4, "1 3 5 6 8 6 5 | 1 5 3 1 5 3 >", 1, rel=True, oit=-1, curto=.95)
    p.v("*", "condução", -12, "x.x.xox.x.x.xo", pan=.3).v("*", "chimbalJazz", -15, "....p.......p.", pan=.2).v("*", "bumboSeco", -11, "x.....x...x...").v("*", "vassourinha", -12, "..g.x.g..g..xg | ..g.x.g.xg..xx", pan=-.15); L_p = "x.x.x.x.x.x.x."; p.v("*", "tique", -12, L_p, pan=-.5, cam="perigo").v("*", "tremulo", -7, "[1 5] - - - - - - - - - - - - -", rel=True, cam="perigo")
    p.v("A*", "assobio", -3, ". . . . . . . . . . . . . . | . . . . . . . . . . . . . . | . . . . . . . . . . . . . . | . . 1 1 2 3 5 - - - 8 - - . | . . . . . . . . . . . . . . | . . . . . . . . . . . . . . | . . . . . . . . . . . . . . | . . . . . . . . . . . . . .", oit=2, cam="una", pan=.2); return p


def cela(): # três por quatro, de costas para a porta
    p = Peca("cela", 70, 55, "menor", tempos=3, sala="porao", alvo=-21, eco=.8)
    p.sec("A", "1 6 4 5m 1 3 7 5M").sec("B", "6 4 1 5m 6 5M 1 1").sec("C", "4 7 3 6 4 1 5M 5M"); p.forma("A B A2 C B2", A=.85)
    a = "5 - - - 3 - | 1 - - - . . | 6 - - 5 4 - | 2 - - - . . | 5 - - - 8 - | 7 - 5 - 3 - | 4 - - - 2 - | 5 - - - . . "
    b = "8 - - - 6 - | 6 - 4 - . . | 5 - - - 3 - | 2 - - - . . | 1 - 1 - 3 - | 2 - 5 - 4 - | 1 - - - - - | . . . . . ."
    c = "6 - 8 - 11 - | 9 - - - 7 - | 7 - 10 - 7 - | 8 - - - 6 - | 6 - 4 - 6 - | 5 - - - 3 - | 2 - 5 - #7 - | 9 - - - . ."
    p.v("A", "violao", 0, a, oit=1, pan=.08, cam="melodia").v("B*", "violao", 0, b, oit=1, pan=.08, cam="melodia").v("A2", "corne", 0, a, oit=0, pan=-.05, cam="melodia").v("C", "violoncelo", 0, c, oit=0, cam="melodia").v("B2", "corne", -5, b, oit=0, pan=-.3, cam="melodia")
    p.v("*", "violao", -7, "1 . 5 8 10 8", rel=True, oit=-1, pan=-.25).v("*", "cordas", -13, "[1 5 10] - - - - -", rel=True, oit=-1).v("*", "contrabaixo", -10, "1 - - - . .", rel=True, oit=-1).v("*", "mesa", -18, "x..... | ......", pan=.5)
    p.v("A2", "assobio", -4, ". . . . . . | . . . . . . | . . . . . . | . . . . . . | 1 1 2 3 5 - | 5 - - - . . | . . . . . . | . . . . . .", oit=2, cam="una", pan=.3); return p


def patio(): # o chão que conta
    p = Peca("patio", 126, 48, "frigia", sala="salao", alvo=-16)
    p.sec("A", "1 1 1 1 2 2 1 1").sec("B", "4m 4m 2 2 1 1 5d 5M").sec("P", "1 1 2 1"); p.forma("P A B P2 A2 B2", P=.75, A=.88, P2=.85, B2=1.12)
    a = "2 3 5 - 4 3 1 - | 1 - - - . . . . | 2 3 5 - 8 7 5 - | 5 - - - . . . . | 6 - - 4 2 - 4 - | 6 - 9 - 6 - . . | 8 - - 7 5 - 3 - | 1 - - - . . . . "
    b = "8 - - - 6 - 4 - | 6 - 8 - 11 - 8 - | 9 - - - 6 - 4 - | 6 - 9 - 13 - . . | 12 - - - 10 - 8 - | 5 - 8 - 10 - 8 - | 9 - 7 - 5 - 7 - | #7 - 9 - 12 - . ."
    p.v("A*", "trompa", 0, a, oit=1, cam="melodia").v("A2", "violino", -3, a, oit=2, pan=-.3, cam="melodia").v("B*", "violoncelo", 0, b, oit=1, cam="melodia").v("B2", "trompete", -2, b, oit=1, pan=.2, cam="melodia").v("B*", "coro", -9, "[1 3 5] - - - - - - -", rel=True, oit=1).v("P*", "regua", -1, ". 2 3 . 5 . 7 . . . 11 . 13 . . . | . . . . . . . . . . . . . . . . | . 2 3 . 5 . 7 . . . 6 . 5 . . . | . . . . . . . . . . . . . . . .", 4, oit=1, pan=.3, cam="melodia")
    p.v("*", "cordasVivas", -9, "1' . 1' . 1' . 1' 1' | 1' . 1' . 3' . 2' .", rel=True, oit=1, pan=-.3).v("*", "contrabaixo", -5, "1' . . 1' . . 1' .", rel=True, oit=0).v("*", "baixoEletrico", -7, "1 . . 1 . . 1 . | 1 . . 1 . . 5 >", rel=True, oit=0)
    p.v("*", "bumbao", -5, "x..x..x. | x..x..xx").v("*", "caixaClara", -8, CRIVADO, 4, pan=.1).v("*", "tamborim", -13, CRIVADO, 4, pan=-.45).v("*", "tique", -13, "xoxoxoxo", pan=.45).v("A* B*", "prato", -13, "x....... | ........ | ........ | ........").v("B2", "tom", -8, "x..b..c.x..b..c.", 4)
    p.v("*", "timpano", -4, "1 . 1 1 . 1 1 .", rel=True, oit=0, cam="perigo").v("*", "tremulo", -5, "[1 5 8] - - - - - - -", rel=True, oit=2, cam="perigo"); return p


CANTIGA = "5 - 3 - 5 6 - 5 - 3 - 1 - | 4 - 6 - 8 6 - 5 - 4 - 1 - | 3 - 6 - 8 6 - 5 - 6 - 3 - | 4 - 2 - 5 4 - 2 - 0 - 2 - |5 - 3 - 5 6 - 5 - 3 - 1 - | 4 - 6 - 8 10 - 8 - 8 - 6 - | 5 - 7 - 9 7 - 7 - 5 - 4 - | 3 - 2 - 1 1 - - - - - - -"


def ninar(): # sete notas em treze tempos: nunca acerta, e por isso ninguém esquece
    p = Peca("ninar", 108, 60, "maior", tempos=13, sala="palco", alvo=-21.5)
    p.sec("A", "1 4 6 5 1 4 5 1"); p.forma("A A2", A=.85)
    p.v("A", "caixinha", 0, CANTIGA, 1, oit=1, pan=.08).v("A2", "vozes", 0, CANTIGA, 1, oit=0, cam="melodia").v("A2", "caixinha", -5, CANTIGA, 1, oit=1, pan=.3)
    p.v("*", "violao", -7, "1 . . 5 . . 8 . . 5 . . .", 1, rel=True, oit=-1, pan=-.3).v("A2", "cordas", -12, "[1 5 10] - - - - - - - - - - - -", 1, rel=True, oit=-1).v("*", "contrabaixo", -9, "1 - - - - - - - - - - . .", 1, rel=True, oit=-2); return p


def familia(): # os capangas: dois, três, cinco, sete, e a faca
    p = Peca("familia", 148, 52, "harmonica", sala="bar", alvo=-15.5)
    p.sec("A", "1 1 4 1 5 5 1 5").sec("B", "1 6 4 1 2d 5 1 1").sec("C", "6 6 1 1 4 4 5 5"); p.forma("A B C A2 B2", A=.92, C=.86, B2=1.12)
    a = "2 3 5 8 . 7 8 . | 5 . 3 . 1 - . . | 4 6 8 11 . 11 10 . | 8 . 5 . 3 - . . | 9 . 7 . 5 7 9 . | 11 . 9 . 7 - . . | 2 3 5 8 . 7 8 . | 7 7 5 5 4 4 2 2 "
    b = "10 - - 8 5 - 8 . | 10 - - 8 6 - 8 . | 11 - - 10 8 - 6 . | 8 - 5 - 3 - . . | 4 6 9 8 6 4 2 . | 5 7 9 11 9 7 5 . | 1 1 2 3 5 . 8 . | 8 . 5 . 1 . . ."
    c = "8 - 10 - 13 - - 12 | 10 - 8 - 6 - . . | 8 - 10 - 12 - - 10 | 8 - 5 - 3 - . . | 11 - 10 - 8 - - 6 | 4 - 6 - 8 - 11 - | 12 - 11 - 9 - 7 - | 5 - 7 - 9 - . ."
    p.v("A", "bandoneon", 0, a, oit=1, pan=-.15, curto=.85).v("B*", "violino", 0, b, oit=1, pan=.05, cam="melodia").v("C", "trombone", 0, c, oit=0, cam="melodia").v("A2", "bandoneon", 0, a, oit=1, pan=-.15, curto=.85).v("A2", "violino", -4, a, oit=2, pan=.3, cam="melodia", curto=.8).v("B2", "bandoneon", -3, b, oit=1, pan=-.3, cam="melodia")
    p.v("*", "piano", -7, "[1 3 5]' . [1 3 5]' . [1 3 5]' . [1 3 5]' [1 3 5]'", rel=True, oit=0, pan=.3).v("*", "contrabaixo", -5, "1' . 1' . 5' . 5' 7' | 1' . 1' . 5' . 5' >", rel=True, oit=-1).v("*", "baixoEletrico", -8, "1 . 1 . 5 . 5 >", rel=True, oit=-1)
    p.v("*", "bumbo", -6, "x.x.x.x.").v("*", "caixa", -8, "..x...xo | ..x..xx.", pan=.1, vira="x.xx.xxx").v("*", "mesa", -10, "...x..x.", pan=-.4).v("*", "castanhola", -14, CRIVADO, 4, pan=.45).v("*", "prato", -13, "x....... | ........ | ........ | ........")
    p.v("B*", "assobio", -1, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 1 1 2 3 5 - 8 - | - - - - . . . .", oit=2, cam="una", pan=.2); _luta(p); return p


def lutaCrivo(): # briga comum dentro da grade: a cidade inteira assiste e ninguém viu nada
    p = Peca("lutaCrivo", 132, 50, "harmonica", sala="salao", alvo=-15.5)
    p.sec("A", "1 1 2d 5 1 1 5 1").sec("B", "4 5m7 3M 6 4 5 1 5").sec("C", "1 1 6 6 4 4 5 5"); p.forma("A A2 B C A3 B2", A=.9, C=.88, B2=1.12)
    a = "2 3 5' . 7 8' . 5 | 3 - 1 . . 1 2 3 | 4 6 8' . 6 4' . 2 | 5 - 7 - 9 - . . | 2 3 5' . 7 8' . 10 | 12 - 10 . 8 . 5 . | 9 7 5' . 4 2' . 7 | 8 - - . . . . . "
    b = "11 - 10 - 8 - 6 - | 9 - b7 - 5 - 4 5 | b7 - 5 - 3 - 5 b7 | 8 - 6 - 3 - . . | 11 - 10 - 8 - 6 8 | 9 - 11 - 9 - 7 - | 8 7 8 5 6 5 3 2 | 5 - 7 - 9 - . ."
    c = "8 . . 5 . . 8 . | 10 . . 8 . . 5 . | 10 . . 6 . . 10 . | 13 . . 10 . . 8 . | 11 . . 8 . . 11 . | 13 . . 11 . . 8 . | 12 . 11 . 9 . 7 . | 9 . 7 . 5 . 4 ."
    p.v("A A3", "trompete", 0, a, oit=1, pan=-.1, cam="melodia", curto=.85).v("A2", "saxAlto", 0, a, oit=1, pan=.1, cam="melodia", curto=.85).v("A3", "saxAlto", -4, a, oit=1, pan=.3, cam="melodia", curto=.8).v("B*", "bandoneon", 0, b, oit=1, pan=-.05).v("B2", "metais", -4, b, oit=0, pan=.25, cam="melodia").v("C", "piano", 0, c, oit=2, pan=.1, cam="melodia").v("C", "surdina", -5, "1 - - - 3 - - - | 5 - - - - - . .", rel=True, oit=1, pan=-.3)
    p.v("*", "guitarra", -9, ". . [1 3 5]' . . . [1 3 5]' . | . [1 3 5]' . . . [1 3 5]' . .", rel=True, oit=1, pan=.38).v("*", "baixo", -3, "1 5 8 5 1 5 8 5 | 1 3 5 3 1 3 5 >", rel=True, oit=-1).v("B* A2 A3", "metais", -11, "[1 3 5]' . . . . . . . | . . . . . [1 3 5]' [1 3 5]' .", rel=True, oit=1, pan=-.35)
    p.v("*", "bumbo", -7, "x..x..x. | x..x.x..").v("*", "caixa", -8, "..x..gx. | ..x.g.xg", vira="xgxxgxxx").v("*", "chimbal", -14, "x.xxx.xxx.xxx.xa", 4, pan=.3).v("*", "claves", -14, CRIVADO, 4, pan=-.45).v("* -C", "prato", -13, "x....... | ........ | ........ | ........")
    p.v("A*", "assobio", -1, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 1 1 2 3 5 - 8 - | - - - - . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una", pan=.2); _luta(p); return p


def noventaum(): # o mais puro dos puros. A cantiga da caixa de sapato está escondida no meio, e ele não reparou
    p = Peca("noventaum", 156, 50, "harmonica", sala="salao", alvo=-14.8)
    p.sec("A", "1 1 5 1 4 4 5 5").sec("N", "1 4 5 1 1 4 5 1", .82).sec("B", "6 6 3M 3M 4 4 5 5"); p.forma("A A2 N B A3 N2", A=.92, B=1., A3=1.1, N2=.95)
    a = "2 3 5 8 10 . 8 . | 8 . 5 . 3 . 1 . | 2 4 5 7 9 . 11 . | 10 - 8 - 5 - . . | 4 6 8 11 13 . 11 . | 13 . 11 . 8 . 6 . | 7 9 11 9 7 5 4 2 | 5 . 5 . 5 5 . . "
    n = "5 - - 3 - - 5 - | 6 - - 4 - - 3 1 | 2 - - - 4 - - 7 | - - 8 - 5 - 3 - | 5 - - 3 - - 5 - | 6 - - 8 - - 6 - | 5 - 4 - 2 - 0 - | 1 - - - . . . ."
    b = "8 - 10 - 13 - 12 10 | 8 - 6 - 3 - . . | 5 - b7 - 10 - 9 b7 | 5 - 3 - b7 - . . | 6 - 8 - 11 - 13 11 | 8 - 6 - 4 - 6 8 | 9 - 11 - 14 - 12 11 | 9 - 7 - 5 . 5 5"
    p.v("A*", "trompete", 0, a, oit=1, pan=-.2, curto=.8, cam="melodia").v("A*", "orgaoIgreja", -6, a, oit=1, pan=.25, curto=.7).v("A3", "violino", -3, a, oit=2, pan=.3, cam="melodia", curto=.8).v("N", "caixinha", 0, n, oit=2, cam="melodia").v("N2", "vozes", 0, n, oit=1, cam="melodia").v("N2", "caixinha", -5, n, oit=2, pan=.3).v("B", "metais", 0, b, oit=1, cam="melodia").v("N*", "coro", -8, "[1 5] - - - - - - -", rel=True, oit=1)
    p.v("A* B", "cordasVivas", -8, "1' 1' 5' 1' 1' 5' 1' 5'", rel=True, oit=1, pan=.35).v("N*", "tremulo", -11, "[1 5] - - - - - - -", rel=True, oit=0).v("*", "baixoEletrico", -4, "1 1 . 1 . 1 5 7 | 1 1 . 1 . 1 5 >", rel=True, oit=-1).v("A* B", "contrabaixo", -8, "1' 1' . 1' . 1' 5' .", rel=True, oit=-1)
    p.v("A* B N2", "bumbao", -5, "x..x..x. | x..x.xxx").v("N", "bumbao", -9, "x....... | ........").v("A* B N2", "caixaClara", -7, CRIVADO, 4, pan=.1).v("*", "tique", -13, CRIVADO, 4, pan=-.45).v("A* B", "prato", -11, "x....... | ........ | ....x... | ........").v("B A3", "timpano", -7, "1 . . 1 . . 5 5", rel=True, oit=-1, cam="ritmo")
    p.v("A*", "assobio", -1, "1 1 2 3 5 - 8 - | - - - - . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una", pan=.2); _luta(p); L.virada(p); return p


def torre97(): # caixinha de música com a corda quase no fim
    p = Peca("torre97", 104, 58, "harmonica", tempos=3, sala="quarto", alvo=-20.5)
    p.sec("A", "1 1 4 5 1 6 5 1").sec("B", "4 6 1 1 2d 5 1 1").sec("C", "6 6 3M 3M 4 4 5 5"); p.forma("A B A2 C B2", A=.85)
    a = "8 - 7 8 5 - | 3 - - - . . | 6 - 5 6 4 - | 2 - - - . . | 8 - 7 8 10 - | 10 - 8 - 6 - | 7 - 5 - 4 - | 3 - - - . . "
    b = "11 - 10 11 8 - | 6 - - - . . | 10 - 9 10 8 - | 5 - - - . . | 6 - 8 - 9 - | 7 - 9 - 11 - | 8 - - - - - | . . . . . ."
    c = "13 - 12 13 10 - | 8 - - - . . | 12 - 10 12 b7 - | 5 - - - . . | 11 - 10 11 8 - | 6 - 8 - 11 - | 9 - 8 9 7 - | 5 - - - . ."
    p.v("A", "caixinha", 0, a, oit=1, pan=.1).v("B*", "caixinha", 0, b, oit=1, pan=.1).v("A2", "violino", 0, a, oit=1, pan=-.05, cam="melodia").v("C", "celesta", 0, c, oit=1, pan=.1, cam="melodia").v("B2", "violino", -5, b, oit=0, pan=-.3, cam="melodia")
    p.v("*", "piano", -8, "1 . [5 8]' . [5 8]' .", rel=True, oit=0, pan=-.3).v("*", "cordas", -13, "[1 5 10] - - - - -", rel=True, oit=0).v("*", "contrabaixo", -10, "1 - - . . .", rel=True, oit=-2).v("*", "tique", -14, "x.o.o.", pan=.5).v("*", "aro", -20, "..x.x.", pan=-.5); return p


def madrinha(): # a mesma caixinha, com pressa e agulha
    p = Peca("madrinha", 186, 58, "harmonica", tempos=3, sala="salao", alvo=-14.8)
    p.sec("A", "1 1 4 5 1 6 5 1 4 6 1 1 2d 5 1 1").sec("B", "6 6 1 1 5 5 1 1 4 4 1 1 2d 5 1 5"); p.forma("A B A2 B2", A=.9, B2=1.12)
    a = "8 . 7 8 5 . | 3 . 5 . 8 . | 6 . 5 6 4 . | 2 . 4 . 7 . | 8 . 7 8 10 . | 10 . 8 . 6 . | 7 9 7 5 4 2 | 3 . 1 . . . | 11 . 10 11 8 . | 6 . 8 . 10 . | 10 . 9 10 8 . | 5 . 8 . 10 . | 6 8 9 8 6 4 | 7 9 11 9 7 5 | 8 . 8 . 8 . | 8 . . . . . "
    b = "13 - - 10 8 - | 13 - - - 12 - | 12 - - 10 8 - | 5 - - - . . | 11 - - 9 7 - | 11 - - - 12 - | 10 - - 8 5 - | 3 - - - . . | 4 6 8 11 8 6 | 4 6 8 11 13 11 | 3 5 8 10 8 5 | 3 5 8 10 12 10 | 2 4 6 9 6 4 | 5 7 9 11 9 7 | 8 - - - - - | 7 9 11 9 7 5"
    p.v("A", "celesta", 0, a, oit=1, pan=.1, cam="melodia").v("A2", "violino", 0, a, oit=1, pan=.1, cam="melodia", curto=.8).v("A2", "xilofone", -4, a, oit=1, pan=.35, cam="melodia").v("B*", "violino", 0, b, oit=0, pan=-.15, curto=.9, cam="melodia").v("B2", "trompete", -3, b, oit=0, pan=.2, cam="melodia").v("B*", "xilofone", -9, "8 . 10 . 12 . | 12 . 10 . 8 .", rel=True, oit=1, pan=.4)
    p.v("*", "piano", -9, ". . [3 5 8]' . [3 5 8]' .", rel=True, oit=0, pan=-.35).v("*", "contrabaixo", -4, "1' . . . 5' . | 1' . 5' . 3' .", rel=True, oit=-1).v("*", "baixoEletrico", -7, "1 - - . 5 . | 1 - - . . >", rel=True, oit=-1).v("*", "pizz", -10, "1 5 8 5 8 5", rel=True, oit=1, pan=.2).v("B*", "coro", -11, "[1 3 5] - - - - -", rel=True, oit=1)
    p.v("*", "bumbao", -6, "x..... | x...x.").v("*", "caixaClara", -9, "..x.x. | ..x.xo", pan=.1).v("*", "tique", -11, "xoxoxo", pan=.5).v("*", "tique", -13, "ox.xox", pan=-.5).v("*", "prato", -13, "x..... | ...... | ...... | ......")
    p.v("*", "timpano", -4, "1 . 1 . 1 .", rel=True, oit=-1, cam="aperto").v("*", "tremulo", -6, "[1 5 8] - - - - -", rel=True, oit=1, cam="aperto").v("*", "viola", -3, "1 3 5 8 5 3", rel=True, oit=1, cam="cinco", pan=-.35).v("*", "tuba", -2, "1 . 5' . 5' .", rel=True, oit=-1, cam="treze", pan=.25)
    p.v("A*", "assobio", -1, ". . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | 1 1 2 3 5 - | 8 - - - . . | . . . . . . | . . . . . . | . . . . . . | . . . . . .", oit=2, cam="una", pan=.2); L.virada(p); return p


def quinteto(): # cinco homens de paetê, cada um a uma sexta do outro
    p = Peca("quinteto", 76, 57, "maior", sala="bar", alvo=-17.5, balanco=.2)
    p.sec("A", "1 6 4 5 1 6 2/5 1").sec("B", "4 5 3m 6 2 5 1 1").sec("C", "6 3m 4 1 2M 2M 5 5"); p.forma("A B C B2", A=.9, B2=1.1)
    a = "5 - 3 - 5 - 8 - | 8 - 6 - 3 - . . | 6 - 4 - 6 - 8 - | 7 - 5 - 2 - . . | 5 - 3 - 5 - 10 - | 10 - 8 - 6 - . . | 9 - 8 - 7 - 7 - | 8 - - - - - . . "
    b = "8 - 6 - 8 - 11 - | 9 - 7 - 9 - . . | 10 - 7 - 5 - 7 - | 8 - 6 - 3 - . . | 6 - 8 - 9 - 11 - | 9 - 7 - 5 - 7 - | 8 - - - - - - - | . . . . . . . ."
    c = "8 - 10 - 13 - - - | 12 - 10 - 7 - . . | 11 - 8 - 6 - - - | 8 - 5 - 3 - . . | 9 - 6 - #4 - 6 - | 9 - #11 - 9 - . . | 7 - 9 - 11 - - - | 9 - - - 7 - . ."
    sexta = lambda t: " | ".join(" ".join(str(int(x) - 5) if x.lstrip("-").isdigit() else ("6" if x == "#11" else "-1" if x == "#4" else x) for x in q.split()) for q in t.split("|"))  # noqa: E731
    p.v("A", "vozes", 0, a, oit=0, cam="melodia", pan=.15).v("A", "sax", -3, sexta(a), oit=0, pan=-.25, cam="melodia").v("B*", "vozes", 0, b, oit=0, cam="melodia", pan=.15).v("B*", "sax", -3, sexta(b), oit=0, pan=-.25, cam="melodia").v("C", "sax", 0, c, oit=0, cam="melodia").v("C B2", "coro", -8, "[1 3 5] - - - - - - -", rel=True, oit=0)
    p.v("*", "trompete", -7, ". . . . . . . . | . . . . 8 10 12 - | . . . . . . . . | . . . . 12 11 9 7", oit=0, pan=.4).v("*", "eletrico", -8, "[1 3 5 7]' . . [1 3 5 7]' . [1 3 5 7]' . .", rel=True, oit=0, pan=-.35).v("*", "baixoEletrico", -4, "1 - . 5 8 - 5 . | 1 - . 5 8 - 5 >", rel=True, oit=-1)
    p.v("*", "bumbo", -8, "x..xx... | x..xx.o.").v("*", "caixa", -10, "..x...x.").v("*", "chimbal", -14, "xoxoxoxa", pan=.3).v("*", "palma", -14, "..x...x.", pan=-.3); return p


def amanhecer(): # o muro ficando baixo
    p = Peca("amanhecer", 80, 60, "maior", sala="campo", alvo=-19)
    p.sec("A", "1 5 6 4 1 5 4 5").sec("B", "6 3m 4 1 2 5 1 1").sec("C", "4 5 6 6 4 5 1 1"); p.forma("A B A2 C B2", A=.78, A2=.92, C=1., B2=1.08)
    a = "1 1 2 3 5 - - - | 7 - 5 - 2 - . . | 3 3 5 6 8 - - - | 6 - 5 - 4 - . . | 1 1 2 3 5 - 8 - | 9 - 7 - 5 - . . | 8 - 6 - 4 - 6 - | 5 - - - . . . . "
    b = "10 - 8 - 6 - 8 - | 7 - 5 - 3 - . . | 6 - 8 - 11 - 8 - | 10 - - - 8 - . . | 4 - 6 - 9 - 8 - | 7 - 9 - 11 - 9 - | 8 - - - - - - - | . . . . . . . ."
    c = "8 - - 6 8 - 11 - | 9 - - 7 9 - 12 - | 10 - - - 8 - 6 - | 8 - - - - - . . | 11 - - 8 6 - 8 - | 9 - - 11 9 - 7 - | 8 - - - 5 - 3 - | 1 - - - - - . ."
    p.v("A", "violao", 0, a, oit=0, cam="melodia").v("B*", "flauta", 0, b, oit=1, pan=.1).v("A2", "viola", 0, a, oit=1, pan=-.08, cam="melodia").v("A2", "violoncelo", -5, "1 - - - 5 - - - | 3 - - - 5 - - -", rel=True, oit=0, pan=.25).v("C", "violino", 0, c, oit=0, cam="melodia").v("C", "trompa", -6, "1 - - - 3 - - - | 5 - - - - - - -", rel=True, oit=0, pan=.3).v("B2", "violino", -3, b, oit=0, pan=-.25, cam="melodia")
    p.v("*", "violao", -8, "1 . 5 8 10 8 5 .", rel=True, oit=-1, pan=.3).v("B* A2 C", "cordas", -11, "[1 5 10] - - - - - - -", rel=True, oit=-1).v("*", "baixo", -7, "1 - - - 5 - 1 .", rel=True, oit=-1).v("A2 C B2", "conga", -15, "x..om.x.x..om.xb", 4, pan=-.3).v("B* A2 C", "ganza", -18, "xogoxogoxogoxogo", 4, pan=.4).v("C B2", "bumbo", -11, "x...x.o.")
    p.v("A*", "assobio", -3, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 2 - 5 - 7 - - .", oit=2, cam="una", pan=.3); return p


def dueto(): # o pai conta cinco, o filho conta sete. De trinta e cinco em trinta e cinco, os dois caem juntos
    p = Peca("dueto", 172, 57, "mixolidia", tempos=35, sala="palco", alvo=-16.5)
    p.sec("A", "1 4 5m 1").sec("B", "1 4 7 4 1 4"); p.forma("A B", A=.88, B=1.08)
    cinco = lambda *n: " ".join(" ".join(x.split()) for x in n)  # noqa: E731
    p.v("*", "viola", 0, cinco("1 3 5 9 8", "1 3 5 10 8", "1 5 8 10 9", "8 5 3 5 8", "1 3 5 9 8", "1 5 8 12 10", "8 5 3 2 >"), 1, rel=True, oit=0, pan=-.35, cam="melodia").v("B", "viola", -7, " ".join(["8 . . 5 ."] * 7), 1, rel=True, oit=1, pan=-.4)
    p.v("*", "marimba", -4, " ".join(["8 . 5 . 3 5 ."] * 5), 1, rel=True, oit=1, pan=.35).v("*", "caixa", -7, "x.o.xo." * 5, 1, pan=.35).v("*", "bumbo", -6, "x...x.." * 5, 1, pan=.15).v("B", "chimbal", -12, "xoxoxoa" * 5, 1, pan=.4)
    junto = "x" + "." * 34
    p.v("*", "surdo", -5, junto, 1).v("*", "prato", -7, junto, 1).v("*", "palma", -8, junto, 1).v("*", "sinos", -7, "[1 5 8 10] - - - " + ". " * 31, 1, rel=True, oit=0)
    p.v("*", "cordas", -11, "[1 5 10] " + "- " * 34, 1, rel=True, oit=0).v("*", "baixo", -4, " ".join(["1 . . 5 ."] * 7), 1, rel=True, oit=-1).v("B", "acordeao", -5, "8 - - - - 10 - - - - 9 - - - - 8 - - - - 5 - - - - 8 - - - - 9 - - - - | 11 - - - - 13 - - - - 11 - - - - 8 - - - - 6 - - - - 8 - - - - 11 - - - - | 9 - - - - 7 - - - - 9 - - - - 11 - - - - 9 - - - - 7 - - - - 4 - - - - | 8 - - - - 6 - - - - 4 - - - - 6 - - - - 8 - - - - 11 - - - - 13 - - - - | 12 - - - - 10 - - - - 8 - - - - 5 - - - - 8 - - - - 10 - - - - 12 - - - - | 11 - - - - 8 - - - - 6 - - - - 4 - - - - 6 - - - - 8 - - - - 9 - - - -", 1, oit=0, cam="melodia"); return p


def lote91(): # a casa branca: a cantiga, desta vez de olhos abertos
    p = Peca("lote91", 104, 60, "maior", tempos=13, sala="quarto", alvo=-21)
    p.sec("A", "1 4 6 5 1 4 5 1"); p.forma("A A2", A=.9)
    p.v("A", "piano", 0, CANTIGA, 1, oit=1, cam="melodia").v("A2", "violoncelo", 0, CANTIGA, 1, oit=0, cam="melodia").v("*", "piano", -8, "1 . . 5 . . 8 . . 10 . . .", 1, rel=True, oit=-1, pan=-.2).v("A2", "tuba", -10, "1 - - - - - - 5 - - - . .", 1, rel=True, oit=-1, pan=.2).v("A2", "cordas", -13, "[1 5 10] - - - - - - - - - - - -", 1, rel=True, oit=-1); return p

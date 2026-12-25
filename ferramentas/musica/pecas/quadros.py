"""Música das ilustrações de tela cheia e das cenas em volta delas."""
from partitura import Peca
import levadas as L


def derivada(): # a máquina: cada frase é a diferença entre as notas da anterior. Sobra uma nota só, depois sobra zero
    p = Peca("derivada", 92, 48, "harmonica", sala="porao", alvo=-17.5)
    p.sec("A", "1 1 4 5").sec("B", "6 6 1 5").sec("C", "1 1 4 5").sec("D", "1 1 1 1").sec("E", "1 1"); p.forma("A B C D E", A=1.05, B=1., C=.92, D=.85, E=.7)
    f = "1 - 7 - 10 - 11 - | 11 - 11 - 12 - 15 -" # f(x)
    f1 = "6 - 3 - 1 - 0 - | 0 - 1 - 3 - 6 -" # a diferença de f
    f2 = "-3 - -2 - -1 - 0 - | 1 - 2 - 3 - 4 -" # a diferença da diferença
    p.v("A", "trompa", 0, f, oit=0, cam="melodia", pan=-.1).v("A", "violino", -5, f, oit=1, cam="melodia", pan=.3).v("B", "trompa", 0, f1, oit=1, cam="melodia", pan=-.1).v("C", "clarinete", 0, f2, oit=1, cam="melodia").v("D", "celesta", 0, "1 - 1 - 1 - 1 - | 1 - 1 - 1 - 1 -", oit=2, cam="melodia")
    p.v("A B C", "contrabaixo", -4, "1' . 1' . 1' . 1' .", rel=True, oit=-1).v("A B", "cordasVivas", -9, "1' 5' 1' 5' 1' 5' 1' 5'", rel=True, oit=0, pan=.2).v("A", "coro", -12, "[1 5] - - - - - - -", rel=True, oit=1).v("D E", "contrabaixo", -8, "1 - - - - - - -", oit=-1)
    L.maquina(p, "A B C", 1); p.v("D E", "tique", -13, "x.x.x.x.", pan=-.5, cam="ritmo").v("A", "bumbao", -7, "x..x..x.").v("B", "bumbao", -9, "x...x..."); return p


def irmao(): # a música do Prefeito sem ninguém do outro lado. As pausas à direita são onde o irmão respondia
    p = Peca("irmao", 66, 54, "harmonica", sala="quarto", alvo=-22)
    p.sec("A", "1 1 5 1").sec("B", "4 1 5 1"); p.forma("A B A2")
    a = "8 . 5 . 3 . 1 . | . . . . . . . . | 7 . 5 . 4 . 2 . | . . . . . . . ."
    b = "11 - 10 8 6 - 4 . | . . . . 5 - . . | 7 . 5 . 4 . 2 . | 3 - 2 - 1 - . ."
    p.v("A A2", "caixinha", 0, a, oit=1, cam="melodia", pan=-.45).v("B", "violoncelo", -1, b, oit=0, cam="melodia", pan=-.25)
    p.v("A2", "caixinha", -7, ". . . . . . . . | 1 . . . . . . . | . . . . . . . . | . . . . 1 . . .", oit=1, cam="melodia", pan=.5) # ele tenta
    p.v("*", "cordas", -13, "[1 5] - - - - - - -", rel=True, oit=0).v("B A2", "contrabaixo", -11, "1 - - - - - . .", rel=True, oit=-1).v("*", "tique", -20, "x...o...", pan=-.5, cam="ritmo"); return p


def faltaUm(): # nove compassos de onze: noventa e nove tempos. Cada compasso ia ter doze. A melodia sobe a escala toda e para na sétima
    p = Peca("faltaUm", 138, 55, "maior", tempos=11, sala="rua", alvo=-17)
    p.sec("A", "1 4 5").sec("B", "6 4 5").sec("C", "4 2 5"); p.forma("A B C", A=.72, B=.9, C=1.12)
    a = "1 - 1 - 2 - 3 - 5 - - - 3 - 5 - 6 - 5 - - . | 6 - 6 - 5 - 4 - 6 - - - 8 - 6 - 5 - 4 - - . | 5 - 5 - 4 - 2 - 5 - - - 7 - 5 - 4 - 2 - - ."
    b = "8 - 8 - 7 - 6 - 8 - - - 10 - 8 - 6 - 3 - - . | 6 - 6 - 8 - 6 - 4 - - - 6 - 8 - 11 - 8 - - . | 9 - 9 - 7 - 5 - 7 - - - 9 - 11 - 9 - 7 - - ."
    c = "8 - 8 - 6 - 8 - 11 - - - 10 - 8 - 6 - 4 - - . | 9 - 9 - 8 - 6 - 9 - - - 11 - 9 - 8 - 6 - - . | 5 - 6 - 7 - 9 - 11 - - - 12 - 13 - 14 - - - - ."
    baixo = "1 - - . 5 - - . 1 - - . 5 - - . 1 - 5 - - ."
    p.v("A", "clarinete", 0, a, oit=0, cam="melodia").v("B", "acordeao", 0, b, oit=0, cam="melodia", pan=.1).v("B", "clarinete", -5, b, oit=0, cam="melodia", pan=-.2).v("C", "trompete", 0, c, oit=0, cam="melodia", pan=-.05).v("C", "acordeao", -4, c, oit=0, cam="melodia", pan=.25)
    p.v("*", "tuba", -5, baixo, rel=True, oit=-1).v("B C", "violao", -8, ". . [3 5]' . . . [3 5]' . . . [3 5]' . . . [3 5]' . . . [3 5]' . . .", rel=True, oit=0, pan=.35).v("C", "coro", -10, "[1 3 5] - - - - - - - - - - - - - - - - - - - - .", rel=True, oit=1)
    p.v("*", "palma", -13, "....x.......x.......x.", pan=.4).v("B C", "bloco", -13, "x.x.xx..x.x.xx..x.x.x.", pan=-.45).v("B C", "triangulo", -17, "x...x...x...x...x...x.", pan=.5).v("C", "bumbao", -6, "x.......x.......x.....").v("C", "marcha", -11, "x..gx.ggx..gx.ggx..gx.", pan=.1); return p

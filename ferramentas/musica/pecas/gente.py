"""Temas de gente: a música que entra na sala junto com a pessoa. Cada um se move pelo próprio número."""
from partitura import Peca
from a4_abaixo import OITO


def vo(): # Vó Nove: nove de três em três, no fogão
    p = Peca("vo", 124, 55, "maior", tempos=4.5, sala="quarto", alvo=-19.5)
    p.sec("A", "1 4 1 5 1 4 5 1").sec("B", "4 1 2 6 4 1 5 1"); p.forma("A B A2 B2", A=.86, A2=.95)
    a = "5 - 3 5 - 6 5 - 3 | 4 - 6 8 - 6 4 - . | 3 - 5 8 - 7 5 - 3 | 2 - 4 5 - 4 2 - . | 5 - 3 5 - 6 8 - 5 | 6 - 8 11 - 10 8 - 6 | 7 - 5 4 - 2 5 - 4 | 3 - 2 1 - - - - ."
    b = "8 - 6 4 - 6 8 - 9 | 10 - 8 5 - - 3 - . | 9 - 8 6 - 4 6 - 4 | 3 - 6 8 - - 6 - . | 8 - 6 4 - 6 11 - 9 | 10 - 9 8 - 5 3 - 5 | 7 - 9 8 - 7 4 - 2 | 1 - - - - - . . ."
    p.v("A", "acordeao", 0, a, oit=0, cam="melodia", pan=-.1).v("B*", "violoncelo", 0, b, oit=0, cam="melodia", pan=.1).v("A2", "clarinete", 0, a, oit=0, cam="melodia").v("B2", "acordeao", -5, "5 - - 5 - - 3 - - | 3 - - 3 - - 1 - -", rel=True, oit=1, pan=-.25, cam="melodia")
    p.v("*", "violao", -7, "1 . . [3 5] . [3 5] [3 5] . .", rel=True, oit=0, pan=.3).v("*", "contrabaixo", -6, "1 - - - - - 5 - .", rel=True, oit=-1).v("A2 B2", "harmonio", -13, "[1 3 5] - - - - - - - -", rel=True, oit=0, pan=-.3)
    p.v("*", "bumboSeco", -13, "x.....o..").v("*", "ganza", -18, "x.gx.gx.g", pan=.4); return p


def oito(): # Fiscal Oito: marcha engomada de quem conta escondido no banheiro
    p = Peca("oito", 104, 53, "maior", sala="salao", alvo=-19)
    p.sec("A", "1 1 2 5 1 1 5 1").sec("B", "4 4 1 1 2 2 5 1"); p.forma("A B A2", B=.85)
    b = "6 - 8 - 6 - 4 . | 6 - 8 - 11 - . . | 5 - 8 - 5 - 3 . | 5 - 3 - 1 - . . | 4 - 6 - 4 - 2 . | 4 - 6 - 9 - . . | 7 - 5 - 4 - 2 . | 1 - - - . . . ."
    p.v("A*", "fagote", 0, OITO, oit=0, cam="melodia", pan=-.05).v("B", "oboe", 0, b, oit=1, cam="melodia", pan=.1).v("A2", "pife", -6, OITO, oit=2, cam="melodia", pan=.35)
    p.v("*", "tuba", -5, "1' . 5' . 1' . 5' .", rel=True, oit=-1, pan=-.2).v("*", "pizz", -8, ". [3 5]' . [3 5]' . [3 5]' . [3 5]'", rel=True, oit=0, pan=.25).v("B", "cordas", -12, "[1 3 5] - - - - - - -", rel=True, oit=0)
    p.v("A*", "marcha", -8, "x..gx.gg | x.ggx.xg", pan=.15).v("*", "tique", -12, "x.x.x.x.", pan=-.5).v("*", "triangulo", -15, "....x...", pan=.45).v("A2", "bumbao", -11, "x...x..."); return p


def basilio(): # Basílio: pausas de grande estadista
    p = Peca("basilio", 72, 60, "maior", sala="salao", alvo=-20.5)
    p.sec("A", "1 1 4 5 1 6 2 5").sec("B", "4 5 3m 6 2 5 1 1"); p.forma("A B")
    p.v("A", "trompa", 0, "1 - 3 - 5 - - - | . . . . . . . . | 6 - 5 - 4 - - - | . . . . . . . . | 5 - 8 - 10 - - - | 8 - . . . . . . | 6 - 4 - 2 - - - | . . . . . . . .", oit=0, cam="melodia").v("B", "oboe", 0, "8 - - 6 8 - - - | 7 - - 5 4 - - - | . . . . . . . . | 8 - - 6 5 - 3 - | 4 - - - 6 - - - | 5 - - - - - . . | . . . . . . . . | 3 - - 2 1 - - -", oit=0, cam="melodia")
    p.v("*", "cordas", -8, "[1 3 5] - - - - - - -", rel=True, oit=0).v("*", "contrabaixo", -7, "1 - - - 5 - - .", rel=True, oit=-1).v("*", "harpa", -12, ". . 1 3 5 8 . . | . . . . . . . .", rel=True, oit=0, pan=.35)
    return p


def treze(): # Treze: um gigante varrendo em volta de uma formiga. Treze passos, e o último tropeça
    p = Peca("treze", 128, 55, "maior", tempos=6.5, sala="rua", alvo=-19)
    p.sec("A", "1 4 1 5 1 4 5 1").sec("B", "6 4 2 5 6 4 5 5"); p.forma("A B A2", B=.88)
    a = "1 - 3 - 5 - 3 - 5 - 6 - 5 | 4 - 6 - 8 - 6 - 4 - - . . | 3 - 5 - 8 - 5 - 3 - 2 - 1 | 2 - 4 - 5 - 4 - 2 - - . . | 1 - 3 - 5 - 3 - 5 - 8 - 10 | 11 - 8 - 6 - 8 - 6 - 4 - . | 5 - 7 - 9 - 7 - 5 - 4 - 2 | 1 - - - 1 . 1 . . . . . ."
    b = "8 - - 6 - - 3 - 6 - 8 - . | 8 - - 6 - - 4 - 6 - - - . | 9 - - 6 - - 4 - 6 - 9 - . | 7 - - 5 - - 4 - 2 - - - . | 8 - - 10 - - 8 - 6 - 3 - . | 6 - - 8 - - 11 - 8 - - - . | 9 - - 7 - - 5 - 7 - 9 - . | 5 - - - - - - . . . . . ."
    p.v("A*", "tuba", 0, a, oit=-2, cam="melodia").v("B", "violoncelo", 0, b, oit=0, cam="melodia", pan=.1).v("A2", "caixinha", -5, a, oit=1, cam="melodia", pan=.35)
    p.v("*", "marimba", -8, "1 . 5 . 3 . 5 . 1 . 5 . .", rel=True, oit=0, pan=-.3).v("*", "pizz", -9, "[3 5]' . . . [3 5]' . . . [3 5]' . . [3 5]' .", rel=True, oit=1, pan=.3).v("*", "contrabaixo", -9, "1 - . . 5 - . . 1 - . . .", rel=True, oit=-1)
    p.v("*", "vassourinha", -11, "x...g.x...g.x", pan=-.2); return p


def sete(): # Sete Vidas: canção de fim de noite. Já gastou cinco
    p = Peca("sete", 116, 57, "harmonica", tempos=3.5, sala="bar", alvo=-19, balanco=.06)
    p.sec("A", "1 1 4 4 5 5 1 1").sec("B", "6 6 4 4 2d 2d 5 5"); p.forma("A B A2 B2 A3", A=.85, A3=.8)
    a = "5 - - 8 - 7 5 | 5 - - 3 - . . | 6 - - 8 - 6 4 | 4 - - - - . . | 5 - - 7 - 9 7 | 5 - - 4 - 2 . | 3 - 2 1 - - - | - - . . . . ."
    b = "10 - - 8 - 6 8 | 10 - - 8 - . . | 11 - - 8 - 6 4 | 6 - - - - . . | 9 - - 6 - 4 6 | 9 - - 11 - 9 . | 8 - 7 5 - - - | 9 - 7 5 - 4 ."
    p.v("A A3", "surdina", 0, a, oit=1, cam="melodia").v("B*", "saxAlto", 0, b, oit=0, cam="melodia", pan=-.1).v("A2", "saxAlto", 0, a, oit=1, cam="melodia", pan=-.1)
    p.v("*", "piano", -7, "1 . [3 5 8] . 5 [3 5 8] .", rel=True, oit=0, pan=.3).v("*", "contrabaixo", -4, "1 - - 5 - 3 -", rel=True, oit=-1).v("B* A2", "cordas", -12, "[1 3 5] - - - - - -", rel=True, oit=0, pan=-.2)
    p.v("*", "vassourinha", -12, "x.gx.xg", pan=.15).v("*", "condução", -17, "x..x.x.", pan=.35); return p


def ponteio(): # o Cinco sozinho no meio da rua: os graus dele (1 3 5 7 9) e, sem ele reparar, o tema dela. Toca por cima da música do lugar
    p = Peca("ponteio", 158, 60, "nordestina", tempos=5, sala="rua", alvo=-17.5)
    p.sec("A", "1 4 1 5 1 4 5 1"); p.forma("A")
    p.v("*", "viola", 0, "1 . 3 . 5 . 7 . 9 . | 8 . 6 4 . . 6 - - . | 1 1 2 3 5 . 8 . 7 . | 5 . 9 7 . . 5 - - . | 1 . 3 . 5 . 8 . 10 . | 11 . 8 6 . . 4 - - . | 9 . 7 5 . 4 . 2 . 4 | 3 . 2 1 . . 1 - - .", oit=1, cam="melodia")
    p.v("*", "viola", -7, "1 . [3 5 8]' 1 . [3 5 8]' 1 . [3 5 8]' .", rel=True, oit=0, cam="melodia", pan=.2).v("*", "mesa", -12, "x..o..x.o.", cam="melodia", pan=-.2); return p


def mais(): # Dona Vinte e Cinco: cinco vozes, uma de cada vez. Quando a última entra, dá para ver que era uma soma
    p = Peca("mais", 118, 57, "dorica", tempos=5, sala="salao", alvo=-18.5)
    p.sec("A", "1 4 7 1 1 4 5m 1"); p.forma("A A2 A3 A4 A5", A=.75, A2=.8, A3=.88, A4=.95, A5=1.08)
    uma = "1 . 1 . 3 - 5 - . . | 4 . 4 . 6 - 4 - . . | 4 . 4 . 2 - 7 - . . | 5 - 3 - 1 - - . . . | 1 . 1 . 3 - 5 - 8 - | 8 - 6 - 4 - 6 - . . | 7 - 5 - 4 - 2 - . . | 1 - - - - - . . . ."
    duas = ". . . . . . . . 8 7 | 6 - - - . . . . 8 9 | 9 - - - . . . . 7 5 | 5 - - - . . 3 - 5 - | 5 - - - . . . . 10 8 | 8 - - - . . . . 9 8 | 7 - - - 9 - 7 - 5 - | 5 - - - - - . . . ."
    tres = "12 - - - - 10 - 8 - - | 11 - - - - 13 - 11 - - | 11 - - - - 9 - 7 - - | 8 - - - - 10 - 12 - - | 12 - - - - 10 - 8 - - | 11 - - - - 8 - 6 - - | 9 - - - - 7 - 5 - - | 8 - - - - - - . . ."
    p.v("A*", "viola", 0, uma, oit=1, cam="melodia").v("A2 A3 A4 A5", "clarinete", -1, duas, oit=0, cam="melodia", pan=.25).v("A3 A4 A5", "violoncelo", -6, "1 - - - - 5 - - - -", rel=True, oit=0, pan=-.3).v("A4 A5", "acordeao", -8, "[1 3 5]' . . [1 3 5]' . . [1 3 5]' . [1 3 5]' .", rel=True, oit=1, pan=.35).v("A5", "violino", -1, tres, oit=0, cam="melodia", pan=-.15)
    p.v("A2 A3 A4 A5", "contrabaixo", -6, "1 - . 1 - . 5 - 5 .", rel=True, oit=-1).v("A3 A4 A5", "pandeiro", -15, "xogxogxoxo", pan=-.4).v("A4 A5", "zabumba", -9, "x..x..x.o.").v("A5", "palma", -14, "..x..x..xx", pan=.3); return p


def doutor(): # Doutor Meia-Meia-Meia: seis compassos, seis vezes, e um calor atrás do balcão
    p = Peca("doutor", 132, 53, "cigana", tempos=3, sala="igreja", alvo=-20, eco=.6)
    p.sec("A", "1 1 2 2 1 1").sec("B", "4 4 1 1 2 1").sec("C", "2 2 4 4 2 1"); p.forma("A A2 B A3 C A4", B=.92, C=.95)
    a = "5 - 6 5 4 3 | 5 - - - . . | 6 - 5 4 3 2 | 4 - - - . . | 5 - 6 7 8 - | 1 - - . . ."
    b = "8 - 6 - 4 - | 6 - - - 8 - | 8 - 5 - 3 - | 5 - - - . . | 6 - 4 - 2 - | 1 - - - . ."
    c = "9 - 8 9 6 - | 4 - 6 - . . | 8 - 11 - 10 8 | 6 - - - . . | 6 - 5 4 3 2 | 1 - - - . ."
    p.v("A A3", "fagote", 0, a, oit=0, cam="melodia").v("A2 A4", "clarinete", 0, a, oit=0, cam="melodia", pan=-.1).v("B", "violoncelo", 0, b, oit=0, cam="melodia").v("C", "corne", 0, c, oit=0, cam="melodia").v("A4", "celesta", -8, a, oit=2, cam="melodia", pan=.35)
    p.v("*", "cravo", -9, "1' . [3 5]' . [3 5]' .", rel=True, oit=0, pan=.3).v("*", "contrabaixo", -5, "1 - - . . .", rel=True, oit=-1).v("A2 A3 A4 B C", "coro", -15, "[1 5] - - - - -", rel=True, oit=1)
    p.v("*", "tique", -13, "x.o.o.", pan=-.5).v("A3 C A4", "timpano", -13, "1 . . . . . | . . . . . . | 1 . . . . . | . . . . 1 .", rel=True, oit=-1, cam="ritmo"); return p


def dividido(): # Dividido: a metade dele do bolero, sozinha. As pausas são do tamanho dela
    from a2_parelha import DELE
    p = Peca("dividido", 80, 57, "harmonica", sala="porao", alvo=-20.5, balanco=.05)
    p.sec("A", "1 4 5 1 1 4 5 1").sec("B", "6 4 1 1 2d 5 1 1"); p.forma("A B A2")
    b = "8 - - - 6 - - . | 8 - 6 - 4 - . . | 5 - - - 3 - . . | . . . . . . . . | 6 - - - 4 - 2 - | 5 - - - #4 - 5 . | 3 - 2 - 1 - - - | - - . . . . . ."
    p.v("A*", "trombone", 0, DELE, oit=0, cam="melodia").v("B", "violoncelo", 0, b.replace("#4", "4"), oit=0, cam="melodia")
    p.v("*", "violao", -6, "1 . 5 . 8 . 5 .", rel=True, oit=-1, pan=-.25).v("*", "baixo", -8, "1 - - - - - . .", rel=True, oit=-1).v("B A2", "cordas", -14, "[1 3 5] - - - - - - -", rel=True, oit=0).v("*", "caxixi", -19, "x...o...", pan=.35)
    return p


def cem(): # Inspetora Cem: por cento, por ordem, por favor. Cem por minuto, sem respirar
    p = Peca("cem", 100, 58, "harmonica", sala="salao", alvo=-17.5)
    p.sec("A", "1 1 6 6 4 4 5 5").sec("B", "2d 5 1 1 2d 5 5 5"); p.forma("A B A2 B2", A=.85, A2=1., B2=1.1)
    a = "1' . 1' . 1' . 3 - | 5 - 3 - 1 - . . | 1' . 1' . 1' . 6 - | 8 - 6 - 3 - . . | 4' . 4' . 4' . 6 - | 8 - 6 - 4 - . . | 5' . 5' . 5' . 7 - | 9 - 7 - 5 - . ."
    b = "6 - 4 - 2 - 4 - | 5 - 7 - 9 - . . | 10 - 8 - 5 - 8 - | 5 - - - . . . . | 11 - 9 - 6 - 4 - | 7 - 9 - 11 - . . | 9 - 7 - 5 - 7 - | 5 - - - . . . ."
    p.v("A*", "celesta", 0, a, oit=1, cam="melodia").v("A2", "violino", -3, a, oit=1, cam="melodia", pan=-.2).v("B*", "violino", 0, b, oit=0, cam="melodia").v("B2", "trompa", -5, b, oit=0, cam="melodia", pan=.25)
    p.v("*", "cordasVivas", -8, "1' 5' 1' 5' 1' 5' 1' 5'", rel=True, oit=0, pan=.2).v("*", "contrabaixo", -5, "1' . . . 1' . . .", rel=True, oit=-1).v("A2 B2", "coro", -11, "[1 5] - - - - - - -", rel=True, oit=1)
    p.v("*", "tique", -9, "xoxoxoxo", pan=-.4).v("*", "lapis", -11, "x.xxx.x.x.xxx.xx", 4, pan=.4).v("*", "mesa", -8, "x.......").v("A2 B*", "bumbao", -9, "x...x...").v("B2", "caixaClara", -12, "gggxgggxgggxggxx", 4); return p


def amigos(): # 220 e 284: a soma dos pedaços de um dá o outro. Cada um começa a frase e o outro termina
    p = Peca("amigos", 96, 57, "maior", tempos=3, sala="bar", alvo=-20.5, balanco=.05)
    p.sec("A", "1 6 2 5 3m 6 2/5 1").sec("B", "4 5 3m 6 2 5 1 1"); p.forma("A B A2", A=.85, B=.92)
    ele = "5 - 3 - 5 - | 8 - 6 - . . | . . . . . . | . . . . . . | 7 - 5 - 7 - | 10 - 8 - . . | . . . . . . | . . . . 3 -"
    ela = ". . . . . . | . . . . 6 8 | 9 - 8 - 6 - | 5 - - - . . | . . . . . . | . . . . 8 10 | 9 - 6 - 7 - | 8 - - - - -"
    p.v("A*", "clarinete", 0, ele, oit=0, cam="melodia", pan=-.3).v("A*", "violoncelo", 0, ela, oit=0, cam="melodia", pan=.3)
    p.v("B", "clarinete", 0, "8 - - - 6 - | 7 - - - 5 - | 7 - - - 5 - | 8 - - - 6 - | 6 - - - 4 - | 7 - - - 5 - | 5 - - - - - | - - - . . .", oit=0, cam="melodia", pan=-.3).v("B", "violoncelo", 0, "6 - - - 4 - | 5 - - - 2 - | 5 - - - 3 - | 6 - - - 3 - | 4 - - - 2 - | 5 - - - 2 - | 3 - - - - - | - - - . . .", oit=0, cam="melodia", pan=.3)
    p.v("*", "violao", -8, "1 . [3 5] . [3 5] .", rel=True, oit=0, pan=.15).v("*", "contrabaixo", -7, "1 - - - - .", rel=True, oit=-1).v("A2", "acordeao", -14, "[1 3 5] - - - - -", rel=True, oit=0); return p


def cortina(): # 83 e 166: ele é duas vezes ela, e o dobro é a mesma nota uma oitava acima. No fim os dois tocam juntos
    p = Peca("cortina", 66, 58, "maior", sala="quarto", alvo=-21)
    p.sec("A", "1 4 1 5").sec("B", "6 4 1/5 1"); p.forma("A A2 B B2", A=.8, A2=.86, B=.95, B2=1.)
    a = "3 - 5 - 8 - - 7 | 6 - - 5 4 - - . | 3 - 5 - 8 - 10 - | 9 - - - - - . ."
    b = "10 - 8 - 6 - - 8 | 8 - 6 - 4 - - . | 5 - 8 - 7 - 5 - | 8 - - - - - . ."
    p.v("A", "violoncelo", 0, a, oit=-1, cam="melodia", pan=-.3).v("A2", "violino", 0, a, oit=0, cam="melodia", pan=.35).v("B", "violoncelo", 0, b, oit=-1, cam="melodia", pan=-.3).v("B2", "violoncelo", 0, b, oit=-1, cam="melodia", pan=-.3).v("B2", "violino", -1, b, oit=0, cam="melodia", pan=.35)
    p.v("*", "piano", -8, "1 5 8 10 12 10 8 5", rel=True, oit=-1, pan=.1).v("A2 B*", "cordas", -14, "[1 5 10] - - - - - - -", rel=True, oit=-1).v("B*", "contrabaixo", -10, "1 - - - - - - .", rel=True, oit=-1); return p

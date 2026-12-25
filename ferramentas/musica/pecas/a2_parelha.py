"""Ato 2: Parelha. Nada existe sozinho: toda melodia tem o seu espelho do outro lado da sala. O tema dos pares é 2 4 6 8."""
import re
from partitura import Peca
import levadas as L


def _avesso(t, eixo): return re.sub(r"-?\d+", lambda q: str(2 * eixo - int(q[0])), t) # a mesma melodia vista no espelho: o que sobe desce
def _baixa(t, k): return re.sub(r"-?\d+", lambda q: str(int(q[0]) - k), t)


def parelha(): # minueto em dobro
    p = Peca("parelha", 116, 62, "maior", sala="rua", alvo=-17.5)
    p.sec("A", "1 1 4 5 1 6 2 5").sec("B", "4 4 1 1 2 5 1 1").sec("C", "6 6 3m 3m 2M 2M 5 5"); p.forma("A B A2 C B2", A=.85, C=.88, B2=1.08)
    a = "2 - 4 6 8 - 6 . | 8 - 6 4 2 - . . | 4 - 6 8 10 - 8 . | 9 - 7 5 2 - . . | 2 - 4 6 8 - 10 . | 8 6 8 6 4 - 3 . | 4 4 6 6 8 8 6 4 | 5 - - . 2 . 2 . "
    b = "6 6 8 8 6 - 4 . | 8 8 10 10 8 - 6 . | 5 5 8 8 5 - 3 . | 3 3 5 5 3 - 1 . | 2 4 6 8 6 4 6 8 | 9 7 5 7 9 - 7 . | 8 - 6 - 8 - . . | 8 . 8 . . . . ."
    c = "8 - 10 8 6 - 8 . | 10 - 13 - 10 - . . | 7 - 10 7 5 - 7 . | 10 - 12 - 10 - . . | 6 - 9 6 #4 - 6 . | 9 - #11 - 9 - . . | 7 - 9 7 5 - 7 . | 9 - 11 - 9 - 7 ."
    p.v("A", "cravo", 0, a, oit=0, pan=-.4, cam="melodia").v("A", "marimba", -4, _avesso(a, 6), oit=0, pan=.45, curto=.9, cam="melodia").v("B*", "violino", 0, b, oit=0, pan=-.4, cam="melodia").v("B*", "flauta", -3, _avesso(b, 7), oit=1, pan=.4, cam="melodia").v("A2", "flauta", 0, a, oit=1, pan=-.35).v("A2", "clarinete", -3, _avesso(a, 6), oit=1, pan=.4, cam="melodia").v("C", "oboe", 0, c, oit=0, pan=-.3).v("C", "oboe", -4, _baixa(c, 2), oit=0, pan=.35, cam="melodia")
    p.v("*", "pizz", -8, "1 . [3 5] . 1 . [3 5] . | 1 . [3 5] . 5 . [3 5] .", rel=True, oit=0, pan=.1).v("*", "baixo", -5, "1 . . . 5 . . . | 1 . . . 5 . 5 >", rel=True, oit=-1).v("B* C A2", "cordas", -13, "[1 3 5] - - - - - - -", rel=True, oit=0).v("* -A", "cravo", -12, "1 5 3 5 1 5 3 5", rel=True, oit=1, pan=-.2)
    p.v("*", "aro", -13, "x.o.x.oo", pan=-.45).v("*", "aro", -13, "x.o.x.oo", pan=.45).v("B* A2", "caixaClara", -16, "x..gx.ggx..gxggg", 4).v("*", "triangulo", -18, "x...m...", pan=.3).v("*", "bumbo", -11, "x...x..."); L.perigo(p)
    p.v("A*", "assobio", -3, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 1 1 2 3 5 - 8 - | - - - - . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una"); return p


def parelhaNoite(): # a mesma praça às dez da noite: o espelho continua dançando
    p = Peca("parelhaNoite", 80, 62, "maior", sala="campo", alvo=-19.5, balanco=.1)
    p.sec("A", "1 1 4 5 1 6 2 5").sec("B", "4 4m 1 6M7 2 5 1 1"); p.forma("A B A2 B2", A=.85)
    a = "2 - 4 6 8 - 6 . | 8 - 6 4 2 - . . | 4 - 6 8 10 - 8 . | 9 - 7 5 2 - . . | 2 - 4 6 8 - 10 . | 8 - 8 6 5 - 3 . | 4 - 6 - 8 - 6 4 | 5 - - . . . . ."
    b = "6 - 8 - 11 - 10 8 | b6 - 8 - 11 - . . | 10 - 8 - 5 - 3 5 | #8 - - 6 5 - 3 . | 4 - 6 - 9 - 8 6 | 7 - 5 - 4 - 2 . | 3 - - 2 1 - - - | - - . . . . . ."
    p.v("A", "vibrafone", 0, a, oit=0, pan=-.2, cam="melodia").v("B", "clarinete", 0, b, oit=0).v("A2", "violao", 0, a, oit=0, pan=-.2, cam="melodia").v("A2", "vibrafone", -6, _avesso(a, 6), oit=0, pan=.4, cam="melodia").v("B2", "violino", 0, b, oit=0, cam="melodia")
    p.v("*", "eletrico", -8, "[1 3 5 7] - - . . [3 5 7] - .", rel=True, oit=0, pan=.25).v("*", "baixoLiso", -5, "1 - - 5 - - 3 - | 1 - - 5 - - . >", rel=True, oit=-1).v("*", "vassourinha", -13, "..x...xg").v("*", "bumboSeco", -13, "x..o....").v("B2 A2", "cordas", -13, "[1 3 5] - - - - - - -", rel=True, oit=0); L.perigo(p)
    p.v("A*", "assobio", -3, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 1 - 1 - 2 - 3 - | 5 - - - 8 - - - | . . . . . . . . | . . . . . . . .", oit=2, cam="una"); return p


def lutaPar(): # duelo de cavalheiros: tudo em dobro, até o soco
    p = Peca("lutaPar", 140, 62, "mixolidia", sala="salao", alvo=-15.5)
    p.sec("A", "1 1 7 7 4 4 1 5m").sec("B", "6 6 4 4 2 2 5M 5M").sec("C", "1 b7 4 1 1 b7 4 5M".replace("b7", "7")); p.forma("A A2 B C A3 B2", A=.9, C=.86, B2=1.12)
    a = "2! 4 6 8 . 8 6 4 | 5 . 3 . 1 . 1 . | 7! 9 11 9 . 7 6 4 | 4 . 2 . 0 . 0 . | 4! 6 8 11 . 11 10 8 | 8 . 6 . 4 . 4 . | 5 8 10 12 10 8 5 3 | 2 . 2 . 5 . . ."
    b = "10 - 8 - 6 - 8 10 | 13 - - 10 8 - . . | 11 - 8 - 6 - 8 11 | 13 - - 11 8 - . . | 9 - 6 - 4 - 6 9 | 11 - - 9 6 - . . | 9 - #7 - 5 - #7 9 | 12 - 11 - 9 - #7 -"
    c = "8 . 10 . 12 . 10 . | 11 . 9 . 7 . 9 . | 8 . 11 . 13 . 11 . | 12 . 10 . 8 . . . | 5 . 8 . 10 . 8 . | 9 . 7 . 4 . 7 . | 6 . 8 . 11 . 8 . | 9 . 9 . #7 . 5 ."
    p.v("A*", "violino", 0, a, oit=0, pan=-.4, cam="melodia", curto=.8).v("A*", "saltério", -4, _avesso(a, 6), oit=0, pan=.45, cam="melodia").v("A3", "trompete", -3, a, oit=0, cam="melodia", curto=.75).v("B*", "metais", 0, b, oit=0, pan=-.1, cam="melodia").v("B*", "violino", -4, _baixa(b, 3), oit=1, pan=.4, cam="melodia").v("C", "cravo", 0, c, oit=0, pan=-.4, cam="melodia").v("C", "cravo", -2, _avesso(c, 9), oit=0, pan=.4, cam="melodia")
    p.v("*", "cordasVivas", -8, "[1 5]' [1 5]' [3 8]' [1 5]' [1 5]' [3 8]' [1 5]' [3 8]'", rel=True, oit=0, pan=.2).v("*", "baixoEletrico", -4, "1 1 . 1 5 . 5 . | 1 1 . 1 5 . 5 >", rel=True, oit=-1).v("A2 A3 B*", "guitarraSuja", -11, "[1 5]' . . [1 5]' . . [1 5]' .", rel=True, oit=0, pan=-.3)
    p.v("*", "bumbo", -6, "x..xx..x | x..xx.x.").v("*", "caixa", -8, "..x...x. | ..x...xg", vira="xgxxxgxx").v("*", "aro", -12, "x.xx.xx.x.xx.xx.", 4, pan=-.45).v("*", "aro", -12, ".x.xx.xx.x.xx.xx", 4, pan=.45).v("* -C", "prato", -12, "x....... | ........ | ........ | ........")
    p.v("*", "assobio", -1, "1 1 2 3 5 - 8 - | - - - - . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una").v("*", "viola", -3, "1 3 5 8 10 8 5 3 | [1 5 8]' . [1 5 8]' [3 5 8]t - - - .", rel=True, oit=1, cam="cinco", pan=-.35).v("*", "tuba", -2, "1 . 5' . 1 . 5' .", rel=True, oit=-1, cam="treze", pan=.25)
    p.v("*", "timpano", -4, "1 . 1 1 . 1 1 .", rel=True, oit=-1, cam="aperto").v("*", "tremulo", -6, "[1 5 8] - - - - - - -", rel=True, oit=1, cam="aperto"); return p


# O tema da Vezes e do Dividido: um pergunta, o outro responde. Na fogueira ninguém responde.
DELA = "5 - - 4 3 2 1 3 | . . . . . . . . | 7 - - 5 4 3 2 4 | . . . . . . . . | 5 - - 4 3 2 1 3 | . . . . . . . . | 5 - 7 - 9 - 8 7 | . . . . . . . ."
DELE = ". . . . . . . . | 4 - - 3 2 - 1 2 | . . . . . . . . | 3 - - 2 1 - - . | . . . . . . . . | 6 - - 8 7 6 5 4 | . . . . . . . . | 8 - - - - - . ."
JUNTOS = "8 - - 6 8 - 10 - | 9 - - b7 9 - 11 - | 10 - - 8 b7 - 5 - | 6 - - - - - . . | 6 - 8 - 11 - 10 8 | 7 - 9 - 8 7 5 4 | 3 - - 2 1 - - - | - - . . . . . ."


def motel(): # bolero de quarto alugado
    p = Peca("motel", 96, 57, "harmonica", sala="bar", alvo=-18, balanco=.05)
    p.sec("A", "1 4 5 1 1 4 5 1").sec("B", "6 5m7 3M 6 4 5 1 1").sec("C", "4 4 1 1 2d 5 1 5"); p.forma("A B A2 C B2", A=.88)
    c = "11 - 10 - 8 - 6 - | 8 - - 6 4 - . . | 10 - 9 - 8 - 5 - | 8 - - 5 3 - . . | 9 - 8 - 6 - 4 - | 5 - 7 - 9 - 11 - | 10 - 9 - 8 - 7 8 | 9 - - 7 5 - . ."
    s = "6 - - 4 6 - 8 - | 5 - - 4 5 - 9 - | 8 - - 5 5 - 3 - | 4 - - - - - . . | 4 - 6 - 8 - 8 6 | 5 - 7 - 5 5 4 2 | 1 - - 0 -2 - - - | - - . . . . . ."
    p.v("A", "clarinete", 0, DELA, oit=1, pan=-.25).v("A", "trombone", 0, DELE, oit=0, pan=.25, cam="melodia").v("A2", "violino", 0, DELA, oit=1, pan=-.25, cam="melodia").v("A2", "sax", 0, DELE, oit=0, pan=.25, cam="melodia").v("B*", "clarinete", 0, JUNTOS, oit=0, pan=-.2).v("B*", "sax", -3, s, oit=0, pan=.25, cam="melodia").v("C", "acordeao", 0, c, oit=0, pan=0)
    p.v("*", "violao", -7, "1 . 5 8 . 5 8 5", rel=True, oit=-1, pan=-.35).v("*", "eletrico", -11, "[1 3 5] - - . [1 3 5] - [1 3 5] .", rel=True, oit=0, pan=.35).v("*", "baixo", -4, "1 - . 5 1 - 5 . | 1 - . 5 1 - . >", rel=True, oit=-1).v("B* C", "cordas", -12, "[1 3 5] - - - - - - -", rel=True, oit=1)
    L.bolero(p, "*", 1); p.v("*", "assobio", -4, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 1 1 2 3 5 - - .", oit=2, cam="una", pan=.2); return p


def cartorio(): # música de esperar a senha
    p = Peca("cartorio", 92, 60, "maior", sala="quarto", alvo=-20, balanco=.12)
    p.sec("A", "1 1 2 5 1 6 2 5").sec("B", "4 4 3m 6 2 5 1 5").sec("C", "6 2M 5 1 6 2M 5 5"); p.forma("A B A2 C B2", A=.9)
    a = "3 - 5 . . 5 6 5 | 3 - - . . . . . | 4 - 6 . . 6 8 6 | 5 - - . . . . . | 3 - 5 . . 5 6 5 | 8 - - . 6 - . . | 4 . 4 . 6 5 4 2 | 2 - - . . . . . "
    b = "6 - 8 . . 8 9 8 | 6 - - . . . . . | 5 - 7 . . 7 8 7 | 6 - - . 3 - . . | 4 . 4 . 6 5 4 2 | 5 . 5 . 7 6 5 4 | 1 - - - . . . . | . . . . . . . ."
    c = "8 . 8 . 10 . 8 6 | #4 - - . . . . . | 7 . 7 . 9 . 7 5 | 3 - - . . . . . | 8 . 8 . 10 . 8 6 | 9 . 9 . 6 . #4 . | 7 - - - 5 - - - | . . . . . . . ."
    p.v("A", "vibrafone", 0, a, oit=1, pan=-.1, cam="melodia").v("B*", "clarinete", 0, b, oit=0, curto=.8).v("A2", "xilofone", 0, a, oit=1, pan=.1, cam="melodia").v("C", "fagote", 0, c, oit=-1, cam="melodia", curto=.7).v("B2", "vibrafone", -6, b, oit=1, pan=.3, cam="melodia")
    p.v("*", "orgaoTremulo", -10, ". [3 5 7]' . . [3 5 7]' . . .", rel=True, oit=0, pan=.3).v("*", "baixo", -6, "1 - . 5 5 - . 1 | 1 - . 5 3 - . >", rel=True, oit=-1)
    p.v("*", "lapis", -9, "xx.x.xx. | x.xxxx.. | xx.x.xx. | x.xxxxxx", pan=.45).v("*", "mesa", -8, "........ | ........ | ........ | ......x.", pan=-.3).v("*", "tique", -15, "x.x.x.x.", pan=-.5).v("*", "carrilhao", -13, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . 12 .", oit=1, pan=.4); return p


def avulsos(): # cada um toca sozinho; só no fim percebem que era a mesma música
    p = Peca("avulsos", 76, 55, "menor", sala="porao", alvo=-20.5)
    p.sec("A", "1 1 6 6 4 4 5 5").sec("B", "1 1 3 3 4 5M 1 1").sec("C", "6 7 1 3 6 7 5M 5M"); p.forma("A B A2 C B2", A=.8, B2=1.08)
    t = ["1 - 1 - 2 - 3 - | 5 - - - . . . .", "8 - 7 - 5 - 3 - | 3 - - - . . . .", "4 - 4 - 5 - 6 - | 8 - - - . . . .", "7 - 5 - 4 - 2 - | 5 - - - . . . ."]
    fim = "8 - 7 - 5 - 3 - | 5 - - - 3 - 2 - | 3 - 5 - 7 - 10 - | 9 - 8 - 7 - 5 - | 6 - 4 - 6 - 8 - | #7 - 5 - 2 - 5 - | 8 - - - - - - - | . . . . . . . ."
    c = "10 - 8 - 6 - 8 - | 9 - 7 - 4 - 7 - | 8 - 10 - 12 - 10 - | 9 - 7 - 5 - . . | 10 - 8 - 6 - 8 - | 9 - 11 - 14 - 11 - | 9 - 7 - 5 - 4 - | 2 - - - 5 - . ."
    for i, (inst, pan) in enumerate((("flauta", -.5), ("violao", .5), ("clarinete", -.25), ("celesta", .3))): p.v("A", inst, -1, t[i], oit=1 if inst != "violao" else 0, pan=pan, de=i * 2, ate=i * 2 + 2, cam="melodia").v("A2", inst, -1, t[i], oit=1 if inst != "violao" else 0, pan=-pan, de=i * 2, ate=i * 2 + 2, cam="melodia")
    p.v("B*", "flauta", 0, fim, oit=1, pan=-.35).v("B*", "clarinete", -2, _baixa(fim.replace("#7", "7"), 2).replace("6 - - - - - - -", "5 - - - - - - -"), oit=1, pan=.35).v("B2", "violoncelo", -5, "1 - - - 5 - - - | 3 - - - 1 - - -", rel=True, oit=0, pan=.1).v("C", "violoncelo", 0, c, oit=0, cam="melodia").v("C", "violao", -8, "1 . 5 . 8 . 5 .", rel=True, oit=0, pan=.4)
    p.v("*", "halo", -11, "[1 5] - - - - - - -", rel=True, oit=0).v("*", "contrabaixo", -7, "1 - - - . . . .", rel=True, oit=-1).v("*", "mesa", -15, "x....... | ........", pan=-.6).v("*", "lapis", -17, "......x. | ...x....", pan=.6); L.perigo(p)
    p.v("C", "assobio", -3, ". . . . . . . . | . . . . . . . . | 1 - 1 - 2 - 3 - | 5 - - - - - . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una"); return p


def palacio(): # um palíndromo: do meio em diante a música volta nota por nota
    p = Peca("palacio", 84, 64, "lidia", sala="igreja", alvo=-19.5, eco=.8)
    ida = "1 . 1 . 2 . 3 . | 6 . . 8 . . 9 . | 8 . 6 . 3 . 6 . | 8 . . 6 . . 4 . | 5 . 5 . 8 . 10 . | 9 . . 7 . . 5 . | 6 . 4 . 2 . 4 . | 5 . . 3 . . 1 ."
    volta = " | ".join(" ".join(reversed(c.split())) for c in reversed(ida.split("|"))); ac = "1 2M 6 4d 1 5 2M 1"
    p.sec("A", ac).sec("B", " ".join(reversed(ac.split()))); p.forma("A B A2 B2", A=.85, B=.85, A2=1., B2=1.)
    p.v("A", "celesta", 0, ida, oit=1, pan=-.4).v("B", "celesta", 0, volta, oit=1, pan=.4).v("A2", "harpa", 0, ida, oit=1, pan=-.4, cam="melodia").v("B2", "harpa", 0, volta, oit=1, pan=.4, cam="melodia").v("A2 B2", "flauta", -5, "5 - - - - - 3 - | 5 - - - - - 1 -", rel=True, oit=1, pan=0)
    p.v("*", "cordas", -9, "[1 3 5] - - - - - - -", rel=True, oit=0).v("*", "contrabaixo", -8, "1 - - - - - . .", rel=True, oit=-2).v("*", "harpa", -9, "1 5 8 10 10 8 5 1", rel=True, oit=-1).v("A2 B2", "vidro", -13, "[5 8] - - - - - - -", rel=True, oit=1).v("*", "triangulo", -20, "x......x", pan=-.5); L.perigo(p)
    p.v("A*", "assobio", -4, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 1 . 1 . 2 . 3 . | 5 - - - . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una", pan=-.4).v("B*", "assobio", -4, ". . . . . . . . | . . . . . . . . | . . . . 5 - - - | 3 . 2 . 1 . 1 . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una", pan=.4); return p


def carcereiro(): # chaves e passos
    p = Peca("carcereiro", 126, 50, "dorica", sala="porao", alvo=-15.5, eco=.7)
    p.sec("A", "1 1 4 1 1 1 5m 1").sec("B", "4 4 b6 b6 2m 5M 1 5M").sec("C", "1 b7 b6 5M 1 b7 b6 5M".replace("b7", "7")); p.forma("A A2 B C A3 B2", A=.9, C=.86, B2=1.1)
    a = "1 . 1 3 . 4 5 . | 5 4 3 1 . . . . | 4 . 4 6 . 7 8 . | 8 7 5 3 . . . . | 1 . 1 3 . 4 5 . | 8 . 7 . 5 . 4 . | 5 5 7 7 9 9 11 11 | 8 - - . . . . . "
    b = "8 . 8 6 . 6 4 . | 6 8 11 8 6 . . . | b13 . 10 8 . 8 b6 . | 8 b6 3 1 b6 . . . | 2 4 6 9 11 9 6 4 | 5 #7 9 11 9 #7 5 4 | 3 . 1 . 3 . 5 . | #7 . . #7 5 . . ."
    p.v("A A3", "saxGrave", 0, a, oit=0, pan=-.1, cam="melodia", curto=.8).v("A2", "trombone", 0, a, oit=0, pan=.1, cam="melodia", curto=.8).v("A3", "trombone", -3, a, oit=0, pan=.25, cam="melodia", curto=.75).v("B*", "metais", 0, b, oit=0, cam="melodia", curto=.8).v("C", "violino", 0, "10 - - 8 5 - 8 - | 9 - - 7 4 - 7 - | 8 - - b6 3 - b6 - | 5 - #7 - 9 - . . | 12 - - 10 8 - 10 - | 11 - - 9 7 - 9 - | 10 - - 8 b6 - 8 - | #7 - 9 - 11 - 9 -", oit=1, cam="melodia")
    p.v("*", "baixoEletrico", -4, "1 . 1 . 1 . 5 . | 1 . 1 . 1 5 1 >", rel=True, oit=-1)
    p.v("*", "abafada", -8, "1 . . 1 . . 1 .", rel=True, oit=0, pan=.35).v("*", "orgao", -13, "[1 3 5]' . . . . [1 3 5]' . .", rel=True, oit=1, pan=-.35)
    p.v("*", "bumbo", -5, "x...x... | x...x.x.").v("*", "caixa", -8, "..x...x. | ..x..xxo", pan=.1).v("*", "triangulo", -10, "..xm..x. | .x..xm.x", pan=.45).v("*", "bloco", -12, "xb.xb.xx", pan=-.45).v("*", "mesa", -9, "x..x..x.", pan=-.2).v("* -C", "prato", -13, "x....... | ........ | ........ | ........")
    p.v("A*", "assobio", -1, "1 1 2 3 5 - 8 - | - - - - . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una").v("*", "viola", -3, "1 3 5 8 10 8 5 3 | [1 5 8]' . [1 5 8]' [3 5 8]t - - - .", rel=True, oit=1, cam="cinco", pan=-.35).v("*", "timpano", -4, "1 . 1 1 . 1 1 .", rel=True, oit=-1, cam="aperto").v("*", "tremulo", -6, "[1 5 8] - - - - - - -", rel=True, oit=1, cam="aperto"); L.virada(p); return p


def prefeito(): # cânone: o irmão repete tudo um compasso depois, ao contrário
    p = Peca("prefeito", 144, 54, "harmonica", sala="salao", alvo=-15)
    p.sec("A", "1 1 5 5 1 1 5 1").sec("B", "4 4 1 1 5 5 1 1").sec("C", "6 6 4 4 2d 2d 5 5"); p.forma("A B A2 C B2", A=.92, C=.86, B2=1.1)
    a = "8 . 5 . 3 . 1 . | 3 - 5 - 8 - . . | 7 . 5 . 4 . 2 . | 4 - 5 - 7 - . . | 8 8 5 5 3 3 1 1 | 3 5 8 10 8 5 3 . | 9 . 7 . 5 . 7 . | 8 - - . 8 . . . "
    b = "11 - 10 8 6 - 4 . | 8 6 4 6 8 - . . | 10 - 9 8 5 - 3 . | 5 3 1 3 5 - . . | 7 9 11 9 7 5 4 2 | 5 7 9 7 5 4 2 0 | 1 1 2 3 5 - 8 - | 8 . . 8 8 . . ."
    c = "10 - - 8 6 - 8 - | 10 - 13 - 10 - . . | 11 - - 8 6 - 8 - | 11 - 13 - 11 - . . | 9 - - 6 4 - 6 - | 9 - 11 - 13 - . . | 12 - 11 - 9 - 7 - | 5 - 7 - 9 - 11 -"
    def atraso(t): cs = [c_.strip() for c_ in _avesso(t, 6).split("|")]; return " | ".join(cs[-1:] + cs[:-1])
    p.v("A*", "metais", 0, a, oit=1, pan=-.5, curto=.85, cam="melodia").v("A*", "orgaoIgreja", -4, atraso(a), oit=1, pan=.55, curto=.8, cam="melodia").v("B*", "trompete", 0, b, oit=0, pan=-.5, cam="melodia", curto=.85).v("B*", "orgaoIgreja", -4, atraso(b), oit=1, pan=.55, curto=.8, cam="melodia").v("C", "violino", 0, c, oit=1, pan=-.4, cam="melodia").v("C", "violoncelo", -1, _baixa(c, 7), oit=0, pan=.4, cam="melodia")
    p.v("*", "cordasVivas", -8, "1' 5' 1' 5' 1' 5' 1' 5'", rel=True, oit=0).v("*", "baixoEletrico", -5, "1 . 1 1 . 1 5 . | 1 . 1 1 . 1 5 >", rel=True, oit=-1).v("B* C", "coro", -11, "[1 3 5] - - - - - - -", rel=True, oit=1)
    p.v("*", "bumbao", -6, "x..x..x. | x..x.xx.").v("*", "caixaClara", -8, "..x...x. | ..x..xxx", vira="xxxxxxxx").v("*", "lapis", -12, "xoxoxoxo", pan=-.5).v("*", "lapis", -12, "oxoxoxox", pan=.5).v("*", "prato", -12, "x....... | ........ | ........ | ........")
    p.v("B*", "assobio", -1, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 1 1 2 3 5 - 8 - | - - - - . . . .", oit=2, cam="una").v("*", "viola", -3, "1 3 5 8 10 8 5 3 | [1 5 8]' . [1 5 8]' [3 5 8]t - - - .", rel=True, oit=1, cam="cinco", pan=-.35).v("*", "timpano", -4, "1 . 1 1 . 1 1 .", rel=True, oit=-1, cam="aperto").v("*", "tremulo", -6, "[1 5 8] - - - - - - -", rel=True, oit=1, cam="aperto"); L.virada(p); return p


def fogueira(): # o tema do motel com uma voz só
    p = Peca("fogueira", 72, 57, "menor", sala="campo", alvo=-21)
    p.sec("A", "1 4 5m 1 1 4 7 1").sec("B", "6 4 1 5m 6 5M 1 1"); p.forma("A B A2 B2", A=.85)
    b = "8 - - 6 3 - 6 - | 6 - - - 4 - . . | 5 - - 3 1 - 3 - | 2 - - - . . . . | 6 - - 8 10 - 8 - | #7 - - 9 5 - 2 - | 8 - - - - - - - | . . . . . . . ."
    p.v("A", "clarinete", 0, DELA, oit=0, pan=-.15).v("B", "clarinete", 0, b, oit=0, pan=-.15).v("A2", "gaita", 0, DELA, oit=1, pan=-.15).v("B2", "gaita", 0, b, oit=1, pan=-.15).v("B2", "violoncelo", -5, "1 - - - 5 - - - | 3 - - - 1 - - -", rel=True, oit=0, pan=.25)
    p.v("*", "violao", -5, "1 . 5 8 10 8 5 .", rel=True, oit=-1, pan=.25).v("*", "contrabaixo", -9, "1 - - - . . . .", rel=True, oit=-1).v("A2 B*", "cordas", -13, "[1 5 10] - - - - - - -", rel=True, oit=-1).v("*", "assobio", -4, ". . . . . . . . | . . . . . . . . | . . . . . . . . | 1 1 2 3 5 - - . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una", pan=.3); return p


def meia(): # tema da Meia: metade das notas, o resto você imagina
    p = Peca("meia", 118, 64, "dorica", sala="bar", alvo=-18, balanco=.14)
    p.sec("A", "1 4 1 5m 1 4 b7 1".replace("b7", "7")).sec("B", "4 4 1 1 3 7 5M 1"); p.forma("A B A2 B2", A=.88)
    a = "5 . 8 . 7 . . . | 6 . 4 . . . . . | 5 . 8 . 10 . . . | 9 . 7 . . . . . | 5 . 8 . 7 . . . | 6 . 8 . 11 . . . | 11 . 9 . 7 . 4 . | 5 . . . . . . ."
    b = "11 . . 10 8 . 6 . | 8 . . . . . . . | 10 . . 8 7 . 5 . | 3 . . . . . . . | 10 . . 9 7 . 5 . | 9 . . 7 4 . . . | 9 . #7 . 5 . 4 . | 3 . 1 . . . . ."
    p.v("A", "pizz", 0, a, oit=1, cam="melodia").v("B*", "clarinete", 0, b, oit=0, curto=.7).v("A2", "surdina", 0, a, oit=0, cam="melodia", curto=.8).v("*", "violao", -8, "[1 3 5]' . . [3 5 7]' . . [3 5 7]' .", rel=True, oit=0, pan=.3).v("*", "baixo", -4, "1 . . 5 . . 8 . | 1 . . 5 . . 3 >", rel=True, oit=-1)
    p.v("*", "estalo", -12, "..x...x.", pan=.2).v("*", "vassourinha", -14, "x.gxg.xg", pan=-.3).v("*", "bumboSeco", -11, "x..x...."); return p

"""Ato 4: Abaixo de Zero. Tudo que era de cima, do avesso: a vila de trás para a frente, a dívida que dança, e duas vozes que só se encontram uma vez."""
import re
from partitura import Peca
import levadas as L
import a0_vila


def _reverso(t):
    """A melodia de trás para a frente, de verdade: a última nota vira a primeira e cada uma dura o que durava."""
    cs = [c.split() for c in t.strip().strip("|").split("|")]; notas = []; tam = len(cs[0])
    for x in [x for c in cs for x in c]:
        if x == "-" and notas and notas[-1][0] != ".": notas[-1][1] += 1
        else: notas.append([x, 1])
    casas = [y for x, n in reversed(notas) for y in [x] + ["-" if x != "." else "."] * (n - 1)]
    return " | ".join(" ".join(casas[i:i + tam]) for i in range(0, len(casas), tam))
def _desce(t, eixo): return re.sub(r"(?<![#b\d])-?\d+", lambda q: str(2 * eixo - int(q[0])), t)


def _luta(p):
    p.v("*", "viola", -3, "1 3 5 8 10 8 5 3 | [1 5 8]' . [1 5 8]' [3 5 8]t - - - .", rel=True, oit=1, cam="cinco", pan=-.35).v("*", "tuba", -2, "1 . 5' . 1 . 5' . | 1 . 5' . 1 3 5 >", rel=True, oit=-1, cam="treze", pan=.25)
    p.v("*", "fagote", -3, "1' . 8' . 5' . 3' . | 1' . . . 1' . . .", rel=True, oit=-1, cam="quatro", pan=.4).v("*", "timpano", -4, "1 . 1 1 . 1 1 .", rel=True, oit=-1, cam="aperto").v("*", "tremulo", -6, "[1 5 8] - - - - - - -", rel=True, oit=1, cam="aperto")


def queda(): # cair, cair, e no meio começar a cair para cima. O vidro soa aos 18 segundos, quando a corrida passa do zero
    p = Peca("queda", 160, 52, "frigia", sala="igreja", alvo=-15.5, eco=.8)
    p.sec("A", "1 1 2 2 1 1 2 2").sec("B", "6 6 5M 5M").sec("Z", "1M 1M", .5).sec("C", "1M 2 1M 2 6 7m 1M 1M"); p.forma("A B Z C C2", A=.9, C2=1.12)
    a = "15 - - 12 - - 10 - | 8 - - 5 - - 3 - | 13 - - 11 - - 9 - | 6 - - 4 - - 2 - | 15 - - 12 - - 10 - | 8 - - 5 - - 3 - | 11 9 6 4 9 6 4 2 | 6 4 2 -1 2 - . . "
    b = "13 - 12 - 10 - 8 - | 6 - 8 - 10 - - . | 5 - #7 - 9 - 11 - | 12 - 11 - 9 - #7 -"
    c = "1 - - #3 - - 5 - | 6 - - 9 - - 11 - | 8 - - #10 - - 12 - | 13 - - 11 - - 9 - | 10 - - 13 - - 15 - | 14 - - 11 - - 9 - | 8 #10 12 15 12 #10 8 12 | 15 - - - - - . ."
    p.v("A", "violino", 0, a, oit=1, cam="melodia").v("B", "metais", 0, b, oit=0, cam="melodia").v("C*", "violino", 0, c, oit=1, cam="melodia").v("C*", "trompa", -4, c, oit=0, cam="melodia", pan=.25).v("Z", "vidro", 0, "8 - - - - - - - | - - - - - - - -", oit=1, cam="melodia")
    p.v("A B", "harpa", -9, "15 12 10 8 12 10 8 5 10 8 5 3 8 5 3 1", 4, rel=True, oit=0, pan=.35).v("C*", "harpa", -9, "1 3 5 8 3 5 8 10 5 8 10 12 8 10 12 15", 4, rel=True, oit=0, pan=-.35).v("*", "cordasVivas", -8, "1' 1' 5' 1' 1' 5' 1' 5'", rel=True, oit=0) .v("* -Z", "contrabaixo", -5, "1' . 1' . 1' . 1' >", rel=True, oit=-1).v("*", "coro", -9, "[1 3 5] - - - - - - -", rel=True, oit=1)
    p.v("* -Z", "bumbao", -6, "x..x..x.").v("* -Z", "caixaClara", -9, "x.ggx.ggx.gxx.gg", 4, vira="xxxxxxxxxxxxxxxx").v("* -Z", "prato", -11, "x....... | ........").v("*", "tique", -15, "xoxoxoxo", pan=.4)
    p.v("*", "timpano", -4, "1 . 1 1 . 1 1 .", rel=True, oit=-1, cam="aperto"); return p


def lago(): # o tema da Una com notas faltando. É onde estão os que foram zerados
    p = Peca("lago", 54, 64, "lidia", sala="gelo", alvo=-21.5, eco=1.5)
    p.sec("A", "1 1 6 6 2M 2M 1 1").sec("B", "6 3m 1 5 6 2M 1 1"); p.forma("A B A2", A=.85, B=1.)
    p.v("A", "vidro", 0, "1 - . . 2 - . . | 5 - - - . . . . | 1 - 1 - . . 3 - | . . . . 8 - - - | . . . . . . . . | 2 - . . . . 6 - | 5 - - - - - - - | . . . . . . . .", oit=1, cam="melodia").v("B", "violoncelo", 0, "3 - - - 6 - 5 - | 5 - - - 3 - - - | 1 - - - 3 - 5 - | 7 - - - - - . . | 8 - - - 6 - 3 - | 4 - - - 2 - - - | 3 - - - - - 1 - | 1 - - - - - . .", oit=0, cam="melodia").v("A2", "celesta", 0, "1 - . . 2 - . . | 5 - - - . . . . | 1 - 1 - . . 3 - | . . . . 8 - - - | . . . . . . . . | 2 - . . . . 6 - | 5 - - - - - - - | . . . . . . . .", oit=1, cam="melodia").v("A2", "vidro", -7, "[5 8] - - - - - - -", rel=True, oit=1)
    p.v("*", "cordas", -10, "[1 5 10] - - - - - - -", rel=True, oit=-1).v("*", "contrabaixo", -8, "1 - - - - - - - | 1 - - - - - . .", rel=True, oit=-2).v("*", "harpa", -12, ". . 5 . 9 . 12 . | . . . . . . . .", rel=True, oit=0, pan=.4).v("*", "sinos", -15, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . 5 .", oit=0, pan=-.5)
    p.v("A*", "assobio", -5, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 5 - 3 - 2 - 1 - | 1 - - - - - . .", oit=2, cam="una", pan=.3); return p


def avesso(): # a vila de trás para a frente. A mesma rua, embaixo do chão
    p = Peca("avesso", 100, 60, "menor", sala="porao", alvo=-19)
    a = "1 1 2 . 1 1 2 . | 3 2 1 2 -2 - - . | 1 1 2 . 3 3 4 . | 5 4 3 4 2 - - . | 1 1 2 . 1 1 2 . | 3 5 4 3 6 - 5 . | 4 4 3 2 3 3 2 1 | 2 2 1 0 1 - . ."
    b = "6 - 5 - 4 - 3 4 | 5 - 3 - 1 - . . | 6 - 5 - 4 - 3 2 | 2 - - - 5 - . . | 4 - 3 - 2 - 4 - | 3 - 5 - 8 - 7 5 | 6 6 5 4 2 2 4 2 | 1 - 1 - 1 1 2 -"
    p.sec("A", "1/5M 4 6 1 5m 1 5m 1").sec("B", "1 5M/4 6 2 5M 4 1 4").sec("C", "6 3 4 1 2 6 5M 5M"); p.secs["A"] = [x.split("/") for x in "1/5m 4 6 1 5m 1 5m 1".split()]; p.secs["B"] = [x.split("/") for x in "1 4/2 1/6 2 5m 4 1/3 4".split()]; p.forma("B A C B2 A2", B=.85, C=.9)
    ar, br = _reverso(a), _reverso(b)
    p.v("A", "marimba", 0, ar, oit=1, pan=.12, cam="melodia").v("B", "clarinete", 0, br, oit=0, pan=-.08).v("C", "corne", 0, "8 - 6 - 3 - 5 - | 7 - 5 - 3 - . . | 6 - 4 - 1 - 3 - | 5 - 3 - 1 - . . | 4 - 6 - 9 - 8 - | 8 - 6 - 3 - . . | 2 - 5 - #7 - 9 - | #7 - 5 - 2 - . .", oit=0, cam="melodia").v("A2", "marimba", 0, ar, oit=1, pan=.12, cam="melodia").v("A2", "clarinete", -6, "5 - - - 3 - - - | 1 - - - - - . .", rel=True, oit=1, pan=-.3).v("B2", "ocarina", 0, br, oit=1, pan=-.08)
    p.v("*", "violao", -8, "[3 5 8]' . [3 5 8]' . [3 5 8]' . [3 5 8]' .", rel=True, pan=-.35).v("*", "tuba", -5, ". 5' . . . 1' . . | . 5' . 5' . 1' . .", rel=True, oit=-1).v("*", "cordas", -13, "[1 5 10] - - - - - - -", rel=True, oit=-1)
    p.v("*", "aro", -14, "gx...x.. | gxg..x..", pan=-.1).v("*", "lapis", -13, "oxo.xo.x | xox.xo.x", pan=-.25).v("*", "bumbo", -11, "...x...x"); L.perigo(p)
    p.v("A*", "assobio", -4, "8 - 5 - 3 - 2 - | 1 - 1 - - - . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una", pan=-.2); return p


def vermelho(): # brega de bairro que deve e se diverte
    p = Peca("vermelho", 126, 57, "menor", sala="rua", alvo=-16.5)
    p.sec("A", "1 1 4 4 7 7 3 5M").sec("B", "6 7 1 1 6 7 5M 5M").sec("C", "4 7 3 6 4 5M 1 1"); p.forma("A B A2 C B2", A=.88, B2=1.1)
    a = "5 . 5 5 8 . 7 5 | 5 - 3 - 1 - . . | 6 . 6 6 8 . 6 4 | 4 - - - . . 3 4 | 4 . 4 4 7 . 9 7 | 7 - 4 - 2 - . . | 5 . 5 5 7 . 10 9 | 9 - - - #7 - . ."
    b = "10 - 10 8 6 - 8 . | 11 - 9 7 4 - 7 . | 8 - - 7 5 - 3 - | 5 - - - . . . . | 10 - 10 8 6 - 8 . | 11 - 9 11 14 - 11 . | 12 - - 11 9 - #7 - | 5 - - - . . . ."
    c = "8 - 6 - 4 - 6 8 | 9 - 7 - 4 - . . | 10 - 7 - 5 - 7 10 | 8 - 6 - 3 - . . | 11 - 8 - 6 - 8 11 | 9 - #7 - 5 - #7 9 | 8 - 5 - 3 - 2 - | 1 - - - . . . ."
    p.v("A", "guitarraLimpa", 0, a, oit=1, pan=-.1, cam="melodia").v("B*", "saxAlto", 0, b, oit=0, pan=.05, cam="melodia").v("A2", "acordeao", 0, a, oit=1, pan=-.1).v("A2", "guitarraLimpa", -7, "1 5 8 5 3 5 8 5", rel=True, oit=1, pan=.35).v("C", "sax", 0, c, oit=0, cam="melodia").v("B2", "vozes", -4, b, oit=0, pan=-.25, cam="melodia")
    p.v("*", "orgaoTremulo", -9, ". [1 3 5]' . [1 3 5]' . [1 3 5]' . [1 3 5]'", rel=True, oit=0, pan=.35).v("*", "guitarraLimpa", -12, ". . [3 5 8]' . . [3 5 8]' . .", rel=True, oit=1, pan=-.4).v("*", "baixoEletrico", -3, "1 . . 1 5 . 8 . | 1 . . 1 5 . 5 >", rel=True, oit=-1)
    p.v("*", "bumbo", -6, "x...x..x..x.x... | x...x..x..x.x.x.", 4).v("*", "caixa", -9, "...x..x....x..x. | ...x..x....x..xg", 4).v("*", "timbales", -13, "x.xxb.x.x.xxb.bb", 4, pan=.35).v("*", "ganza", -14, "xogoxogoxogoxogo", 4, pan=-.45).v("B* C", "agogo", -18, "x.b.x.bb", pan=.55).v("*", "palma", -16, "....x...", pan=-.2)
    p.v("A*", "assobio", -3, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 10 - 7 - 5 - 4 - | 5 - - - . . . . ", oit=1, cam="una", pan=.25)
    p.vozes[-1]["texto"] = "8 5 3 2 1 - 1 - | - - - - . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . ."; p.vozes[-1]["oit"] = 2; L.perigo(p); return p


OITO = "1' . 1' 2 3' . 5' . | 8' . 5' . 3 - . . | 2' . 2' 3 4' . 6' . | 5' . 4' . 2 - . . | 1' . 1' 2 3' . 5' . | 8' . 10' . 8 - . . | 9' . 7' . 5' . 4' . | 3 - . . . . . ." # a marcha do Fiscal Oito: engomada
MENOS_OITO = "15 13 12 . 10 . 8 . | 5 6 8 10 8 - . . | 14 . 13 11 9 . 6 . | 7 9 11 9 7 - . . | 15 13 12 . 10 . 8 . | 5 8 5 3 5 - . . | 4 6 9 11 9 7 5 7 | 8 - . . . . . ." # o avesso dela: o menino que ria


def pensao(): # duas vozes que moram no mesmo quarto e nunca tocam juntas
    p = Peca("pensao", 104, 58, "maior", sala="quarto", alvo=-18.5, balanco=.06)
    p.sec("A", "1 1 2 5 1 1 5 1").sec("B", "1 1 5 5 1 1 2/5 1").sec("C", "4 1 4 1 2M 2M 5 5"); p.forma("A B C A2 B2", C=.85)
    p.v("A*", "fagote", 0, OITO, oit=0, pan=-.4, cam="melodia").v("A*", "marcha", -11, "x..gx.gg | x.ggx.xg", pan=-.35).v("A*", "tuba", -6, "1' . 5' . 1' . 5' .", rel=True, oit=-1, pan=-.3).v("A*", "tique", -14, "x.x.x.x.", pan=-.5)
    p.v("B*", "pife", 0, MENOS_OITO, oit=1, pan=.4, cam="melodia").v("B*", "banjo", -9, "1' [3 5 8]' . [3 5 8]' 1' [3 5 8]' . [3 5 8]'", rel=True, oit=0, pan=.3).v("B*", "estalo", -12, "..x...x.", pan=.45).v("B*", "baixo", -6, "1 . . 5 . . 1 >", rel=True, oit=-1, pan=.2)
    p.v("C", "clarinete", -1, "6 - - - 8 - 6 - | 5 - - - 3 - . . | 6 - - - 8 - 11 - | 10 - - - 8 - . . | 9 - - - 6 - #4 - | 6 - - - 9 - - - | 7 - - - 5 - - - | 2 - - - - - . .", oit=0).v("*", "violao", -10, "1 . 5 . 8 . 5 .", rel=True, oit=-1).v("C", "cordas", -12, "[1 5 10] - - - - - - -", rel=True, oit=-1); return p


def abraco(): # as duas ao mesmo tempo. E fecha
    p = Peca("abraco", 92, 58, "maior", sala="campo", alvo=-17)
    p.sec("P", "1 5 4 5", .65).sec("A", "1 1 2/4 5 1 1 5 1").sec("F", "4 5 1 1", .7); p.forma("P A A2 F", A=.9, A2=1.12)
    menos = "15 13 12 . 10 . 8 . | 5 6 8 10 8 - . . | 13 . 11 9 11 . 13 . | 12 11 9 7 9 - . . | 15 13 12 . 10 . 8 . | 5 8 10 12 10 - . . | 11 9 7 9 11 9 7 9 | 10 - - - . . . ."
    p.v("A", "fagote", 0, OITO.replace("'", ""), oit=0, pan=-.3, cam="melodia").v("A", "pife", -2, menos, oit=1, pan=.3, cam="melodia").v("A2", "trompa", 0, OITO.replace("'", ""), oit=0, pan=-.25, cam="melodia").v("A2", "violino", -1, menos, oit=0, pan=.25, cam="melodia").v("A2", "flauta", -6, menos, oit=0, pan=.4, cam="melodia").v("P", "piano", 0, "8 - - - 5 - - - | 7 - - - 2 - - - | 6 - - - 4 - - - | 5 - - - - - . .", oit=1, cam="melodia").v("F", "violoncelo", 0, "8 - - - 6 - - - | 7 - - - 5 - - - | 8 - - - - - - - | - - - - . . . .", oit=0, cam="melodia")
    p.v("*", "harpa", -9, "1 5 8 10 12 10 8 5", rel=True, oit=-1, pan=.2).v("*", "cordas", -9, "[1 3 5 8] - - - - - - -", rel=True, oit=0).v("*", "contrabaixo", -6, "1 - - - 5 - - >", rel=True, oit=-1).v("A2", "timpano", -9, "1 . . . . . 5 5", rel=True, oit=-1, cam="ritmo").v("A2", "prato", -12, "x....... | ........ | ........ | ........").v("A*", "caixaClara", -16, "x..gx.ggx..gxggg", 4)
    return p


def leilao(): # quem dá mais? A música não sabe parar de subir
    p = Peca("leilao", 118, 55, "harmonica", sala="salao", alvo=-17)
    p.sec("A", "1 1 5 5 1 1 5 1").sec("B", "4 4 1 1 5 5 1 5").sec("C", "b2 b2 b6 b6 4 4 5 5".replace("b6", "6")); p.forma("A B C A2 B2", A=.85, B=.95, A2=1.05, B2=1.18)
    a = "1' 1' 1' . 3 - 1 . | 5' 5' 5' . 8 - 5 . | 2' 2' 2' . 4 - 2 . | 5' 5' 5' . 7 - 5 . | 3' 3' 3' . 5 - 3 . | 8' 8' 8' . 10 - 8 . | 7' 7' 9' . 11 - 9 . | 8 . 8 . 8 . . ."
    b = "6' 6' 6' . 8 - 6 . | 8' 8' 8' . 11 - 8 . | 5' 5' 5' . 8 - 5 . | 8' 8' 8' . 10 - 8 . | 7' 7' 7' . 9 - 7 . | 9' 9' 9' . 11 - 9 . | 10' 10' 10' . 12 - 10 . | 11 9 7 5 4 2 0 -2"
    c = "b9 - - 8 6 - 4 - | 6 - 8 - b9 - - . | 8 - - 6 3 - 6 - | 8 - 10 - 13 - - . | 11 - - 10 8 - 6 - | 8 - 11 - 13 - - . | 12 - 11 - 9 - 7 - | 5 - 7 - 9 - 11 -".replace("6 - 4", "b6 - 4", 1).replace("b9 - - 8 b6 - 4 - | 6 -", "b9 - - 8 b6 - 4 - | 6 -")
    p.v("A*", "xilofone", 0, a, oit=2, pan=-.05, cam="melodia").v("B*", "trombone", 0, b, oit=0, cam="melodia", curto=.8).v("C", "violino", 0, c, oit=1, cam="melodia").v("A2", "clarinete", -4, a, oit=1, pan=.3, cam="melodia").v("B2", "trompete", -4, b, oit=1, pan=.3, cam="melodia", curto=.8)
    p.v("*", "pianoBar", -8, "1' [3 5 8]' 5' [3 5 8]' 1' [3 5 8]' 5' [3 5 8]'", rel=True, oit=0, pan=.3).v("*", "tuba", -5, "1' . 5' . 1' . 5' >", rel=True, oit=-1).v("* -A", "cordasVivas", -11, "[1 3 5]' . [1 3 5]' . [1 3 5]' . [1 3 5]' .", rel=True, oit=1, pan=-.3)
    p.v("*", "bloco", -10, "x.b.x.b.xxb.x.bb", 4, pan=.4).v("*", "caixa", -13, "..g.x.g...g.x.gg", 4).v("*", "bumbo", -9, "x...x...").v("*", "tique", -13, "xxxxxxxx", pan=-.5).v("B2 A2", "caixaClara", -11, "ggggxgggggggxgxg", 4); return p


def leilaoFim(): # o último lote. A mesma música, sem fôlego
    p = leilao(); p.nome = "leilaoFim"; p.bpm = 158; p.alvo = -15.8; p.v("*", "timpano", -7, "1 . 1 1 . 1 1 1", rel=True, oit=-1, cam="ritmo").v("*", "tremulo", -9, "[1 5 8] - - - - - - -", rel=True, oit=1, cam="base"); return p


def nevasca(): # branco. Um passo de cada vez
    p = Peca("nevasca", 66, 50, "menor", sala="gelo", alvo=-20, eco=1.3)
    p.sec("A", "1 1 6 6 4 4 5m 5m").sec("B", "6 7 1 1 4 6 2d 5M"); p.forma("A B A2 B2", A=.8, A2=.95, B2=1.1)
    a = "5 - - - 8 - 7 - | 5 - - - - - . . | 3 - - - 6 - 5 - | 3 - - - - - . . | 4 - - - 6 - 8 - | 8 - 6 - 4 - . . | 5 - - - 4 - 2 - | 2 - - - - - . . "
    b = "10 - - - 8 - 6 - | 9 - - - 7 - 4 - | 8 - - - - - 7 - | 5 - - - - - . . | 6 - 8 - 11 - - - | 10 - 8 - 6 - . . | 9 - - - 8 - 6 - | 5 - - - #7 - . ."
    p.v("A", "corne", 0, a, oit=1, cam="melodia").v("B*", "violoncelo", 0, b, oit=0, cam="melodia").v("A2", "trompa", 0, a, oit=0, cam="melodia").v("B2", "violino", -4, b, oit=1, pan=.3, cam="melodia")
    p.v("*", "tremulo", -10, "[1 3 5] - - - - - - -", rel=True, oit=1).v("*", "contrabaixo", -6, "1 - - - 1 - - .", rel=True, oit=-1).v("*", "halo", -11, "[1 5] - - - - - - -", rel=True, oit=0).v("*", "celesta", -15, "15 12 10 8 12 10 8 5 10 8 5 3 8 5 3 1", 4, rel=True, oit=1, pan=.4)
    p.v("*", "bumbao", -10, "x...o... | x...o.o.").v("*", "guizo", -19, "x...x...", pan=-.4); L.perigo(p)
    p.v("A*", "assobio", -5, ". . . . . . . . | . . . . . . . . | . . . . . . . . | 8 - 5 - 3 - 2 - | 1 - - - - - . . | . . . . . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una", pan=.35); return p


def conta(): # A Conta veio cobrar, e é você
    p = Peca("conta", 112, 45, "frigia", sala="porao", alvo=-14.8, eco=.7)
    p.sec("A", "1 1 2 1 1 1 7m 1").sec("B", "4m 4m 1 1 2 2 5M 5M").sec("C", "6 6 2 2 4m 4m 5M 5M"); p.forma("A A2 B C A3 B2", A=.92, A2=1., C=.9, B2=1.14)
    a = "1! - . 1 1 - 2 . | 1! - . . . . 8 . | 2! - . 2 4 - 2 . | 1 - - - . . . . | 1! - . 1 3 - 5 . | 8! - . 7 5 - 3 . | 7 - b9 - 7 - 4 . | 1 - - - . 1 1 1"
    b = "8 - - 6 b10 - - 8 | 11 - - 8 6 - - . | 10 - - 8 5 - - 8 | 12 - - 10 8 - - . | 9 - - 6 4 - - 6 | 11 - - 9 13 - - . | 12 - #10 - 9 - #7 - | 5 - #7 - 9 - 11 -".replace("#10", "11")
    c = "13 - - - 10 - 8 - | 12 - 10 - 8 - 6 - | 11 - - - 9 - 6 - | 13 - 11 - 9 - . . | b10 - - - 8 - 6 - | 11 - 8 - 6 - 4 - | 5 - 7 - 9 - #7 - | 12 - - - 11 - 9 -"
    c = c.replace("5 - 7 - 9", "5 - #7 - 9")
    p.v("A*", "metais", 0, a, oit=0, cam="melodia").v("A*", "saxGrave", -4, a, oit=0, pan=-.25, cam="melodia").v("B*", "trompa", 0, b, oit=0, cam="melodia").v("B*", "coro", -6, "[1 3 5] - - - - - - -", rel=True, oit=2).v("C", "violino", 0, c, oit=1, cam="melodia").v("B2", "trompete", -3, b, oit=1, pan=.25, cam="melodia")
    p.v("*", "guitarraSuja", -8, "[1 5]' [1 5]' . [1 5]' [1 5]' . [1 5]' .", rel=True, oit=0, pan=-.38).v("*", "guitarraSuja", -8, "[1 5]' [1 5]' . [1 5]' . [1 5]' . [1 5]'", rel=True, oit=0, pan=.38).v("*", "baixoPalheta", -4, "1 1 . 1 1 . 1 . | 1 1 . 1 . 1 5 >", rel=True, oit=0)
    p.v("*", "bumbo", -5, "x..x..x.x..x....", 4).v("*", "caixa", -7, "....x.......x..g", 4, vira="..x.x.xxx.xxxxxx").v("*", "bumbao", -8, "x....... | x.....x.").v("*", "mesa", -9, "....x...", pan=.3).v("*", "lapis", -12, "x.xxx.xxx.xxx.xx", 4, pan=.45).v("*", "prato", -11, "x....... | ........")
    p.v("A*", "assobio", -2, "8 5 3 2 1 - 1 - | - - - - . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . .", oit=3, cam="una", pan=.2); _luta(p); L.virada(p); return p


def lutaAbaixo(): # briga de quem deve com quem cobra
    p = Peca("lutaAbaixo", 138, 52, "menor", sala="rua", alvo=-15.5)
    p.sec("A", "1 1 4 1 6 7 1 5M").sec("B", "4 7 3 6 2d 5M 1 1").sec("C", "6 6 3 3 4 4 5M 5M"); p.forma("A A2 B C A3 B2", A=.9, C=.88, B2=1.12)
    a = "8! 5 3 . 2 1' . 1' | 3 - 5 . 3 1' . . | 8! 6 4 . 6 8' . 11' | 10 - 8 . 5 - . . | 10! 8 6 . 3 6' . 8' | 11 - 9 . 7 4' . . | 8 7 5 3 5 3 2 1 | 2 . 5 . #7 - . ."
    b = "11 - 10 8 6 - 8 . | 9 - 11 9 7 - 4 . | 10 - 9 7 5 - 7 . | 8 - 10 8 6 - 3 . | 9 - 8 6 4 - 6 . | 5 - #7 9 11 - 9 . | 8 5 3 2 1 . 5 . | 8 . 8 8 8 . . ."
    c = "13 - - 10 8 - - . | 10 - 8 - 6 - - . | 12 - - 10 7 - - . | 10 - 7 - 5 - - . | 11 - - 8 6 - - . | 8 - 11 - 13 - - . | 12 - 11 - 9 - #7 - | 9 - #7 - 5 - . ."
    p.v("A A3", "saxAlto", 0, a, oit=1, pan=-.1, cam="melodia", curto=.85).v("A2", "guitarraSuja", 0, a, oit=1, pan=.1, cam="melodia", curto=.85).v("A3", "trompete", -4, a, oit=1, pan=.3, cam="melodia", curto=.8).v("B*", "acordeao", 0, b, oit=1, pan=-.05).v("B2", "metais", -4, b, oit=0, pan=.25, cam="melodia").v("C", "saxAlto", 0, c, oit=0, cam="melodia")
    p.v("*", "orgao", -11, ". [1 3 5]' . [1 3 5]' . [1 3 5]' . [1 3 5]'", rel=True, oit=1, pan=.35).v("*", "guitarraLimpa", -10, "[1 5 8]' . [1 5 8]' . . [3 5 8]' . .", rel=True, oit=0, pan=-.38).v("*", "baixoEletrico", -3, "1 . 1 5 . 5 8 . | 1 . 1 5 . 5 3 >", rel=True, oit=-1)
    p.v("*", "bumbo", -6, "x...x..x..x.x...", 4).v("*", "caixa", -8, "...x..x....x..xg", 4, vira="..x.x.xxx.xxxxxx").v("*", "timbales", -13, "x.xxb.x.x.xxb.bb", 4, pan=.35).v("*", "chimbal", -14, "xoxoxoxa", pan=-.3).v("* -C", "prato", -12, "x....... | ........ | ........ | ........")
    p.v("B*", "assobio", -1, ". . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | 8 5 3 2 1 - 1 - | - - - - . . . .", oit=2, cam="una", pan=.2); _luta(p); return p


def menoscem(): # valsa doce demais. O chá está servido
    p = Peca("menoscem", 168, 60, "maior", tempos=3, sala="salao", alvo=-15)
    p.sec("A", "1 1 6m 6m 2 2 5 5 1 1 1M7 4 4m 1 5 1".replace("6m", "6").replace("1M7", "1M7")).sec("B", "4m 4m 1 1 2M 2M 5 5 4m 4m 3M 6 2 5 1 5").sec("C", "6 6 3M 3M 6 6 2M 2M 4m 4m 1 1 5+ 5+ 5 5".replace("5+", "b2")); p.forma("A B C A2 B2", A=.86, C=.92, B2=1.14)
    a = "5 - 6 | 5 - 3 | 8 - 10 | 8 - 6 | 9 - 8 | 6 - 4 | 7 - 9 | 5 - . | 5 - 6 | 5 - 8 | b7 - 10 | 8 - 6 | b6 - 8 | 5 - 3 | 2 - 7 | 1 - . "
    b = "8 - b10 | 11 - b10 | 8 - 5 | 3 - 5 | 9 - #11 | 13 - #11 | 9 - 7 | 5 - . | 8 - b10 | 11 - 8 | 7 - #5 | 6 - 3 | 4 6 9 | 7 9 11 | 8 - 5 | 7 9 11"
    c = "10 8 6 | 8 6 3 | 7 #5 3 | #5 7 10 | 13 10 8 | 10 8 6 | 9 6 #4 | 6 9 #11 | 11 b10 8 | b6 8 11 | 10 8 5 | 3 5 8 | b9 4 b6 | b9 11 b13 | 12 - 11 | 9 - 7"
    p.v("A", "vibrafone", 0, a, 1, oit=1, cam="melodia").v("B*", "violino", 0, b, 1, oit=0, cam="melodia").v("C", "xilofone", 0, c, 1, oit=1, cam="melodia").v("C", "metais", -5, "[1 3 5]! - - | [1 3 5]' . .", 1, rel=True, oit=0, pan=-.3).v("A2", "violino", 0, a, 1, oit=1, cam="melodia").v("A2", "vibrafone", -5, a, 1, oit=1, pan=.35, cam="melodia").v("B2", "trompete", -3, b, 1, oit=0, pan=.25, cam="melodia")
    p.v("*", "piano", -8, ". [3 5 8]' [3 5 8]'", 1, rel=True, oit=0, pan=.3).v("*", "contrabaixo", -5, "1 - . | 5 - .", 1, rel=True, oit=-1).v("*", "baixoEletrico", -7, "1 - . | 5 - .", 1, rel=True, oit=-1).v("*", "cordas", -11, "[1 3 5] - -", 1, rel=True, oit=1, pan=-.3).v("A*", "harpa", -12, "1 5 8 10 12 15 | . . . . . .", rel=True, oit=0, pan=.45)
    p.v("*", "bumbao", -7, "x.. | x..", 1).v("*", "caixaClara", -11, "..x.x. | ..x.xg").v("*", "triangulo", -16, "x..", 1, pan=.4).v("B* C", "prato", -13, "x.. | ... | ... | ...", 1)
    p.v("*", "timpano", -4, "1 . 1 . 1 .", rel=True, oit=-1, cam="aperto").v("*", "tremulo", -6, "[1 5 8] - - - - -", rel=True, oit=1, cam="aperto").v("*", "viola", -3, "1 3 5 8 5 3", rel=True, oit=1, cam="cinco", pan=-.35).v("*", "tuba", -2, "1 . 5' . 5' .", rel=True, oit=-1, cam="treze", pan=.25).v("*", "fagote", -3, "1' . 8' . 5' .", rel=True, oit=-1, cam="quatro", pan=.4); L.virada(p); return p


def gelo(): # o lago quebrando atrás de vocês
    p = Peca("gelo", 176, 52, "menor", sala="gelo", alvo=-15, eco=.5)
    p.sec("A", "1 1 6 6 4 4 5M 5M").sec("B", "6 7 1 1 6 7 1M 1M").sec("C", "4 4 1 1 2d 2d 5M 5M"); p.forma("A B A2 C B2", A=.92, C=.9, B2=1.14)
    a = "8 . 8 7 8 . 5 . | 8 9 10 9 8 . 5 . | 10 . 10 8 10 . 6 . | 10 11 13 11 10 . 8 . | 11 . 11 10 11 . 8 . | 8 10 11 13 11 . 8 . | 9 . 9 #7 9 . 5 . | #7 9 11 12 11 9 #7 5"
    b = "13 - - 10 8 - - . | 14 - - 11 9 - - . | 15 - - 12 10 - 8 - | 12 - - - - - . . | 13 - - 10 8 - 10 - | 11 - - 14 16 - 14 - | 15 - - - #10 - 12 - | 15 - - - . . . ."
    c = "11 - 10 - 8 - 6 - | 4 - 6 - 8 - . . | 12 - 10 - 8 - 5 - | 3 - 5 - 8 - . . | 9 - 11 - 13 - 11 - | 9 - 6 - 4 - . . | 5 - #7 - 9 - 11 - | 12 - 11 - 9 - #7 -"
    p.v("A*", "violino", 0, a, oit=1, cam="melodia", curto=.85).v("B*", "metais", 0, b, oit=0, cam="melodia").v("B*", "violino", -4, b, oit=1, pan=-.25, cam="melodia").v("A2", "trompete", -4, "1 - - - 5 - - - | 3 - - - - - . .", rel=True, oit=1, pan=.3).v("C", "trompa", 0, c, oit=0, cam="melodia")
    p.v("*", "cordasVivas", -8, "1' 1' 8' 1' 5' 1' 8' 5'", rel=True, oit=0, pan=.25).v("*", "contrabaixo", -5, "1' . 1' . 1' . 5' >", rel=True, oit=-1).v("*", "piano", -10, "[1 8]' . . [1 8]' . . [5 12]' .", rel=True, oit=-1).v("B* C", "coro", -9, "[1 3 5] - - - - - - -", rel=True, oit=1).v("*", "celesta", -14, "15 12 10 8 15 12 10 8", rel=True, oit=1, pan=.45)
    p.v("*", "bumbao", -6, "x..x..x. | x..x.xx.").v("*", "caixaClara", -8, "x.gxg.x.g.xgx.gg", 4, vira="xgxgxxgxxxgxxxxx").v("*", "prato", -11, "x....... | ........ | ........ | ........").v("*", "timpano", -7, "1 . . 1 . . 5 .", rel=True, oit=-1, cam="ritmo")
    p.v("B*", "assobio", -2, ". . . . . . . . | . . . . . . . . | 1 1 2 3 5 - 8 - | - - - - . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . .", oit=2, cam="una", pan=.2).v("*", "tremulo", -5, "[1 5 8] - - - - - - -", rel=True, oit=1, cam="aperto"); return p


def dezoito(): # quase nada. O ouvido fica esperando três batidas que não vêm
    p = Peca("dezoito", 56, 57, "menor", sala="quarto", alvo=-25)
    p.sec("A", "1 1 6 6 4 4 1 1 1 6 4 1"); p.forma("A")
    p.v("*", "violoncelo", 0, "1 - - - - - - - | - - - - - - . . | 3 - - - - - - - | - - - - - - . . | 4 - - - - - 3 - | 1 - - - - - . . | . . . . . . . . | . . . . . . . . | 5 - - - - - - - | 3 - - - - - 1 - | 1 - - - - - - - | - - - - . . . .", oit=0, cam="melodia").v("*", "piano", -5, ". . . . . . . . | . . . . 8 - - - | . . . . . . . . | . . . . 5 - - - | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . 8 - - - | . . . . . . . . | . . . . . . . .", oit=0, pan=.2, cam="melodia")
    p.v("*", "contrabaixo", -8, "1 - - - - - - -", rel=True, oit=-2).v("*", "tique", -15, "x.......", pan=.4); return p


def menosNove(): # o Menos: a guerrilheira que a Vó deixou de ser. A canção da Vó, com a coragem que sobrou
    p = Peca("menosNove", 78, 62, "dorica", tempos=3, sala="quarto", alvo=-19)
    p.sec("A", "1 7 4 1 1 3 7 5M").sec("B", "4 1 7 1 4 1 5M 1"); p.forma("A B A2 B2", A=.85)
    a = "5 - 8 - 7 - | 4 - 7 - . . | 6 - 8 - 6 - | 5 - - - . . | 5 - 8 - 10 - | 10 - 9 - 7 - | 9 - 7 - 4 - | 5 - - - . . "
    b = "11 - - 10 8 - | 10 - 8 - 5 - | 9 - - 7 4 - | 5 - - - . . | 8 - 6 - 4 - | 3 - 5 - 8 - | #7 - 5 - 2 - | 1 - - - . . "
    p.v("A", "violao", 0, a, oit=0, cam="melodia").v("B", "rabeca", 0, b, oit=0).v("A2", "rabeca", 0, a, oit=1).v("B2", "violao", 0, b, oit=0, cam="melodia").v("B2", "rabeca", -5, "5 - - - - - | 3 - - - - -", rel=True, oit=1, pan=.3).v("*", "violao", -8, "1 . [5 8] . [5 8] .", rel=True, oit=-1, pan=-.3).v("*", "contrabaixo", -8, "1 - - - . .", rel=True, oit=-1).v("A2 B2", "bumbao", -15, "x..... | x...o.").v("A2 B*", "harmonio", -13, "[1 5 10] - - - - -", rel=True, oit=0, pan=.2)
    return p


def subida(): # entre o zero e o um tem uma cidade
    p = Peca("subida", 96, 60, "lidia", sala="campo", alvo=-18)
    p.sec("P", "1 2M 1 2M", .7).sec("A", "1 5 6 2M 1 5 2M 5").sec("B", "6 3m 1 5 2M 2M 5 5"); p.forma("P A B A2", A=.88, A2=1.12)
    a = "1 1 2 3 5 - 8 - | 7 - 5 - 9 - . . | 8 8 9 10 13 - 10 - | 11 - 9 - 6 - . . | 5 5 6 8 10 - 12 - | 9 - 7 - 5 - . . | 6 - 9 - 11 - 13 - | 12 - - - 9 - . ."
    b = "13 - 12 - 10 - 8 - | 10 - 7 - 5 - . . | 12 - 10 - 8 - 5 - | 7 - 9 - 12 - . . | 11 - 9 - 6 - 9 - | 13 - 11 - 9 - . . | 12 - 9 - 7 - 9 - | 5 - - - - - . ."
    p.v("P", "vidro", 0, "5 - - - - - - - | 6 - - - - - - - | 8 - - - - - - - | 9 - - - - - . .", oit=1, cam="melodia").v("A", "flauta", 0, a, oit=1).v("B", "clarinete", 0, b, oit=0).v("A2", "violino", 0, a, oit=0, cam="melodia").v("A2", "flauta", -4, a, oit=1, pan=.3, cam="melodia")
    p.v("*", "harpa", -8, "1 5 8 10 12 10 8 5", rel=True, oit=0, pan=-.25).v("*", "cordas", -10, "[1 3 5] - - - - - - -", rel=True, oit=0).v("A* B", "baixo", -5, "1 - . 5 1 - . >", rel=True, oit=-1).v("A* B", "ganza", -16, "xogoxogoxogoxogo", 4, pan=.4).v("A2", "conga", -12, "x..om.x.x..om.xb", 4, pan=-.3).v("A2", "bumbo", -10, "x...x.o."); return p


def menosQuatro(): # o cobrador aposentado: o relógio, o fagote, e quatro notas que descem sempre até o mesmo lugar
    p = Peca("menosQuatro", 88, 50, "dorica", sala="quarto", alvo=-20.5)
    p.sec("A", "1 4 1 5m 1 4 5m 1").sec("B", "3 4 1 5m 6d 4 5m 1"); p.forma("A B A2", A=.86)
    a = "4 - 3 - 2 - 1 - | . . . . 1 2 3 4 | 5 - 4 - 3 - 1 - | 2 - - - . . . . | 4 - 3 - 2 - 1 - | . . . . 4 5 6 8 | 7 - 5 - 4 - 2 - | 1 - - - . . . ."
    b = "7 - 5 - 3 - 5 - | 8 - - 6 4 - - . | 5 - 3 - 1 - 3 - | 2 - 5 - 7 - - . | 8 - 6 - 3 - 6 - | 6 - 4 - 1 - 4 - | 4 - 3 - 2 - 0 - | 1 - - - . . . ."
    p.v("A*", "fagote", 0, a, oit=0, cam="melodia", pan=-.1).v("B", "violoncelo", 0, b, oit=0, cam="melodia", pan=.15).v("A2", "clarinete", -7, _reverso(a), oit=1, cam="melodia", pan=.35)
    p.v("*", "pizz", -8, "1' . [3 5]' . 1' . [3 5]' .", rel=True, oit=0, pan=.25).v("*", "contrabaixo", -7, "1 - - . 5 - - .", rel=True, oit=-1).v("B", "cordas", -14, "[1 3 5] - - - - - - -", rel=True, oit=0, pan=-.3)
    p.v("*", "tique", -13, "x.o.x.o.", pan=-.5).v("*", "lapis", -16, "........ | ....x.xx", pan=.4); return p


def circo(): # domingo eu te levo: a marcha do Oito, solta. No meio, a vírgula sai de trás da orelha
    p = Peca("circo", 126, 58, "maior", sala="quarto", alvo=-18.5)
    p.sec("A", "1 1 2 5 1 1 5 1").sec("B", "4 5 4 5").sec("C", "4 1 2 5 4 1 5 1"); p.forma("A B C A2", A=.88, B=.7, C=.95, A2=1.08)
    solta = OITO.replace("'", "")
    c = "8 6 8 6 4 - 6 - | 5 3 5 3 1 - 3 - | 6 4 6 4 2 - 4 - | 5 - 7 - 9 - . . | 8 6 8 6 11 - 8 - | 10 8 10 8 5 - 3 - | 7 - 9 - 7 - 5 - | 8 - 8 - 8 . . ."
    p.v("A", "acordeao", 0, solta, oit=1, cam="melodia").v("A2", "acordeao", 0, solta, oit=1, cam="melodia", pan=-.1).v("A2", "pife", -4, solta, oit=2, cam="melodia", pan=.3).v("C", "clarinete", 0, c, oit=0, cam="melodia", pan=.1)
    p.v("B", "vibrafone", 0, "4t - - - - - - - | 5t - - - - - - - | 6t - - - - - - - | 7 - 9 - 11 - 14 .", oit=1, cam="melodia") # o truque
    p.v("A* C", "tuba", -5, "1' . 5' . 1' . 5' .", rel=True, oit=-1, pan=-.2).v("A* C", "violao", -9, ". [3 5]' . [3 5]' . [3 5]' . [3 5]'", rel=True, oit=1, pan=.3).v("A* C", "marcha", -10, "x..gx.gg | x.ggx.xg", pan=.15)
    p.v("B", "caixaClara", -13, "gggggggggggggggg | gggggggggggggggg | gggggggggggggggg | ggggggggggggx...", 4, pan=-.2).v("A2", "bumbao", -9, "x...x...").v("A2 C", "triangulo", -16, "x.x.x.x.", pan=.45); return p


def tresCartas(): # três cartas, três frases. A terceira é quase toda buraco. O assobio só volta quando ela volta
    p = Peca("tresCartas", 63, 57, "menor", sala="quarto", alvo=-21.5)
    p.sec("A", "1 6 4 5").sec("B", "1 3 6 5").sec("C", "4 1 5 1").sec("D", "6 3 4 1"); p.forma("A B C D", A=.85, B=.92, C=.82, D=1.)
    p.v("A", "violoncelo", 0, "5 - - 4 3 - 1 - | 3 - - - 1 - . . | 4 - - 3 4 - 6 - | 5 - - - - - . .", oit=0, cam="melodia", pan=-.1).v("B", "violoncelo", 0, "8 - - 7 5 - 3 - | 5 - - 7 5 - . . | 6 - - 5 3 - 1 - | 2 - - - - - . .", oit=0, cam="melodia", pan=-.1)
    p.v("C", "violoncelo", 0, "6 - . . . . 4 . | . . . . 3 - . . | 5 - . . . . . . | . . . . 1 - - .", oit=0, cam="melodia", pan=-.1) # os buracos
    p.v("D", "clarinete", 0, "8 - - 6 3 - 6 - | 7 - - 5 3 - - . | 6 - - 4 6 - 8 - | 5 - - - - - - .", oit=0, cam="melodia", pan=.1).v("*", "piano", -7, "1 5 8 10 8 5 8 5", rel=True, oit=-1, pan=.25).v("A B D", "contrabaixo", -11, "1 - - - - - - .", rel=True, oit=-1).v("D", "cordas", -13, "[1 5 10] - - - - - - -", rel=True, oit=-1)
    p.v("*", "assobio", -2, ". . . . . . . . | . . . . . . . . | . . . . . . . . | 1 1 2 3 5 - - .", oit=2, cam="una", pan=.35); return p


def sorvete(): # a musiquinha do carrinho do Menos Vinte. A caixinha escorrega no gelo, e no fim da corda ela cansa
    p = Peca("sorvete", 108, 60, "maior", tempos=3, sala="gelo", alvo=-19.5)
    p.sec("A", "1 1 4 1 1 2 5 1").sec("B", "4 1 2 5 4 1 5 1"); p.forma("A B A2 B2", A=.88)
    a = "5 - 3 5 8 - | ^7 - 5 - 3 - | 4 - 6 8 11 - | ^10 - 8 - . . | 5 - 3 5 8 - | ^9 - 8 - 6 - | 7 - 5 4 2 - | 1 - - - . ."
    b = "11 - 8 - 6 - | 10 - 8 - 5 - | 9 - 6 - 4 - | 7 - - - ^5 - | 8 - 11 - 8 - | ^10 - 8 - 5 - | 7 - 9 - ~7 - | 8 - - - . ."
    p.v("A*", "caixinha", 0, a, oit=1, cam="melodia", pan=-.1).v("B", "ocarina", 0, b, oit=0, cam="melodia", pan=.1).v("B2", "caixinha", 0, b, oit=1, cam="melodia", pan=-.1).v("B2", "ocarina", -6, b, oit=0, cam="melodia", pan=.3)
    p.v("*", "marimba", -8, "1 . [3 5] . [3 5] .", rel=True, oit=0, pan=.3).v("*", "contrabaixo", -8, "1 - . . 5 .", rel=True, oit=-1).v("A2 B2", "tuba", -11, "1' . . . . .", rel=True, oit=-1, pan=-.3)
    p.v("*", "triangulo", -16, "x...x.", pan=.45).v("B* A2", "vassourinha", -15, "x.g.x.", pan=-.35); return p

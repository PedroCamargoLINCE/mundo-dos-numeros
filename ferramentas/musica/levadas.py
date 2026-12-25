"""Levadas de percussão e de acompanhamento que várias músicas usam. Cada uma recebe onde toca e quanto mais alto ou baixo (dB)."""


def baiao(p, onde, dB=0, triangulo=True, cam="ritmo"):
    p.v(onde, "zabumba", -5 + dB, "x..x..o.x..x..o. | x..x..o.x..xo.o.", 4, cam=cam, vira="x..x..x.x.xxx.xx").v(onde, "ganza", -14 + dB, "xogoxogoxogoxogo", 4, pan=-.4, cam=cam)
    if triangulo: p.v(onde, "triangulo", -15 + dB, "m.xmm.xmm.xmm.xm", 4, pan=.45, cam=cam)


def xote(p, onde, dB=0, cam="ritmo"):
    p.v(onde, "zabumba", -5 + dB, "x..o..o.x..x..o.", 4, cam=cam, vira="x..x..x.o.x.x.x.").v(onde, "triangulo", -16 + dB, "m.x.m.x.m.x.m.xm", 4, pan=.45, cam=cam).v(onde, "ganza", -15 + dB, "g.x.g.xog.x.g.xo", 4, pan=-.4, cam=cam)


def samba(p, onde, dB=0, cheio=True, cam="ritmo"):
    p.v(onde, "surdo", -5 + dB, "m...x...m...x..o | m...x...m...x.x.", 4, cam=cam).v(onde, "pandeiro", -13 + dB, "xogxxogxxogxxogx", 4, pan=-.4, cam=cam)
    p.v(onde, "tamborim", -13 + dB, "x.x.xx.x.x.xx.x. | x.x.xx.x.xx.x.xx", 4, pan=.45, cam=cam)
    if cheio: p.v(onde, "caixa", -15 + dB, "xggoxggxgogxgogg", 4, pan=.1, cam=cam, vira="xgxgxxgxgxxgxxxx").v(onde, "agogo", -18 + dB, "x.b.xx.b.x.bb.x.", 4, pan=.6, cam=cam)


def choro(p, onde, dB=0, cam="ritmo"):
    p.v(onde, "pandeiro", -12 + dB, "xogoxogoxogoxogx", 4, pan=-.3, cam=cam).v(onde, "surdo", -9 + dB, "o...x...o...x...", 4, cam=cam)


def maxixe(p, onde, dB=0, cam="ritmo"):
    p.v(onde, "bumbo", -8 + dB, "x..x..x.x..x..x.", 4, cam=cam).v(onde, "caixa", -14 + dB, "..o.x.ogx.o.x.ox | ..o.x.ogx.oox.xx", 4, pan=.12, cam=cam).v(onde, "recoreco", -17 + dB, "c.xcc.xcc.xcc.xc", 4, pan=.45, cam=cam)


def frevo(p, onde, dB=0, cam="ritmo"):
    p.v(onde, "surdo", -5 + dB, "m.x.m.xx", cam=cam).v(onde, "caixa", -8 + dB, "xggxxggxxgxgxgxx | xggxxggxxgxxgxgg", 4, pan=.1, cam=cam, vira="xxgxxgxxgxxgxxxx").v(onde, "pandeiro", -14 + dB, "xogxxogxxogxxogx", 4, pan=-.45, cam=cam)


def bolero(p, onde, dB=0, cam="ritmo"):
    p.v(onde, "bongo", -11 + dB, "x.oob.o.x.oob.b.", 4, pan=.3, cam=cam).v(onde, "caxixi", -16 + dB, "x.ooxoo.x.ooxoo.", 4, pan=-.45, cam=cam).v(onde, "conga", -11 + dB, "........m...x.x. | ....m.......x.xb", 4, pan=-.2, cam=cam).v(onde, "claves", -19 + dB, "..x.x...x..x..x.", 4, pan=.5, cam=cam)


def jazz(p, onde, dB=0, cam="ritmo"):
    p.v(onde, "condução", -13 + dB, "x..x.ox..x.o", 3, pan=.3, cam=cam).v(onde, "vassourinha", -13 + dB, "..gx....gx..", 3, pan=-.1, cam=cam)


def maquina(p, onde, dB=0, cam="ritmo"):
    """A Régua chegando: lápis, relógio e régua batendo na mesa."""
    p.v(onde, "lapis", -11 + dB, "x.gxg.x.x.gxg.xg", 4, pan=.35, cam=cam).v(onde, "tique", -17 + dB, "x.x.x.x.", pan=-.5, cam=cam).v(onde, "mesa", -8 + dB, "x.....x. | x...x...", cam=cam)


def marcha(p, onde, dB=0, cam="ritmo"):
    p.v(onde, "bumbao", -7 + dB, "x...x...", cam=cam).v(onde, "marcha", -11 + dB, "x..gx.ggx..gxggg | x..gx.ggxgxgxxgg", 4, pan=.1, cam=cam)


def perigo(p, onde="*", grau="1", dB=0):
    """A camada que o jogo acende conforme a vigilância sobe: o relógio, o lápis anotando e um trêmulo baixinho."""
    p.v(onde, "lapis", -9 + dB, "x..xg.x.x..xg.xg", 4, pan=.4, cam="perigo").v(onde, "tique", -13 + dB, "x.x.x.x.", pan=-.5, cam="perigo")
    p.v(onde, "tremulo", -7 + dB, "[1 5] - - - - - - -", rel=True, oit=-1, cam="perigo").v(onde, "regua", -9 + dB, "1 . . . . . . . | . . . . . . . . | 1 . . . . . . . | . . . . 1 . . .", rel=True, oit=-1, pan=-.25, cam="perigo")


def virada(p, onde="*", dB=0):
    """A camada que o jogo acende quando o chefe passa da metade: caixa em dobro, coro e cordas uma oitava acima. Serve para qualquer compasso."""
    n = round(p.tempos * 2); corre = [["1'", "5'", "8'", "5'", "3'", "5'", "8'", "10'"][i % 8] for i in range(n)]
    p.v(onde, "caixaClara", -8 + dB, "".join("xgxgxxgxgxxgxxgx"[i % 16] for i in range(2 * n)), 4, pan=.2, cam="virada").v(onde, "bumbao", -7 + dB, "".join("x.xx.xxx"[i % 8] for i in range(n)), cam="virada")
    p.v(onde, "cordasVivas", -7 + dB, " ".join(corre), rel=True, oit=1, pan=-.3, cam="virada").v(onde, "coro", -5 + dB, "[1 5 8]" + " -" * (n - 1), rel=True, oit=1, cam="virada")

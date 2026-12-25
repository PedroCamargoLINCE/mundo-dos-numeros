"""A orquestra. Nome → de onde vem o som, como se toca e que lugar ocupa na mistura.

Gravados: MuseScore General (MIT). Sintetizados em ferramentas/som.py: a régua na mesa, o lápis, o tique, o pulso e o que mais só existe neste mundo.
jeito: sopro (nota ligada, vibrato que cresce), arco, corda (acorde arpejado de leve), tecla, golpe (não depende da duração), sintese (som.py).
"""
# nome: (banco, bank, prog, jeito, corta grave Hz, corta agudo Hz, eco (0 a 1), (nota mais grave, mais aguda), adianta ms)
I = {
    # cordas dedilhadas
    "viola": ("ms", 8, 25, "corda", 110, 7500, .30, (40, 94), 0), "violao": ("ms", 0, 24, "corda", 90, 9000, .28, (40, 84), 0), "aco": ("ms", 0, 25, "corda", 100, 10000, .28, (40, 86), 0),
    "cavaco": ("ms", 8, 24, "corda", 220, 11000, .22, (55, 93), 0), "bandolim": ("ms", 16, 25, "corda", 200, 11000, .30, (55, 93), 0), "banjo": ("ms", 0, 105, "corda", 180, 9000, .22, (48, 91), 0),
    "guitarra": ("ms", 0, 26, "corda", 120, 7000, .28, (40, 88), 0), "guitarraLimpa": ("ms", 0, 27, "corda", 140, 9000, .32, (40, 88), 0), "guitarraSuja": ("ms", 0, 29, "corda", 120, 5500, .22, (38, 86), 0),
    "abafada": ("ms", 0, 28, "corda", 120, 7000, .2, (38, 80), 0), "havaiana": ("ms", 8, 26, "corda", 150, 8000, .4, (45, 88), 0), "harpa": ("ms", 0, 46, "golpe", 70, 12000, .42, (28, 100), 0),
    "saltério": ("ms", 0, 15, "corda", 150, 11000, .38, (48, 88), 0), "koto": ("ms", 0, 107, "corda", 150, 11000, .35, (45, 88), 0),
    # baixos
    "baixo": ("ms", 0, 32, "golpe", 38, 3500, .06, (28, 48), 0), "baixoEletrico": ("ms", 0, 33, "golpe", 36, 3800, .04, (28, 48), 0), "baixoLiso": ("ms", 0, 35, "sopro", 36, 3500, .10, (28, 52), 0),
    "tuba": ("ms", 0, 58, "sopro", 34, 2600, .14, (28, 50), 25), "contrabaixo": ("ms", 0, 43, "arco", 34, 3500, .25, (28, 50), 40), "baixoPalheta": ("ms", 0, 34, "golpe", 38, 5000, .04, (28, 48), 0),
    # sopros
    "flauta": ("ms", 0, 73, "sopro", 230, 12000, .36, (59, 98), 30), "flautim": ("ms", 0, 72, "sopro", 450, 13000, .36, (74, 108), 15), "clarinete": ("ms", 0, 71, "sopro", 140, 9000, .28, (50, 97), 20),
    "oboe": ("ms", 0, 68, "sopro", 220, 10000, .32, (58, 91), 40), "corne": ("ms", 0, 69, "sopro", 150, 8000, .34, (52, 84), 40), "fagote": ("ms", 0, 70, "sopro", 60, 6000, .24, (34, 74), 25),
    "sax": ("ms", 0, 66, "sopro", 110, 8500, .30, (44, 80), 12), "saxAlto": ("ms", 0, 65, "sopro", 140, 9000, .30, (49, 87), 12), "saxGrave": ("ms", 0, 67, "sopro", 60, 6500, .2, (36, 70), 15),
    "trompete": ("ms", 0, 56, "sopro", 160, 9500, .30, (52, 88), 10), "surdina": ("ms", 0, 59, "sopro", 220, 9000, .30, (52, 88), 10), "trombone": ("ms", 0, 57, "sopro", 80, 6500, .26, (36, 74), 20),
    "trompa": ("ms", 0, 60, "sopro", 80, 5500, .42, (38, 78), 55), "metais": ("ms", 0, 61, "sopro", 90, 8500, .30, (36, 88), 25),
    "assobio": ("ms", 0, 78, "sopro", 350, 9000, .45, (72, 103), 45), "ocarina": ("ms", 0, 79, "sopro", 220, 8000, .42, (60, 96), 5), "pife": ("ms", 0, 74, "sopro", 350, 12000, .34, (67, 100), 15),
    "sopros": ("ms", 0, 75, "sopro", 220, 10000, .42, (55, 96), 15), "gaita": ("ms", 0, 22, "sopro", 200, 8500, .30, (55, 92), 25),
    # foles e teclas
    "sanfona": ("ms", 8, 21, "sopro", 160, 9500, .24, (48, 96), 35), "acordeao": ("ms", 0, 21, "sopro", 140, 9000, .24, (46, 94), 35), "bandoneon": ("ms", 0, 23, "sopro", 120, 8500, .28, (43, 93), 25),
    "orgao": ("ms", 0, 16, "tecla", 90, 8500, .24, (36, 96), 5), "orgaoTremulo": ("ms", 0, 18, "tecla", 90, 7000, .26, (36, 96), 0), "orgaoIgreja": ("ms", 0, 19, "tecla", 45, 9000, .5, (30, 98), 50), "harmonio": ("ms", 0, 20, "tecla", 110, 7000, .3, (36, 91), 15),
    "piano": ("ms", 0, 0, "tecla", 45, 13000, .26, (24, 106), 0), "pianoBar": ("ms", 0, 3, "tecla", 90, 10000, .20, (30, 100), 0), "eletrico": ("ms", 0, 4, "tecla", 80, 8000, .26, (33, 96), 0), "cravo": ("ms", 0, 6, "tecla", 120, 11000, .3, (36, 90), 0),
    "celesta": ("ms", 0, 8, "golpe", 250, 13000, .42, (60, 108), 0), "caixinha": ("ms", 0, 10, "golpe", 300, 13000, .42, (60, 108), 0), "clavinete": ("ms", 0, 7, "tecla", 120, 8000, .14, (36, 90), 0),
    # teclados de bater
    "marimba": ("ms", 0, 12, "golpe", 90, 10000, .26, (43, 98), 0), "xilofone": ("ms", 0, 13, "golpe", 300, 12000, .24, (60, 108), 0), "vibrafone": ("ms", 0, 11, "golpe", 150, 10000, .38, (48, 96), 0),
    "sinos": ("ms", 0, 14, "golpe", 120, 10000, .5, (48, 86), 0), "carrilhao": ("ms", 0, 9, "golpe", 500, 14000, .4, (72, 110), 0), "kalimba": ("ms", 0, 108, "golpe", 180, 11000, .34, (50, 98), 0), "timpano": ("ms", 0, 47, "golpe", 38, 4000, .4, (36, 60), 0),
    # arcos e vozes
    "rabeca": ("ms", 0, 110, "arco", 190, 9500, .28, (55, 93), 45), "violino": ("ms", 0, 40, "arco", 190, 11000, .34, (55, 98), 45), "violoncelo": ("ms", 0, 42, "arco", 60, 7500, .32, (36, 81), 50), "violaArco": ("ms", 0, 41, "arco", 120, 8500, .32, (48, 88), 45),
    "cordas": ("ms", 0, 49, "arco", 90, 9500, .42, (34, 98), 70), "cordasVivas": ("ms", 0, 48, "arco", 90, 10500, .36, (34, 98), 35), "tremulo": ("ms", 0, 44, "arco", 110, 9500, .4, (36, 96), 20), "pizz": ("ms", 0, 45, "golpe", 80, 9000, .32, (36, 93), 0),
    "coro": ("ms", 0, 52, "arco", 130, 8000, .5, (43, 88), 60), "vozes": ("ms", 0, 53, "arco", 130, 8000, .45, (43, 88), 40), "cama": ("ms", 0, 89, "arco", 120, 5000, .45, (36, 90), 50), "vidro": ("ms", 0, 92, "arco", 200, 9000, .55, (48, 98), 60),
    "halo": ("ms", 0, 94, "arco", 150, 7000, .55, (40, 92), 60), "sintetico": ("ms", 0, 81, "tecla", 120, 5000, .2, (36, 90), 0), "sinteticoBaixo": ("ms", 0, 38, "tecla", 32, 2500, .02, (24, 60), 0),
    # deste mundo (som.py): função, sem banco
    "regua": ("som", 0, 0, "sintese", 70, 9000, .22, (33, 88), 0), "pulso": ("som", 0, 0, "sintese", 120, 6500, .16, (36, 96), 0), "corda": ("som", 0, 0, "sintese", 90, 9000, .24, (36, 90), 0), "sino": ("som", 0, 0, "sintese", 90, 9000, .5, (36, 90), 0),
}

# percussão: nome → (de onde, corta grave, corta agudo, eco, {letra: (nota do kit ou função, força, ganho)}). Letras: x forte, o fraca, g quase nada, e as próprias de cada um.
def _k(kit, n1, n2=None, **mais):
    d = {"x": (kit, n1, 108), "o": (kit, n2 or n1, 66), "g": (kit, n2 or n1, 34), "X": (kit, n1, 126)}; d.update({q: (kit, n, 100) for q, n in mais.items()}); return d
def _s(f): return {"x": ("som", f, 100), "o": ("som", f, 50), "g": ("som", f, 26), "X": ("som", f, 122)}


P = {
    "bumbo": (34, 9000, .05, _k(0, 36)), "bumboSeco": (34, 9000, .03, _k(32, 36)), "zabumba": (34, 6000, .14, _k(48, 36, b=38)), "surdo": (34, 4500, .14, _k(0, 87, 86, m=86)), "bumbao": (30, 5000, .3, _k(48, 35)),
    "caixa": (130, 12000, .14, _k(0, 38, r=40, a=37)), "aro": (200, 11000, .14, _k(0, 37)), "caixaClara": (140, 12000, .2, _k(48, 38)), "vassourinha": (180, 12000, .14, _k(40, 38, 40, a=39)), "marcha": (130, 12000, .2, _k(56, 38)),
    "chimbal": (380, 15000, .06, _k(0, 42, a=46, p=44)), "chimbalJazz": (380, 15000, .08, _k(32, 42, a=46, p=44)), "condução": (350, 15000, .10, _k(32, 51, s=53)), "prato": (250, 15000, .22, _k(0, 49, 57)), "pratoCresce": (250, 14000, .3, _k(48, 59)),
    "pandeiro": (250, 15000, .1, _k(0, 54)), "tamborim": (300, 12000, .1, _s("tamborim")), "agogo": (300, 13000, .16, _k(0, 67, 68, b=68)), "cuica": (180, 9000, .16, _k(0, 79, 78, m=78)), "ganza": (900, 15000, .08, _k(0, 82, 70)), "caxixi": (900, 15000, .1, _k(0, 69)),
    "recoreco": (500, 12000, .08, _k(0, 73, 73, c=74)), "triangulo": (1200, 16000, .18, _k(0, 81, 80, m=80)), "claves": (400, 12000, .22, _k(0, 75)), "bloco": (250, 11000, .18, _k(0, 76, 77, b=77)), "castanhola": (400, 12000, .16, _k(0, 85)),
    "conga": (90, 10000, .12, _k(0, 63, 62, b=64, m=62)), "bongo": (140, 11000, .12, _k(0, 60, 61, b=61)), "tom": (50, 7000, .2, _k(0, 47, 45, a=50, b=43, c=41)), "timbales": (160, 11000, .16, _k(0, 65, 66, b=66)), "palmas": (400, 12000, .18, _k(0, 39)), "guizo": (900, 15000, .16, _k(0, 83)),
    # deste mundo
    "lapis": (300, 12000, .08, _s("lapis")), "mesa": (90, 8000, .10, _s("mesa")), "tique": (600, 14000, .12, _s("tique")), "palma": (300, 12000, .14, _s("palma")), "estalo": (400, 12000, .16, {"x": ("spi", "perc_snap", 100), "o": ("spi", "perc_snap2", 55), "g": ("spi", "perc_snap2", 28), "X": ("spi", "perc_snap", 120)}),
}

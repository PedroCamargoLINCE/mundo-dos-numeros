"""Músicas das mecânicas: o que alguém toca no mapa, por cima da música do lugar (docs/MECANICAS.md)."""
from partitura import Peca


def ponteio(): # o Cinco sozinho no meio da rua: os graus dele (1 3 5 7 9) e, sem ele reparar, o tema dela. Uma camada só
    p = Peca("ponteio", 158, 60, "mixolidia", tempos=5, sala="rua", alvo=-16.5)
    p.sec("A", "1 4 1 5m"); p.forma("A")
    p.v("A", "viola", 0, "1 . 3 . 5 . 7 . 9 . | 8 . 6 4 . . 6 - - . | 1 1 2 3 5 . 8 . 7 . | 5 . 9 7 . . 5 - - .", oit=1, curto=.9, cam="base")
    p.v("A", "viola", -6, "1' . [3 5 8]' 1' . [3 5 8]' 1' . [3 5 8]' .", rel=True, pan=.2, cam="base")
    return p

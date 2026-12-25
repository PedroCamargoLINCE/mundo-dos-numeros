class_name Novidade
## Golpe que você nunca viu vem um pouco mais devagar, até você mostrar que sabe ler. Ninguém avisa: a pessoa só sente que deu tempo.
## Guarda nas bandeiras "golpe:<jeito>": quantas rodadas você já passou com ele; 9 quer dizer que já aprendeu.

const CALMA := 0.8
const CHEGA := 3 ## depois de tantas rodadas o golpe vem inteiro, mesmo para quem ainda apanha
const SABE := 9

static func tem(g: Golpes, b: Dictionary) -> bool: return g.fontes.any(func(f): return b.get("golpe:" + f.jeito, 0) < CHEGA)
## Uma pancada só, ou nenhuma, já é ter entendido.
static func anotar(g: Golpes, b: Dictionary) -> void:
	for f in g.fontes:
		var k: String = "golpe:" + f.jeito
		b[k] = SABE if g.acertos.get(f.uid, 0) <= 1 else mini(SABE, b.get(k, 0) + 1)

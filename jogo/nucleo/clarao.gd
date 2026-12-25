class_name Clarao
extends RefCounted
## Clarão: num mapa com `clarao` no cabeçalho, a neve deixa tudo branco. Só se enxerga dentro das sombras:
## em volta de você, se tiver a lanterna escura, e em volta de qualquer coisa com escuro=<raio em casas>, parada ou andando.
## Quem está fora da sombra não aparece, mas continua lá: bicho pega do mesmo jeito. A tela fica em cena/clarao_no.gd.

const LANTERNA := 2.6 ## raio, em casas, da sombra de quem leva a lanterna escura
const SEM_NADA := 0.5 ## sem lanterna você ainda enxerga a ponta do próprio lenço

static func vale(m: Mundo) -> bool: return m.mapa().clarao
static func com_lanterna(m: Mundo) -> bool: return m.e.itens.get("lanternaEscura", 0) > 0

## As sombras do mapa agora, em casas: [centro, raio]. A primeira é a sua.
static func sombras(m: Mundo) -> Array:
	var r := [[Vector2(m.aqui()), LANTERNA if com_lanterna(m) else SEM_NADA]]
	for c in m.coisas: if c.has("escuro") and m.ativa(c): r.append([Vector2(c.x, c.y), float(c.escuro)])
	return r

## Dá para ver o que está na casa p?
static func na_sombra(m: Mundo, p: Vector2i) -> bool:
	if not vale(m): return true
	for s in sombras(m): if Vector2(p).distance_to(s[0]) <= s[1]: return true
	return false

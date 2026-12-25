class_name Pressente
## A Una vê o golpe antes de você. Diz para onde ir, ou "" se não há perigo.
const OLHA := [0.16, 0.28, 0.4]

static func aviso(g: Golpes, mexe: Vector2) -> String:
	if g.pulo > 0 or g.intocavel > 0.3 or _folga(g, mexe) > 6: return ""
	# correr na frente do golpe não é sair dele
	var vem := Vector2.ZERO; var longe := 220.0
	for b in g.balas: if b.p.distance_to(g.eu) < longe: longe = b.p.distance_to(g.eu); vem = b.v.normalized()
	var melhor := ""; var nota := 10.0 # só fala se houver mesmo um lugar melhor
	for q in [["ESQUERDA", Vector2.LEFT], ["DIREITA", Vector2.RIGHT], ["SOBE", Vector2.UP], ["DESCE", Vector2.DOWN], ["FICA", Vector2.ZERO]]:
		if q[1] == mexe: continue
		var f := _folga(g, q[1]) - (30 if vem.dot(q[1]) > 0.7 else 0)
		if f > nota: nota = f; melhor = q[0]
	return melhor if melhor != "" else "PULA"

## O lado mais livre dos quatro, haja o que houver.
static func saida(g: Golpes) -> Vector2:
	var melhor := Vector2.LEFT; var nota := -INF
	for q in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var f := _folga(g, q)
		if f > nota: nota = f; melhor = q
	return melhor

## A menor distância até alguma coisa que machuca, indo nessa direção nos próximos instantes.
static func _folga(g: Golpes, dir: Vector2) -> float:
	return _folga_de(g, g.eu, dir) if not g.espelhada else minf(_folga_de(g, g.eu, dir), _folga_de(g, g.reflexo(), dir * Vector2(-1, 1)))
static func _folga_de(g: Golpes, eu: Vector2, dir: Vector2) -> float:
	var perto := 60.0; var r := Golpes.RAIO
	for t in OLHA:
		var o: Vector2 = (eu + dir * Golpes.VEL * t).clamp(Vector2(13, 13), Golpes.TAM - Vector2(13, 13))
		for b in g.balas:
			var p: Vector2 = b.p + b.v * t
			if b.has("caixa"): var q := Rect2(p - b.caixa / 2, b.caixa); perto = minf(perto, o.distance_to(o.clamp(q.position, q.end)) - r)
			else: perto = minf(perto, p.distance_to(o) - b.r - r)
		for l in g.linhas:
			if l.larg <= 0 or l.avisa > t: continue
			var fim: Vector2 = l.a + Vector2.from_angle(l.ang + l.gira * t) * 420 if l.has("gira") else l.b
			perto = minf(perto, Geometry2D.get_closest_point_to_segment(o, l.a, fim).distance_to(o) - l.larg / 2 - r)
		for c in g.casas:
			if c.avisa <= t: perto = minf(perto, -8.0 if c.q.has_point(o) else o.distance_to(o.clamp(c.q.position, c.q.end)) - 2)
		for a in g.aneis:
			var q: Vector2 = o - a.p
			if absf(angle_difference(q.angle(), a.buraco)) > a.abre - 0.1: perto = minf(perto, absf(q.length() - a.r - a.v * t) - 16)
	return perto

const CONTRARIO := { "ESQUERDA": "DIREITA", "DIREITA": "ESQUERDA", "SOBE": "DESCE", "DESCE": "SOBE", "FICA": "PULA", "PULA": "FICA" }

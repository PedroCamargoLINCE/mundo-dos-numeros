extends SceneTree
## Mede os ataques em tempo real com três jogadores: um parado, um que foge mal e um que foge bem.
## godot --headless --path . -s testes/esquiva.gd
const CASOS := ["resto@1", "resto@4", "resto@3 resto@3", "resto@4 resto@3 resto@2", "restao@9", "fiscalTres@3", "fiscalNove@9", "fiscalSeis@6 fiscalTres@3", "oito@8", "oito@4", "dado@4", "maoLeve@5", "maoLeve@14 resto@6", "parenteses@24", "parenteses@24 grude@16", "porcento@40", "porcento@44 intimacao@24", "dado@4 dado@6", "relogio@3", "relogio@9", "relogio@13", "relogio@9 relogio@8", "onze@11", "umDez@10 umUm@1", "umDez@5", "grude@14 grude@21", "duplaA@12 duplaB@18", "juros@6", "juros@24", "intimacao@10", "cupido@36", "reflexo@8", "carcereiro@120", "carcereiro@30", "prefeito@64", "prefeito@16",
	"capanga@17", "capanga@23 capanga@19", "gemeo@29 gemeo@31", "testador@23", "testador@7 capanga@17", "riscado@21", "riscado@33 riscado@39", "crupie@31", "crupie@31 seguranca@61", "seguranca@61", "falsoPrimo@49", "noventaUm@91", "madrinha@97", "madrinha@73",
	"cobrador@-12", "cobrador@-15 cobrador@-12", "boleto@-30", "boleto@-60 cobrador@-12", "bolaNeve@-6", "bolaNeve@-48", "frenteFria@-20", "frenteFria@-20 bolaNeve@-12", "avaliador@-25", "avesso@-13", "avesso@-5 cobrador@-12", "fiador@-40 devedor@-18", "conta@-48", "conta@-12 parcela@-12 parcela@-12 parcela@-12", "menosCem@-100", "menosCem@-100:bracos", "menosCem@-40 caderneta@-36"]
static var so := ""
static var clima := "" ## "clima=vento" na linha de comando mede com o lugar
static var vez := 0 ## com "segundo" na linha de comando, mede o segundo ataque de cada um
const VEZES := 40
func _init() -> void:
	print("golpes por rodada (média)            parado  distraído  atento   nunca tocado pelo atento")
	if OS.get_cmdline_user_args().size(): so = OS.get_cmdline_user_args()[0]
	if "segundo" in OS.get_cmdline_user_args(): vez = 1; if so == "segundo": so = ""
	for x in OS.get_cmdline_user_args(): if x.begins_with("clima="): clima = x.trim_prefix("clima="); if so == x: so = ""
	for c in CASOS:
		if so != "" and not c.begins_with(so) or vez and not Golpes.SEGUNDO.has(c.get_slice("@", 0)): continue
		var m := []; var limpo := 0
		for jeito in 3:
			var s := 0
			for n in VEZES:
				var at := []
				for x in c.split(" "): at.append({ "uid": at.size() + 1, "tipo": x.get_slice("@", 0), "valor": N.de(x.get_slice("@", 1).get_slice(":", 0)), "vez": vez }.merged({ "jeito": x.get_slice(":", 1) } if x.contains(":") else {}))
				var g := Golpes.new(at, n + 1, { "clima": clima }); var q := 0; var mexe := Vector2.ZERO; var pula := false
				while not g.acabou():
					q += 1
					if jeito and q % (22 if jeito == 1 else 7) == 0: var r := pensar(g, jeito == 2); mexe = r[0]; pula = r[1]
					g.passo(1 / 60.0, mexe, pula)
				for v in g.acertos.values(): s += v
				if jeito == 2 and g.ileso(): limpo += 1
			m.append(s / float(VEZES))
		print("  %-32s %6.2f %8.2f %8.2f %10d%%" % [c, m[0], m[1], m[2], 100 * limpo / VEZES])
	quit()

## Experimenta oito direções (e ficar parado) alguns instantes à frente e fica com a mais folgada.
static func pensar(g: Golpes, atento: bool) -> Array:
	var melhor := Vector2.ZERO; var nota := -INF
	for i in 9:
		var dir := Vector2.ZERO if i == 8 else Vector2.from_angle(TAU * i / 8)
		var n := 0.0
		for t in ([0.1, 0.2, 0.32, 0.45] if atento else [0.2]):
			var o: Vector2 = g.grampo(g.eu + dir * Golpes.VEL * t); var perto := 200.0
			for b in g.balas:
				var p: Vector2 = b.p + b.v * t
				if b.has("caixa"): var q := Rect2(p - b.caixa / 2, b.caixa); perto = minf(perto, o.distance_to(o.clamp(q.position, q.end)) - 9)
				else: perto = minf(perto, p.distance_to(o) - b.r - 9)
			for l in g.linhas:
				var fim: Vector2 = l.a + Vector2.from_angle(l.ang + l.gira * t) * 420 if l.has("gira") else l.b
				if l.avisa < t + 0.1: perto = minf(perto, Geometry2D.get_closest_point_to_segment(o, l.a, fim).distance_to(o) - l.larg / 2 - 9)
			for c in g.casas:
				if c.avisa < t + 0.12: perto = minf(perto, -8.0 if c.q.has_point(o) else o.distance_to(o.clamp(c.q.position, c.q.end)) - 2)
			for a in g.aneis:
				var q: Vector2 = o - a.p
				if absf(angle_difference(q.angle(), a.buraco)) > a.abre - 0.15: perto = minf(perto, absf(q.length() - a.r - a.v * t) - 16)
			n += minf(perto, 60) * (3 if perto < 4 else 1)
		n -= (g.eu + dir * 40).distance_to(Golpes.TAM / 2) * 0.12
		if n > nota: nota = n; melhor = dir
	var perto_da_porta: bool = g.porta != null and g.porta.y > g.eu.y - 55 and g.porta.y < g.eu.y
	return [melhor, atento and (nota < 10 or perto_da_porta and not g.pode_soltar and g.porta.y > g.eu.y - 26), g.por_um_triz() or atento and perto_da_porta]

class_name TesteGelo
## Gelo e clarão (os dois pedidos do ato 4): confere o escorregão, o caminho por cima dele e que nenhum mapa de gelo do jogo tem buraco sem volta.
## Chamado de testes/rodar.gd com o próprio corredor de testes.

const SALA := """mapa teste_gelo
nome Teste
regiao vila
musica vila
grade
#########
#i.----.#
#..-%--.#
#b.----s#
#########
coisas
i marca
b bicho resto@1
s porta vila a:b
"""

static func conferir(t) -> void:
	t.teste("gelo")
	Mapas.ler(SALA, "teste"); for x in Mapas.erros: t.e(false, x)
	var r := Robo.new(3); var m := r.m; m.e.mapa = "teste_gelo"; m.por("i"); m.montar()
	var V := func(x: int, y: int) -> Vector2i: return Vector2i(x, y)
	t.ig(Gelo.deslize(m, V.call(3, 1), Vector2i.RIGHT), [V.call(4, 1), V.call(5, 1), V.call(6, 1), V.call(7, 1)] as Array[Vector2i], "vai até sair do gelo")
	t.ig(Gelo.deslize(m, V.call(3, 2), Vector2i.RIGHT), [] as Array[Vector2i], "a pedra segura")
	t.ig(Gelo.deslize(m, V.call(3, 2), Vector2i.DOWN), [V.call(3, 3)] as Array[Vector2i], "a parede segura")
	t.ig(Gelo.deslize(m, V.call(3, 3), Vector2i.RIGHT), [V.call(4, 3), V.call(5, 3), V.call(6, 3), V.call(7, 3)] as Array[Vector2i], "a porta segura quem chega nela")
	t.ig(m.resolver_gelo(V.call(5, 2)), [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT], "dá a volta para parar atrás da pedra")
	t.ig(m.resolver_gelo(V.call(4, 1)), null, "no meio do escorregão ninguém para")
	t.ig(m.caminho(V.call(5, 2)), [V.call(2, 1), V.call(3, 1), V.call(4, 1), V.call(5, 1), V.call(6, 1), V.call(7, 1), V.call(7, 2), V.call(6, 2), V.call(5, 2)] as Array[Vector2i], "o caminho do clique passa pelas casas do escorregão")
	t.ig(m.caminho(V.call(4, 1)), null, "e não promete parar onde não dá")
	t.e(not m.livre(V.call(3, 1), true) and m.livre(V.call(3, 1)) and m.livre(V.call(2, 1), true), "bicho não entra no gelo")
	t.ig(Gelo.presos(m, m.aqui()), [] as Array[Vector2i], "sem buraco sem volta")
	await_andar(t, r, V.call(5, 2))
	t.teste("clarão")
	t.e(Clarao.na_sombra(m, V.call(7, 3)), "mapa sem clarão: vê-se tudo")
	Mapas.todos.teste_gelo.clarao = true; m.coisa("b").escuro = "2"
	t.e(Clarao.na_sombra(m, m.aqui()) and not Clarao.na_sombra(m, m.aqui() + Vector2i(2, 0)), "sem lanterna só se vê o próprio pé")
	t.e(Clarao.na_sombra(m, V.call(1, 3)) and Clarao.na_sombra(m, V.call(3, 3)) and not Clarao.na_sombra(m, V.call(4, 3)), "quem tem escuro=2 faz sombra de duas casas")
	m.e.itens.lanternaEscura = 1; t.e(Clarao.na_sombra(m, m.aqui() + Vector2i(2, 0)) and not Clarao.na_sombra(m, m.aqui() + Vector2i(3, 0)), "com a lanterna escura a sombra anda com você")
	Mapas.todos.erase("teste_gelo")
	# nenhum mapa do jogo pode prender ninguém no gelo
	for id in Mapas.todos:
		if not Gelo.mapa_tem(Mapas.todos[id]): continue
		var q := Robo.new(3); var w := q.m; w.e.mapa = id; w.montar()
		for c in w.coisas:
			var de: Array = [Vector2i(c.x, c.y)] if c.tipo == "marca" else Mundo.DIRS.values().map(func(d): return Vector2i(c.x, c.y) + d) if c.tipo == "porta" else []
			for a in de: if w.livre(a) and w.coisa_em(a) == null or c.tipo == "marca": t.ig(Gelo.presos(w, a), [] as Array[Vector2i], "%s: entrando por %s dá para ficar preso no gelo" % [id, a])

## O robô anda pelo caminho e para onde o gelo manda.
static func await_andar(t, r: Robo, p: Vector2i) -> void:
	var m := r.m
	for q in m.caminho(p): m.pisar(q)
	t.ig(m.aqui(), p, "o robô chegou")

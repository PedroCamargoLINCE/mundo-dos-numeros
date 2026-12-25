class_name TesteJeito
## O jeito de cada um no mapa: a Meia na fresta, a pilha que cai perto do Treze, e a ronda que tropeça no azar dele.
## Chamado de testes/rodar.gd com o próprio corredor de testes (t.teste, t.e, t.ig).

static func mundo(mapa: String, grupo := []) -> Robo:
	var r := Robo.new(9); var m := r.m
	m.e.mapa = mapa; m.e.bandeiras = { "somou": 1, "caderno": 1 }; m.e.valor = "2"
	for id in grupo: m.e.grupo.append(id)
	m.montar()
	return r
static func diante(m: Mundo, c: Dictionary) -> void: m.e.x = c.x; m.e.y = c.y + 1; m.e.dir = "c"

static func conferir(t) -> void:
	t.teste("jeito: a fresta antes da Meia")
	var r := mundo("cartorio"); var m := r.m
	var f = m.coisa("F"); diante(m, f)
	t.e(m.na_frente() == f, "dá para chegar na fresta do cartório"); t.e(await m.interagir(), "olhou")
	t.e(r.diario[-1].contains("meia pessoa"), "o narrador só diz que passa meia pessoa: %s" % r.diario[-1])
	t.ig([Jeito.feito(m, f), m.e.virgulas, m.v("viuJeito.meia")], [false, 0, 1], "e nada acontece")

	t.teste("jeito: a Meia na fresta")
	r = mundo("avulsos1", ["meia"]); m = r.m
	var e9 = m.coisa("E"); diante(m, e9); await m.interagir()
	t.ig([m.e.vestigios.get("9", 0), Jeito.feito(m, e9), m.v("jeitos.meia")], [1, true, 1], "ela traz o vestígio inteiro")
	await m.interagir(); t.ig(m.e.vestigios.get("9", 0), 1, "uma fresta só rende uma vez"); t.e(r.diario[-1].contains("já passou"), r.diario[-1])
	await m.rodar(func(): await Roteiro.rodar("frestaEstreia", m))
	t.ig([m.e.virgulas, Jeito.feito(m, m.coisa("F"))], [6, true], "das doze vírgulas ela fica com seis")
	var impar := { "id": "teste", "tipo": "objeto", "jeito": "meia", "virgulas": "13", "x": 1, "y": 1 }
	await m.rodar(func(): await Jeito.usar(m, impar)); t.ig(m.e.virgulas, 13, "de treze, a que sobra é sua: sete")

	t.teste("jeito: o que está bambo cai perto do Treze")
	r = mundo("baixa"); m = r.m
	var j = m.coisa("j"); m.e.x = j.x; m.e.y = j.y + 1; m.e.dir = "c"
	t.e(m.livre(m.aqui()) and not m.livre(Vector2i(j.x, j.y)), "a pilha está no caminho"); await m.interagir()
	t.e(r.diario[-1].contains("azar") and not Jeito.feito(m, j), "sem o Treze está firme: %s" % r.diario[-1])
	m.e.grupo.append("treze"); await m.interagir()
	t.ig([m.e.virgulas, Jeito.feito(m, j), m.ativa(j), m.livre(Vector2i(j.x, j.y))], [13, true, false, true], "com ele cai, paga inteiro e sai do caminho")
	t.e(r.diario.any(func(l): return l.begins_with("Treze: Com licença")) and r.diario.any(func(l): return l.begins_with("Treze:") and l.contains("Desculpa")), "ele pede licença e desculpa")

	t.teste("jeito: o azar do Treze")
	r = mundo("desparelha"); m = r.m
	var w = m.coisa("W"); m.e.x = w.x + 1; m.e.y = w.y; m.e.dir = "e"
	await m.tique(); t.ig(r.lutas.size(), 1, "sem o Treze a ronda pega")
	r = mundo("desparelha", ["treze"]); m = r.m; w = m.coisa("W"); m.e.x = w.x + 1; m.e.y = w.y; m.e.dir = "e"
	await m.tique()
	t.ig([r.lutas.size(), Jeito.caido(w), m.v("azares")], [0, true, 1], "com ele, a ronda tropeça em vez de pegar")
	for i in Jeito.TOMBO: await m.tique()
	t.e(not Jeito.caido(w), "depois levanta")
	for i in 12: if r.lutas.is_empty(): await m.tique()
	t.ig(r.lutas.size(), 1, "e na segunda vez pega")

	t.teste("jeito: os mapas estão bem escritos")
	var quantos := 0
	for nome in Mapas.todos:
		for s in Mapas.todos[nome].coisas:
			var c: Dictionary = Mapas.todos[nome].coisas[s]
			if not c.has("jeito"): continue
			quantos += 1
			t.e(Jeito.ANTES.has(c.jeito), "%s em %s: jeito de quem?" % [s, nome])
			t.e(["virgulas", "vestigio", "item", "abre", "cena"].any(func(k): return c.has(k)), "%s em %s não guarda nada" % [s, nome])
			if c.has("item"): t.e(Itens.TODOS.has(c.item), "%s em %s: item %s" % [s, nome, c.item])
	t.e(quantos >= 4, "há frestas e pilhas no jogo")

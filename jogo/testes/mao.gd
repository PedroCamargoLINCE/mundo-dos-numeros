class_name TesteMao
## A mão esquerda: confere as regras de quem vê, o afanar, o devolver, e que todo bolso do jogo está bem escrito.
## Chamado de testes/rodar.gd com o próprio corredor de testes (t.teste, t.e, t.ig).

static func mundo(mapa: String, op := {}) -> Robo:
	var r := Robo.new(3); var m := r.m
	m.e.mapa = mapa; m.e.bandeiras = { "somou": 1, "caderno": 1, "maoSolta": 1 }.merged(op); m.e.valor = "2"; m.montar()
	return r
static func em(m: Mundo, x: int, y: int, dir: String) -> void: m.e.x = x; m.e.y = y; m.e.dir = dir

static func conferir(t) -> void:
	t.teste("mão esquerda: nomes")
	t.ig(Mao.chave("Seu Sete"), "SeuSete"); t.ig(Mao.chave("Doutor Meia-Meia-Meia"), "DoutorMeiaMeiaMeia"); t.ig(Mao.chave("Vó Nove"), "VóNove")
	t.teste("mão esquerda: quem vê")
	var r := mundo("vila"); var m := r.m
	var correio = m.coisa("Um do Correio"); var sete = m.coisa("Seu Sete"); var quatro = m.coisa("Dona Quatro"); var tres = m.coisa("Três")
	em(m, correio.x, correio.y + 1, "c"); t.ig(Mao.olhar(m, m.ao_lado()).t, "olho", "de frente ele vê"); t.e(Mao.olhar(m, m.ao_lado()).quem == correio, "quem vê é ele")
	t.e(await m.mao_esquerda(), "a mão desiste, e conta"); t.ig([m.e.virgulas, m.v("afanados")], [0, 0], "não levou nada")
	em(m, correio.x, correio.y - 1, "b"); t.ig(Mao.olhar(m, m.ao_lado()).t, "afanar", "pelas costas dá")
	em(m, quatro.x, quatro.y - 1, "b"); var o := Mao.olhar(m, m.ao_lado()); t.ig(o.t, "olho", "o Seu Sete está virado para cá"); t.e(o.quem == sete, "quem vê é o Seu Sete")
	sete.dir = "e"; t.ig(Mao.olhar(m, m.ao_lado()).t, "afanar", "virou o Seu Sete, abriu o bolso da Quatro")
	sete.dir = "b"; m.e.bandeiras.erase("maoSolta"); t.ig(Mao.olhar(m, m.ao_lado()).t, "", "antes do abraço a mão não faz nada"); t.e(not await m.mao_esquerda(), "nem tenta")
	m.e.bandeiras.maoSolta = 1
	t.teste("mão esquerda: afanar e devolver")
	em(m, correio.x, correio.y - 1, "b"); var vig := m.e.vigilancia
	t.e(await m.mao_esquerda(), "afanou"); t.ig([m.e.virgulas, m.e.itens.get("canhoto"), m.v("temCanhoto"), m.v("afanados"), m.e.vigilancia - vig], [4, 1, 1, 1, 2], "o correio")
	t.ig(Mao.olhar(m, m.ao_lado()).t, "devolver", "pode devolver"); em(m, correio.x, correio.y + 1, "c"); t.ig(Mao.olhar(m, m.ao_lado()).t, "devolver", "devolver pode ser de frente")
	t.e(await m.mao_esquerda(), "devolveu"); t.ig([m.e.virgulas, m.e.itens.get("canhoto"), m.v("devolvidos"), m.v("afanou.UmdoCorreio")], [0, 1, 1, 2], "as vírgulas voltam, o canhoto fica")
	t.ig(Mao.olhar(m, m.ao_lado()).t, "", "um bolso só se abre uma vez"); em(m, correio.x, correio.y - 1, "b"); t.ig(Mao.olhar(m, m.ao_lado()).t, "")
	sete.dir = "e"; em(m, sete.x, sete.y - 1, "b"); await m.mao_esquerda(); t.ig(m.e.virgulas, 7, "o Seu Sete")
	m.e.virgulas = 3; t.ig(Mao.olhar(m, m.ao_lado()).t, "", "gastou, não tem o que devolver"); m.e.virgulas = 7; t.ig(Mao.olhar(m, m.ao_lado()).t, "devolver")
	em(m, tres.x, tres.y - 1, "b"); t.ig(Mao.olhar(m, m.ao_lado()).t, "nao", "criança"); await m.mao_esquerda(); t.ig([m.e.virgulas, Mao.olhar(m, m.ao_lado()).t], [7, ""], "de criança não")
	for f in r.falhas: t.e(false, f)
	t.teste("mão esquerda: zerado")
	r = mundo("taverna", { "derivou": 1 }); m = r.m
	var z = null
	for c in m.coisas: if c.get("nome", "") == "Sobrante zerado" and m.ativa(c): z = c
	if z != null:
		m.e.virgulas = 5; em(m, z.x, z.y + 1, "c"); t.ig(Mao.olhar(m, z).t, "deixar", "com zerado ela deixa"); await Mao.usar(m, z); t.ig([m.e.virgulas, m.v("deixados"), Mao.olhar(m, z).t], [4, 1, ""], "uma vírgula para a volta")
	t.teste("mão esquerda: bolsos")
	for nome in Bolsos.TODOS:
		var b: Dictionary = Bolsos.TODOS[nome]
		t.e(Gente.PESSOAS.has(nome), "bolso de quem? %s" % nome)
		t.e(b.t in ["virgulas", "item", "vestigio", "nada"] and (b.t != "item" or Itens.TODOS.has(b.id)) and (b.t != "virgulas" or b.n > 0), "bolso de %s: o que leva?" % nome)
		t.e(b.has("texto") or Roteiro.cenas.has(b.get("cena", "")), "bolso de %s: falta o texto, ou a cena não existe" % nome)
		if b.has("devolve_cena"): t.e(Roteiro.cenas.has(b.devolve_cena), "bolso de %s: cena de devolver" % nome)
		for k in ["texto", "devolve"]: if b.has(k): t._tom({ "texto": b[k], "quem": "", "n": "bolso de " + nome })
	for l in [Bolsos.OLHO, Bolsos.NAO, Bolsos.DEVOLVE, Bolsos.TROCADOS, [Bolsos.DEIXA]]: for x in l: t._tom({ "texto": x, "quem": "", "n": "bolsos.gd" })
	# toda pessoa de todo mapa tem um bolso que se consegue ler, e a mão sabe o que fazer com ela
	for id in Mapas.todos:
		var w := mundo(id).m
		for c in w.coisas:
			if not c.tipo in ["npc", "loja"] or not c.has("nome"): continue
			var b := Bolsos.de(c); t.e(b.has("texto") or b.has("cena"), "%s em %s" % [c.nome, id])
			c.erase("se"); em(w, c.x, c.y - 1, "b"); t.e(Mao.olhar(w, c).t in ["afanar", "olho", "nao", "deixar", ""], "%s em %s" % [c.nome, id])
	t.teste("mão esquerda: ela olha e não tira")
	r = mundo("parelha"); m = r.m
	for c in [m.coisa("Avulsa Trinta e Quatro")]:
		c.erase("se"); c.dir = "b"; em(m, c.x, c.y - 1, "b")
		for q in m.coisas: if q != c and q.tipo in ["npc", "loja", "bicho"]: q.sumiu = true
		t.e(await Mao.usar(m, c), "olhou"); t.ig([m.e.virgulas, m.v("afanados"), m.v("poupados"), m.e.vigilancia, Mao.olhar(m, c).t], [0, 0, 1, 0, ""], "a Trinta e Quatro fica com o que tem")

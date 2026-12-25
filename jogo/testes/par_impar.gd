class_name TesteParImpar
## Par ou ímpar nos bares (nucleo/par_impar.gd): a conta da rodada, o vício de cada um, a bolsa que acaba,
## e que todo apostador do jogo tem cena, lugar e um jeito de ser vencido por quem prestou atenção.
## Chamado de testes/rodar.gd com o próprio corredor de testes (t.teste, t.e, t.ig).

static func mundo(mapa: String, virgulas: int) -> Robo:
	var r := Robo.new(4); var m := r.m
	m.e.mapa = mapa; m.e.bandeiras = { "somou": 1, "caderno": 1 }; m.e.valor = "5"; m.e.virgulas = virgulas
	m.montar()
	return r

static func conferir(t) -> void:
	t.teste("par ou ímpar: a rodada")
	var r := mundo("taverna", 50); var m := r.m
	t.ig([ParImpar.ganha("trintaNove", 8), ParImpar.ganha("trintaNove", 7), ParImpar.ganha("cinquentaQuatro", 8), ParImpar.ganha("cinquentaQuatro", 7)], [true, false, false, true], "quem pede ímpar deixa o par para você, e o contrário")
	t.ig([0, 1, 2, 3].map(func(n): m.e.bandeiras["parimpar.trintaNove.rodadas"] = n; return ParImpar.mao(m, "trintaNove")), [3, 5, 1, 3], "o Trinta e Nove nunca mostra dedo par")
	m.e.bandeiras.erase("parimpar.trintaNove.rodadas")
	var j := ParImpar.rodada(m, "trintaNove", 5)
	t.ig([j.ele, j.soma, j.ganhei, j.paga, ParImpar.resta(m, "trintaNove")], [3, 8, true, 8, 16], "cinco e três, oito: par, e você leva oito")
	j = ParImpar.rodada(m, "trintaNove", 2)
	t.ig([j.ele, j.soma, j.ganhei, j.paga, ParImpar.resta(m, "trintaNove")], [5, 7, false, 7, 23], "dois e cinco, sete: ímpar, ele leva sete e a bolsa dele engorda")
	m.e.virgulas = 3; j = ParImpar.rodada(m, "trintaNove", 4)
	t.ig([j.ele, j.ganhei, j.paga], [1, false, 3], "ninguém perde mais do que tem")

	t.teste("par ou ímpar: na mesa do Sobrante")
	r = mundo("taverna", 30); m = r.m
	var c = m.coisa("j"); m.por("s:c"); t.e(c != null and m.caminho(Vector2i(c.x - 1, c.y)) != null, "o Trinta e Nove está na taverna, e dá para chegar")
	r.respostas = { "Um, dois, três e": 3 } # a mão inteira
	m.e.x = c.x - 1; m.e.y = c.y; m.e.dir = "d"; await m.interagir()
	t.e(r.diario.any(func(l): return l.contains("Cinco seu, três meu: oito. Par. Leva.")), "da primeira vez você vê o fim de uma rodada dos outros")
	t.e(r.diario.any(func(l): return l.contains("Dedo par eu não mostro")), "e ele conta o vício sem querer")
	t.e(r.diario.any(func(l): return l == "Trinta e Nove: Cinco seu, três meu: oito. Par. Sorte de principiante. Par, ainda por cima."), "a rodada é cantada: %s" % [r.diario.slice(-3)])
	t.ig([m.e.virgulas, m.v("parimpar.trintaNove.saldo"), m.v("paresOuImpares")], [38, 8, 1], "ganhou oito")
	await m.interagir(); await m.interagir()
	t.ig([m.e.virgulas, ParImpar.resta(m, "trintaNove"), m.v("limpou.trintaNove"), m.v("limpos")], [54, 0, 1, 1], "três mãos cheias contra três ímpares: a bolsa dele acabou")
	t.e(r.diario[-1].contains("Limpo."), "e ele diz que está limpo: %s" % r.diario[-1])
	var antes := m.e.virgulas; await m.interagir()
	t.ig([m.e.virgulas, m.v("paresOuImpares")], [antes, 3], "depois disso não joga mais"); t.e(r.diario[-1].contains("Limpo."), r.diario[-1])
	r = mundo("taverna", 9); m = r.m; c = m.coisa("j"); m.e.bandeiras["visto.parTrintaNove"] = 1
	m.e.x = c.x - 1; m.e.y = c.y; m.e.dir = "d"; await m.interagir()
	t.ig([m.e.virgulas, m.v("paresOuImpares")], [9, 0], "com menos de dez vírgulas ninguém abre a mão"); t.e(r.diario[-1].contains("dez vírgulas"), r.diario[-1])
	r = mundo("taverna", 30); m = r.m; c = m.coisa("j"); m.e.bandeiras["visto.parTrintaNove"] = 1; r.respostas = { "Um, dois, três e": 4 }
	m.e.x = c.x - 1; m.e.y = c.y; m.e.dir = "d"; await m.interagir()
	t.ig([m.e.virgulas, m.v("paresOuImpares")], [30, 0], "“hoje não” não custa nada")

	t.teste("par ou ímpar: todo apostador tem lugar, cena e um jeito de perder")
	for id in Apostadores.TODOS:
		var a: Dictionary = Apostadores.TODOS[id]
		t.e(Gente.PESSOAS.has(a.nome), "%s: falta em dados/gente.gd" % a.nome)
		for campo in ["lado", "bolsa", "mania", "chama", "ganha", "perde", "limpo", "duro"]: t.e(a.has(campo), "%s: falta %s" % [id, campo])
		t.e(a.chama.ends_with("Um, dois, três e..."), "%s: a chamada acaba em “Um, dois, três e...”" % id)
		var cena := ""; for n in Roteiro.cenas: if _usa(Roteiro.cenas[n], id): cena = n
		t.e(cena != "", "%s: nenhuma cena chama “parouimpar %s”" % [a.nome, id])
		var onde := ""; for mp in Mapas.todos: for s in Mapas.todos[mp].coisas: if Mapas.todos[mp].coisas[s].get("cena", "") == cena and Mapas.todos[mp].coisas[s].get("nome", "") == a.nome: onde = mp
		t.e(onde != "", "%s: não está em nenhum mapa com a cena %s" % [a.nome, cena])
		# quem ouviu o vício ganha todas: joga a mão mais alta que vence o que ele vai pôr
		var w := mundo("taverna", 20).m; var rodadas := 0
		while ParImpar.resta(w, id) > 0 and rodadas < 20:
			var ele := ParImpar.mao(w, id)
			var eu: int = [5, 4].filter(func(d): return ParImpar.ganha(id, d + ele))[0]
			var x := ParImpar.rodada(w, id, eu); rodadas += 1
			t.e(x.ganhei, "%s: rodada %d, %d contra %d" % [id, rodadas, eu, ele])
		t.e(rodadas <= 8 and w.e.virgulas == 20, "%s: quem sabe o vício limpa a bolsa em poucas rodadas (%d)" % [id, rodadas])
		t.ig(int(w.v("parimpar.%s.saldo" % id)), int(a.bolsa), "%s: e leva a bolsa inteira, nem uma vírgula a mais" % id)

static func _usa(passos, id: String) -> bool: return str(passos).contains("parouimpar") and str(passos).contains(id)

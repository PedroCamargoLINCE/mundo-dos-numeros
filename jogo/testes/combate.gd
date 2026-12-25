class_name ConfereCombate
## Conferências do combate em tempo real e do que ele muda na conta. Chamado por rodar.gd.

static func tudo(t) -> void:
	_parente(t); _avesso(t); _una(t)

static func _luta(ins: Array, op := {}) -> Batalha:
	return Batalha.new([{ "id": "voce", "nome": "Você", "valor": "2", "vida": 30, "vida_max": 30 }], ins, { "sinais": ["+", "−"], "tinta": 9, "tinta_max": 9, "semente": 4 }.merged(op, true))

static func _parente(t) -> void:
	t.teste("o pedaço igual")
	var b := _luta([{ "valor": "8", "tipo": "oito" }, { "valor": "2" }, { "valor": "-9" }, { "valor": "5", "resto": true }])
	var h: Dictionary = b.herois[0]
	t.ig(b.inimigos.map(func(i): return b.tem_parente(i, h)), [true, false, false, false], "só quem tem um você dentro e ainda sobra")
	b.passar({ 1: 0 }, { 1: N.de(2) }); t.ig([N.chave(b.inimigo(1).valor), b.conta.guardados], ["6", 1], "o que ele joga sai dele")
	# da primeira vez vem atrás de você, cala o resto e não machuca
	var g := Golpes.new([{ "uid": 1, "tipo": "oito", "valor": N.de(8) }], 3, { "parente": { "uid": 1, "valor": N.de(2), "persegue": true } }); var ev := []
	for q in 1200:
		if g.acabou(): break
		ev.append_array(g.passo(1 / 60.0, Vector2.ZERO).map(func(x): return x[0]))
	t.e("igual" in ev and g.pegos == { 1: N.de(2) }, "chega em quem está parado"); t.e(g.acabou(), "e a esquiva termina")

static func _avesso(t) -> void:
	t.teste("do avesso")
	for tipo in Golpes.JEITO:
		var g := Golpes.new([{ "uid": 1, "tipo": tipo, "valor": N.de(-9) }], 7)
		for q in 400: g.passo(1 / 60.0, Vector2(sin(q * 0.05), 0))
		t.e(g.tempo > 6, tipo)
	var c := Golpes.new([{ "uid": 1, "tipo": "umUm", "valor": N.de(-9) }], 7); for q in 90: c.passo(1 / 60.0, Vector2.ZERO)
	t.e(c.balas.size() > 0 and c.balas.all(func(b): return b.v.y < 0), "chove para cima")
	var p := Golpes.new([{ "uid": 1, "tipo": "umUm", "valor": N.de("1/2") }], 7); for q in 90: p.passo(1 / 60.0, Vector2.ZERO)
	t.e(p.balas.all(func(b): return b.r < 10), "quem é pedaço joga pedaços")

static func _una(t) -> void:
	t.teste("você e a Una")
	var ats := [{ "uid": 1, "tipo": "grude", "valor": N.de(14) }]
	for solta in [false, true]:
		var g := Golpes.new(ats, 5, { "soltar": true, "porta": "aula" }); var n := 0; var parou := 0
		while not g.acabou() and n < 4000: n += 1; g.passo(1 / 60.0, Vector2.ZERO, false, solta and g.por_um_triz()); parou += int(g.por_um_triz()); if g.porta == null: break
		t.e(g.porta == null, "a grade passa"); t.e(g.ileso() == solta, "junto não cabe, separado cabe"); t.e(solta or parou > 60, "o tempo espera por você")
	var x := Golpes.new(ats, 5, {}); x.passo(0.016, Vector2.ZERO, false, true); t.e(x.abertura == 0, "sem a Una ninguém se separa")
	var y := Golpes.new(ats, 5, {}); y.tempo = 1.0; y.balas = [{ "p": y.eu + Vector2(0, -60), "v": Vector2(0, 160), "r": 12.0, "forma": "texto", "uid": 1 }]
	t.e(Pressente.aviso(y, Vector2.ZERO) in ["ESQUERDA", "DIREITA"], "ela manda sair de baixo"); y.balas = []; t.ig(Pressente.aviso(y, Vector2.ZERO), "", "sem perigo, silêncio")

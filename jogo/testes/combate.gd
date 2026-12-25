class_name ConfereCombate
## Conferências do combate em tempo real e do que ele muda na conta. Chamado por rodar.gd.

static func tudo(t) -> void:
	_clima(t); _miras(t); _segundo(t); _testemunhas(t); _boato(t); _ronda(t); _empreitadas(t); _pressa(t); _juntos(t); _parcela(t); _corpos(t); _caido(t); _moldura(t); _parente(t); _avesso(t); _una(t)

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

static func _segundo(t) -> void:
	t.teste("o segundo ataque")
	for tipo in Golpes.SEGUNDO:
		for v in ["9", "-9"]:
			var ganhou := false
			for s in 6: # tem de dar para sair ileso, desviando bem
				var g := Golpes.new([{ "uid": 1, "tipo": tipo, "valor": N.de(v), "vez": 1 }], s + 1); var r := [Vector2.ZERO, false]; var q := 0
				while not g.acabou() and q < 900: q += 1; if q % 7 == 0: r = preload("res://testes/esquiva.gd").pensar(g, true); g.passo(1 / 60.0, r[0], r[1])
				if g.ileso(): ganhou = true; break
			t.e(ganhou, "%s em %s" % [tipo, v])
	var b := _luta([{ "valor": "8", "tipo": "grude" }]); t.ig(b.atacantes()[0].vez, 0); b.passar(); t.ig(b.atacantes()[0].vez, 1, "alterna")

static func _testemunhas(t) -> void:
	t.teste("quem viu")
	var fiscal := func(v: String, tipo := "fiscalTres"): return { "valor": v, "tipo": tipo }
	var b := _luta([fiscal.call("2"), fiscal.call("1"), fiscal.call("9"), { "valor": "1", "tipo": "resto", "resto": true }])
	b.agir({ "heroi": "voce", "sinal": "−", "alvo": 1 })
	t.ig([b.inimigo(2).intencao.t, b.inimigo(3).memoria.get("animo"), b.inimigo(4).memoria.has("viu")], ["fugir", "raiva", false], "o menor quer ir embora, o maior fica com raiva, resto não conhece ninguém")
	b.passar(); t.ig([b.inimigo(2).saida, b.conta.fugiram, b.inimigo(3).vivo], ["fugiu", 1, true], "e ele vai mesmo")
	b = _luta([fiscal.call("2"), fiscal.call("9")]); var forte := b.dano(b.inimigo(2)); b.igualar(1)
	t.e(not b.inimigo(2).perde_vez and b.dano(b.inimigo(2)) <= ceili(forte / 2.0), "quem vê um igual bate sem convicção")
	var n := {}
	for animo in ["", "duvida"]:
		n[animo] = 0; var g := Golpes.new([{ "uid": 1, "tipo": "resto", "valor": N.de(9), "animo": animo }], 5)
		while not g.acabou(): var q := g.balas.size(); g.passo(1 / 60.0, Vector2.ZERO); n[animo] += maxi(0, g.balas.size() - q)
	t.e(n.duvida > 0 and n.duvida < n[""] * 0.7, "e joga menos: %s" % n)
	b = _luta([fiscal.call("3"), { "valor": "9", "tipo": "fiscalNove", "padrao": [{ "t": "fechar", "sinal": "+" }] }]); b.agir({ "heroi": "voce", "sinal": "−", "alvo": 1 })
	t.e(not b.inimigo(1).perde_vez, "tirar dois não muda ninguém de lado")
	b = _luta([fiscal.call("4"), { "valor": "9", "tipo": "fiscalNove", "padrao": [{ "t": "fechar", "sinal": "+" }] }]); b.herois[0].valor = N.de(1); b.agir({ "heroi": "voce", "sinal": "−", "alvo": 1 })
	t.ig([b.inimigo(1).perde_vez, b.inimigo(2).intencao.t, b.inimigo(2).fechado], [true, "atacar", ""], "colega em crise, colega na frente")
	b = _luta([fiscal.call("12", "duplaA").merged({ "regras": { "elo": "dupla" } }), fiscal.call("18", "duplaB").merged({ "regras": { "elo": "dupla" }, "padrao": [{ "t": "fechar", "sinal": "÷" }] })]); b.herois[0].valor = N.de(1)
	var ev: Array = b.agir({ "heroi": "voce", "sinal": "−", "alvo": 1 }).eventos; t.e(not ev.any(func(x): return x.t == "viu") and b.vivos().all(func(i): return i.perde_vez), "quem é ligado entra em crise junto, não cobre")
	for x in Testemunhas.BANDO.values(): t.e(Testemunhas.FALAS.has(x), x)
	for x in Testemunhas.ULTIMAS: t.e(Bichos.TODOS.has(x) and not Testemunhas.ULTIMAS[x].trim_suffix("*").right(1) in [".", "…", "!", "?"], "a última frase não termina: " + x)

static func _empreitadas(t) -> void:
	t.teste("empreitadas")
	var f := func(v: String) -> Dictionary: return { "valor": v, "tipo": "capanga" }
	var nova := func(id: String, ins: Array) -> Batalha:
		var x: Dictionary = Empreitadas.TODAS[id].duplicate(true); if x.has("reforco"): x.reforco = x.reforco.map(func(r): return f.call(r.get_slice("@", 1)))
		var b := _luta(ins, { "empreitada": x }); b.herois[0].vida = 9999; b.herois[0].vida_max = 9999; return b
	for id in Empreitadas.TODAS: var x: Dictionary = Empreitadas.TODAS[id]; t.ig(x.falas.size(), x.get("rodadas", x.get("passos")), "uma fala por rodada: " + id)
	var b: Batalha = nova.call("salao", [f.call("2"), f.call("9")]); b.agir({ "heroi": "voce", "sinal": "−", "alvo": 1 })
	t.ig(b.vivos().size(), 1, "caiu um"); b.passar(); t.ig(b.vivos().map(func(i): return N.chave(i.valor)), ["9", "19"], "e entra outro pela porta")
	b = nova.call("salao", [f.call("2")]); b.agir({ "heroi": "voce", "sinal": "−", "alvo": 1 }); t.ig([b.fim, b.vivos().size()], ["", 1], "derrubar todo mundo não acaba nada")
	for k in 3: b.passar(); t.ig(b.fim, "", "ainda não")
	var ev := b.passar(); t.ig([b.fim, ev[-1].t, ev[-2].t], ["vitoria", "fim", "recado"], "quatro rodadas de pé, e acabou")
	b = nova.call("velho", [f.call("9"), f.call("7")]); var quem := b.vivos().filter(func(i): return i.intencao.t == "puxar")
	t.ig(quem.size(), 1, "um puxa, o outro bate"); b.agir({ "heroi": "voce", "sinal": "−", "alvo": quem[0].uid })
	t.ig(quem[0].intencao.t, "atacar", "quem apanha larga"); b.passar(); t.ig(b.puxado, 0); var outro := b.vivos().filter(func(i): return i.intencao.t == "puxar")
	t.e(outro.size() == 1 and outro[0].uid != quem[0].uid, "e na rodada seguinte é a vez do outro")
	for k in 3: b.passar()
	t.ig([b.puxado, b.conta.get("levou"), b.vivos().any(func(i): return i.intencao.t == "puxar")], [3, 1, false], "ninguém mexeu: levaram, e a luta segue")

static func _ronda(t) -> void:
	t.teste("briga faz barulho")
	for r in Ronda.QUEM: for q in Ronda.QUEM[r]: t.e(Bichos.TODOS.has(q[1].get_slice("@", 0)), q[1])
	var b := _luta([{ "valor": "50" }]); b.herois[0].vida = 9999; b.ronda = { "valor": "3", "tipo": "fiscalTres" }; var ouviu := []
	for k in 5: ouviu.append(b.passar().filter(func(x): return x.t in ["apito", "chamou"]).map(func(x): return x.t))
	t.ig(ouviu, [[], ["apito"], ["apito"], ["chamou"], []], "longe, na esquina, aqui"); t.ig(b.vivos().size(), 2)
	var m := Mundo.new(null, Estado.new()); m.e.mapa = "desparelha"; t.ig(Ronda.de(m, {}), "", "sem cartaz ninguém liga")
	m.e.vigilancia = 60; Procurado.anotar(m); t.ig([Ronda.de(m, {}), Ronda.de(m, { "chefe": "1" })], ["fiscalTres", ""], "com o seu número no cartaz, ouvem")

static func _boato(t) -> void:
	t.teste("o que contam de vocês")
	for x in Testemunhas.BANDO.values(): t.e(Testemunhas.QUEM.has(x) and ["contou", "engano", "medo", "duvida"].all(func(k): return Testemunhas.BOATO[x].has(k)), x)
	var f := func(v: String) -> Dictionary: return { "valor": v, "tipo": "fiscalNove" }
	var e := Estado.new(); var b := _luta([f.call("2"), f.call("1"), f.call("9")])
	b.agir({ "heroi": "voce", "sinal": "−", "alvo": 1 }); b.passar(); Boato.anotar(e, b)
	t.ig(Boato.de(e, "regua"), { "t": "contou", "sinal": "−" }, "quem fugiu contou"); t.ig([Boato.sabem(e).size(), Boato.de(e, "familia").t], [1, ""], "e só para os dele")
	b = _luta([{ "valor": "9", "tipo": "capanga" }]); Boato.levar(e, b); t.ig(b.boato, {}, "a Família não ouviu")
	b = _luta([f.call("5"), f.call("9")]); Boato.levar(e, b)
	t.ig([b.boato.uid, b.inimigo(2).fechado, Boato.de(e, "regua").t], [2, "−", ""], "o maior chega preparado, e o boato se gasta"); t.e("tirar" in b.boato.texto, b.boato.texto)
	t.e(not b.agir({ "heroi": "voce", "sinal": "−", "alvo": 2 }).ok, "para a conta de sempre, fechado")
	var ev: Array = b.agir({ "heroi": "voce", "sinal": "+", "alvo": 2 }).eventos
	t.e(ev.any(func(x): return x.t == "viu" and x.animo == "duvida"), "para outra, ele não estava pronto"); t.ig(b.inimigo(2).forca, 0.5)
	b = Batalha.new([b.herois[0], b.herois[0].merged({ "id": "cinco" }, true)], [f.call("9").merged({ "pressa": "já" })], { "sinais": ["+", "−"], "semente": 4 }); e.bandeiras.contou_regua = 2; Boato.levar(e, b); t.e(not b.largar(), "quem sabe espera")
	e.bandeiras.zerou_regua = Boato.MEDO; b = _luta([f.call("9")]); Boato.levar(e, b); t.ig(b.boato, {}, "sozinho ele não tem para quem deixar")
	b = _luta([f.call("9"), f.call("5")]); Boato.levar(e, b); t.ig([b.inimigo(2).intencao.t, b.inimigo(1).intencao.t], ["fugir", "atacar"], "o menor já quer ir embora")
	e.bandeiras.igualou_regua = Boato.DUVIDA; b = _luta([f.call("9")]); Boato.levar(e, b); t.ig([b.inimigo(1).forca, e.bandeiras.size()], [0.5, 0], "quem ouviu dos felizes bate sem convicção")

static func _pressa(t) -> void:
	t.teste("quem chega batendo")
	var junto := func(ins: Array) -> Batalha: var q := _luta([]); return Batalha.new([q.herois[0], q.herois[0].merged({ "id": "cinco" }, true)], ins, { "sinais": ["+", "−"], "semente": 4 })
	var b: Batalha = junto.call([{ "valor": "6", "tipo": "juros", "pressa": "já", "padrao": [{ "t": "operar", "sinal": "×", "com": "2" }] }, { "valor": "9" }])
	t.ig([b.largar(), b.atacantes().map(func(a): return a.uid)], [true, [1]], "só quem tem pressa")
	b.chegada({ 1: 0 }); t.ig([_vidas(b), b.inimigo(1).intencao.t, b.rodada, b.largar()], [60, "operar", 1, false], "desviou, e a luta segue como estava combinada")
	b = junto.call([{ "valor": "6", "pressa": "já" }]); b.largar(); var d := b.dano(b.inimigo(1)); b.chegada(); t.ig(_vidas(b), 60 - d); t.e(d < b.dano(b.inimigo(1)), "bate mais fraco do que na vez dele")
	t.e(not junto.call([{ "valor": "9" }]).largar(), "sem pressa ninguém larga na frente"); t.e(not _luta([{ "valor": "6", "pressa": "já" }]).largar(), "nem contra quem está sozinho")

static func _corpos(t) -> void:
	t.teste("cada um desvia do seu jeito")
	for id in Gente.HEROIS: t.e(id in ["voce", "una"] or Corpo.FALA.has(id), "falta o jeito de " + id)
	var novo := func(id: String) -> Golpes:
		var g := Golpes.new([{ "uid": 1, "tipo": "resto", "valor": N.de(1) }], 5, { "corpo": id }); g.fontes.clear(); g.gota = null
		g.balas.append({ "p": g.eu + Vector2(60, 0), "v": Vector2.ZERO, "r": 8.0, "forma": "bola", "uid": 1, "dura": 99.0 }); g.balas.append({ "p": g.eu + Vector2(-60, 0), "v": Vector2.ZERO, "r": 8.0, "caixa": Vector2(8, 60), "forma": "barra", "uid": 1, "dura": 99.0 }); return g
	var g: Golpes = novo.call("cinco"); for k in 100: g.passo(1 / 60.0, Vector2.ZERO)
	t.ig(g.balas.size(), 2, "antes do cinco, nada"); for k in 40: g.passo(1 / 60.0, Vector2.ZERO)
	t.ig(g.balas.size(), 1, "no cinco, o que é leve some; parede, não")
	g = novo.call("treze"); g.passo(1 / 60.0, Vector2.ZERO, true); t.e(g.balas[0].v.x > 200 and g.balas[1].v == Vector2.ZERO, "a vassoura manda longe")
	g = novo.call("meia"); t.e(g.raio() < Golpes.RAIO, "metade do lugar")
	g = novo.call("menosQuatro"); g.passo(1 / 60.0, Vector2.ZERO, true); t.e(g.pulo > Golpes.PULO, "atravessa por mais tempo")

static func _caido(t) -> void:
	t.teste("quem caiu está ali do lado")
	for id in Gente.HEROIS: t.e(Corpo.CHAO.has(id), id)
	var g := Golpes.new([{ "uid": 1, "tipo": "resto", "valor": N.de(1) }], 5, { "caido": "cinco" }); g.fontes.clear(); g.eu = g.caido.p + Vector2(20, 0)
	for k in 90: g.passo(1 / 60.0, Vector2.ZERO)
	t.ig(g.ergueu, "", "não é de uma vez"); for k in 60: g.passo(1 / 60.0, Vector2.ZERO)
	t.ig([g.ergueu, g.caido], ["cinco", null], "parado ao lado, levanta")
	g = Golpes.new([{ "uid": 1, "tipo": "resto", "valor": N.de(1) }], 5, { "caido": "cinco" }); while not g.acabou(): g.passo(1 / 60.0, Vector2.ZERO)
	t.ig(g.ergueu, "", "de longe, não")
	var b := Batalha.new([{ "id": "voce", "nome": "Você", "valor": "2", "vida": 30, "vida_max": 30 }, { "id": "cinco", "nome": "Cinco", "valor": "5", "vida": 0, "vida_max": 30 }], [{ "valor": "9" }], { "sinais": ["+", "−"], "semente": 4 })
	t.ig(b.no_chao(), "cinco"); b.erguer("cinco", "voce"); t.ig(b.heroi("cinco").vida, 8); b.heroi("cinco").vida = 0; t.ig(b.no_chao(), "", "uma vez por luta para cada um")

static func _moldura(t) -> void:
	t.teste("a caixa também é do chefe")
	for q in [["onze", "11", "corredor", ""], ["carcereiro", "120", "cela", "chaveiros"], ["carcereiro", "30", "cela", "chaveiros"], ["madrinha", "97", "laco", "agulhas"], ["madrinha", "73", "laco", "agulhas"]]:
		var ganhou := 0; var saiu := false
		for s in 10:
			var a := { "uid": 1, "tipo": q[0], "valor": N.de(q[1]) }; if q[3] != "": a.jeito = q[3]
			var g := Golpes.new([a], s + 1, { "moldura": q[2] }); var r := [Vector2.ZERO, false]; var n := 0
			while not g.acabou() and n < 900:
				n += 1; if n % 7 == 0: r = preload("res://testes/esquiva.gd").pensar(g, true)
				g.passo(1 / 60.0, r[0], r[1]); if not g.campo.has_point(g.eu): saiu = true
			if g.ileso(): ganhou += 1
		t.e(ganhou >= 3, "dá para sair ileso: %s, %d de 10" % [q, ganhou]); t.e(not saiu, "ninguém pisa fora: %s" % q[2])

static func _parcela(t) -> void:
	t.teste("parcela paga")
	var b := _luta([{ "valor": "50", "tipo": "juros", "regras": { "amortiza": true } }]); var d := b.dano(b.inimigo(1)); b.passar()
	t.ig([N.chave(b.inimigo(1).valor), b.herois[0].vida], [str(50 - d), 30 - d], "o que ele tira de você sai da dívida")
	b = _luta([{ "valor": "50", "regras": { "amortiza": true } }]); b.passar({ 1: 0 }); t.ig(N.chave(b.inimigo(1).valor), "50", "quem desvia não paga")

static func _juntos(t) -> void:
	t.teste("dois que fazem uma conta")
	var b := _luta([{ "valor": "12", "tipo": "duplaA" }, { "valor": "18", "tipo": "duplaB" }, { "valor": "7", "tipo": "resto" }])
	t.ig(b.dupla(), [], "na primeira vez cada um bate sozinho"); b.passar(); t.ig(b.dupla().map(func(i): return i.uid), [1, 2], "depois, os dois da Régua")
	for x in Testemunhas.BANDO.values(): t.e(Testemunhas.JUNTOS.has(x), x)
	var at := func(x: int, y: int) -> Array: return [{ "uid": 1, "tipo": "duplaA", "valor": N.de(x) }, { "uid": 2, "tipo": "duplaB", "valor": N.de(y) }]
	for q in [[12, 18], [29, 31], [-12, -30], [100, 3]]:
		var ganhou := 0
		for s in 8:
			var g := Golpes.new(at.call(q[0], q[1]), s + 1, { "juntos": [1, 2, q[0], q[1], null] }); var r := [Vector2.ZERO, false]; var n := 0
			while not g.acabou() and n < 900: n += 1; if n % 7 == 0: r = preload("res://testes/esquiva.gd").pensar(g, true); g.passo(1 / 60.0, r[0], r[1])
			if g.ileso(): ganhou += 1
		t.e(ganhou >= 3, "dá para sair ileso de %s: %d de 8" % [q, ganhou])
	var g := Golpes.new(at.call(12, 18), 3, { "juntos": [1, 2, 12, 18, N.de(6)] }); var visto := false
	while not g.acabou(): g.passo(1 / 60.0, Vector2.ZERO); if g.parente != null and g.parente.texto == "6" or g.pegos.size(): visto = true
	t.e(visto, "18 − 12 é você: não machuca, dá para guardar")
	g = Golpes.new(at.call(5, 5), 3, { "juntos": [1, 2, 5, 5, null] }); var sumiu := false; g.balas.append({ "p": Vector2(20, 20), "v": Vector2.ZERO, "r": 5.0, "forma": "bola", "dura": 99.0, "uid": 1 })
	while not g.acabou(): for ev in g.passo(1 / 60.0, Vector2.ZERO): if ev[0] == "conta" and g.duo.sinal == "−": sumiu = g.balas.is_empty()
	t.e(sumiu, "5 − 5: some tudo")

static func _vidas(b: Batalha) -> int: return b.herois.reduce(func(s, h): return s + h.vida, 0)

static func _miras(t) -> void:
	t.teste("cada um no seu tempo")
	for id in Gente.HEROIS: t.e(id == "voce" or Miras.tem(id) and Miras.GRITOS.has(id), "falta a mira de " + id)
	for id in Miras.FALA:
		for certo in [true, false]:
			var m := Miras.criar(id, 0.5); var n := 0
			while not m.acabou() and n < 400:
				n += 1; var agora: float = m.t + 1 / 60.0
				var bate: bool = certo and m.alvos.any(func(a): return agora >= a + (0.2 if id == "una" else 0.0) and agora - 1 / 60.0 < a + (0.2 if id == "una" else 0.0))
				if id == "treze": m.passo(1 / 60.0, certo and n == 20, certo and n >= 20 and agora < m.alvos[0])
				else: m.passo(1 / 60.0, bate, bate)
			t.ig([m.acabou(), m.cheio()], [true, certo], id); m.free()
	var b := _luta([{ "valor": "9" }]); b.tinta = 3; t.ig([b.meia_mosca(), b.tinta, b.meia_mosca(), b.tinta], [false, 3, true, 4], "meio com meio dá um")

static func _clima(t) -> void:
	t.teste("o lugar também briga")
	for id in Mapas.todos: var c: String = Mapas.todos[id].clima; t.e(c == "" or Clima.TODOS.has(c), "%s: clima %s não existe" % [id, c])
	var soma := 0.0
	for i in 5600: soma += Clima.passo("tique", i * 0.001)
	t.e(absf(soma / 5600 - 1) < 0.02, "na média os golpes andam igual")
	var g := Golpes.new([{ "uid": 1, "tipo": "resto", "valor": N.de(1) }], 5, { "clima": "vento" }); var x := []
	for q in 240: g.passo(1 / 60.0, Vector2.ZERO); x.append(g.eu.x)
	t.e(x.max() > Golpes.TAM.x / 2 + 40, "a rajada empurra"); t.e(Clima.escuro("lampada", 2.0) == 1.0 and Clima.escuro("lampada", 3.0) == 0.0, "a luz volta")
	var anda := {}
	for clima in ["", "fio"]: # do mesmo lugar, em cima do fio, por um quarto de segundo
		var q := Golpes.new([{ "uid": 1, "tipo": "resto", "valor": N.de(1) }], 5, { "clima": clima }); q.eu = Vector2(170, 118); for k in 15: q.passo(1 / 60.0, Vector2.UP); anda[clima] = 118 - q.eu.y
	t.e(anda.fio < anda[""] * 0.9, "o fio prende o pé: %s" % anda)
	t.e(Clima.na_luz("holofote", Vector2(Clima.facho(2.0), 100), 2.0) and not Clima.na_luz("holofote", Vector2(Clima.facho(2.0) + 100, 100), 2.0), "dentro e fora do facho")
	for c in ["holofote", "fio", "gelo"]: for tipo in ["capanga@17", "gemeo@59", "testador@23", "falsoPrimo@91"]:
		var ganhou := 0
		for s in 8:
			var q := Golpes.new([{ "uid": 1, "tipo": tipo.get_slice("@", 0), "valor": N.de(tipo.get_slice("@", 1)) }], s + 1, { "clima": c }); var r := [Vector2.ZERO, false]; var n := 0
			while not q.acabou() and n < 900: n += 1; if n % 7 == 0: r = preload("res://testes/esquiva.gd").pensar(q, true); q.passo(1 / 60.0, r[0], r[1])
			if q.ileso(): ganhou += 1
		t.e(ganhou >= 3, "%s com %s: ileso %d de 8" % [tipo, c, ganhou])

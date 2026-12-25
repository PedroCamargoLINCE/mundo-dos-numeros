class_name TesteProcurado
## Procurado pelo número (nucleo/procurado.gd): o cartaz, o alcance do fiscal, o disfarce, a blitz e o preço.
## Chamado de testes/rodar.gd com o próprio corredor de testes (t.teste, t.e, t.ig).

static func mundo(valor: String, vigilancia: int) -> Robo:
	var r := Robo.new(5); var m := r.m
	m.e.mapa = "desparelha"; m.e.bandeiras = { "somou": 1, "caderno": 1, "entrouCidade": 1 }; m.e.valor = valor; m.e.vigilancia = vigilancia
	m.por("N:b"); m.montar()
	return r

static func conferir(t) -> void:
	t.teste("procurado: o cartaz")
	var r := mundo("5", 0); var m := r.m
	var fiscal := { "tipo": "bicho", "fiscal": "1" }; var conta := { "tipo": "bicho" }; var manso := { "tipo": "bicho", "fiscal": "1", "manso": "1" }
	t.ig([Procurado.conferir(m), Procurado.ativo(m), Procurado.lista(m)], [false, false, []], "sem vigilância não se procura ninguém")
	t.ig([Procurado.alcance(m, fiscal), Procurado.alcance(m, conta), Procurado.alcance(m, manso)], [4, 4, 0], "todo mundo vê de quatro casas")
	await m.rodar(func(): await Procurado.ler(m)); t.e(r.diario[-1].contains("em branco"), "o cartaz está em branco: %s" % r.diario[-1])
	m.e.vigilancia = 55
	t.ig([Procurado.conferir(m), Procurado.lista(m), Procurado.sou(m), Procurado.no_cartaz(m)], [true, ["5"], true, "5"], "passou do meio: o número que você é vai para o cartaz")
	t.e(not Procurado.conferir(m), "só avisa uma vez")
	t.ig([Procurado.alcance(m, fiscal), Procurado.alcance(m, conta), Procurado.alcance(m, manso)], [7, 4, 0], "fiscal vê de longe quem está no cartaz")
	t.ig([Procurado.caro(m), Procurado.blitz(m), m.preco({}, 10)], [false, false, 10], "com 55 a loja ainda não cobra")
	m.e.vigilancia = 85; t.ig([Procurado.caro(m), Procurado.blitz(m), m.preco({}, 10)], [true, true, 15], "com 85 cobra, e a blitz acha")
	await m.rodar(func(): await Procurado.ler(m)); t.e(r.diario[-2].contains("PROCURA-SE O *5*") and r.diario[-1].contains("retrato"), "o cartaz diz quem: %s" % r.diario[-2])

	t.teste("procurado: virar outro número")
	m.e.valor = "6"
	t.ig([Procurado.sou(m), Procurado.disfarce(m), Procurado.alcance(m, fiscal), Procurado.alcance(m, conta)], [false, true, 0, 4], "o fiscal procura um 5: um 6 passa. Conta de rua não lê cartaz")
	t.ig([Procurado.caro(m), Procurado.blitz(m), m.preco({}, 10)], [false, false, 10], "a loja e a blitz também só conhecem o 5")
	await m.rodar(func(): await Procurado.ler(m)); t.e(r.diario[-1].contains("Não é com você"), r.diario[-1])
	var f := { "tipo": "bicho", "fiscal": "1", "pausa": 0 }
	t.ig([Procurado.duvida(m, f, 6), Procurado.duvida(m, f, 3), f.pausa, Procurado.duvida(m, f, 2)], [false, true, 4, false], "de perto ele para e olha, uma vez")
	t.e(not Procurado.duvida(m, { "tipo": "bicho", "pausa": 0 }, 2), "conta de rua não tem dúvida")
	Procurado.viram(m, false); t.ig(Procurado.lista(m), ["5"], "ganhar de conta de rua não põe ninguém no cartaz")
	Procurado.viram(m, true); t.ig([Procurado.lista(m), Procurado.sou(m), Procurado.nomes(m)], [["5", "6"], true, "o *5* e o *6*"], "ganhar de fiscal, sim: ele conta que número bateu")
	m.e.valor = "1/2"; Procurado.viram(m, true); m.e.valor = "-3"; Procurado.viram(m, true)
	t.ig([Procurado.lista(m), Procurado.nomes(m)], [["6", "1/2", "-3"], "o *6*, o *1/2* e o *−3*"], "no cartaz cabem três: o mais velho sai")
	m.e.valor = "5"; t.e(Procurado.disfarce(m), "e quem saiu do cartaz pode voltar a ser o que era")
	m.e.vigilancia = 49
	t.ig([Procurado.conferir(m), Procurado.ativo(m), Procurado.lista(m), Procurado.alcance(m, fiscal)], [false, false, [], 4], "baixou do meio: cartaz em branco, tudo como antes")
	t.e(not m.e.bandeiras.keys().any(func(k): return k.begins_with("procurado:")), "e não sobra bandeira")

	t.teste("procurado: na rua")
	r = mundo("5", 60); m = r.m
	var w = m.coisa("W"); var p = m.coisa("p")
	t.e(p != null and p.has("procurado") and m.caminho(Vector2i(p.x, p.y + 1)) != null, "Desparelha tem um cartaz, e dá para chegar nele")
	for c in m.coisas: if c.tipo == "bicho" and c != w: c.sumiu = true
	m.e.x = w.x + 6; m.e.y = w.y
	await m.tique()
	t.e(r.diario.any(func(l): return l.contains("É o seu")), "a primeira vez, na rua, o cartaz aparece: %s" % [r.diario.slice(-3)])
	t.ig([Procurado.lista(m), m.v("visto.procuradoEstreia")], [["5"], 1], "com o seu número")
	await m.tique(); t.e(w.viu, "a seis casas o fiscal já viu você")
	m.montar(); w = m.coisa("W")
	for c in m.coisas: if c.tipo == "bicho" and c != w: c.sumiu = true
	m.e.valor = "6"; m.e.x = w.x + 3; m.e.y = w.y
	await m.tique()
	t.ig([w.get("viu", false), w.get("duvidou", false), m.v("duvidas"), [w.x, w.y]], [false, true, 1, [w.x0, w.y0]], "sendo 6, a três casas: ele olha, não acha o 5 e fica onde está")
	t.e(r.diario.any(func(l): return l.contains("Passou por aqui o *5*?")), "e pergunta se você viu o 5")
	t.e(r.diario.any(func(l): return l.begins_with("[duvida]")), "com o número em cima da cabeça")
	var antes: int = m.e.vigilancia
	for i in 6: await m.tique()
	t.ig([w.get("viu", false), m.e.mapa, r.lutas.size()], [false, "desparelha", 0], "e não vem atrás")
	t.e(antes == 55, "apontar para o outro lado baixa um pouco a vigilância: %d" % antes)

extends SceneTree
## Abre o jogo de verdade e fotografa. Uso: tela telas -- roteiro   (veja os casos em _ir)
var pr: Principal
var n := 0
func _init() -> void: _ir.call_deferred()
func quadros(q: int) -> void: for i in q: await process_frame
func foto(nome: String) -> void:
	await process_frame; await process_frame
	root.get_texture().get_image().save_png("/tmp/f_%s.png" % nome); print(">> foto ", nome)
func tecla(a: String) -> void:
	var ev := InputEventAction.new(); ev.action = a; ev.pressed = true; Input.parse_input_event(ev)
	if a == "confirmar": var k := InputEventAction.new(); k.action = "ui_accept"; k.pressed = true; Input.parse_input_event(k)
	await process_frame; await process_frame
	for k in [a, "ui_accept"]: ev = InputEventAction.new(); ev.action = k; ev.pressed = false; Input.parse_input_event(ev)
	await process_frame
func seg(s: float) -> void: await create_timer(s).timeout
func estado(mapa: String, marca: String, op := {}) -> Estado:
	var e := Estado.new(); e.mapa = mapa
	for k in op: e.set(k, op[k])
	for id in e.grupo: e.vida[id] = e.vida_max(id)
	var m := Mundo.new(null, e); m.por(marca)
	return e
func jogar(e: Estado) -> void:
	await pr.jogar(3, e); await seg(0.5)
func _ir() -> void:
	pr = load("res://cena/principal.tscn").instantiate(); root.add_child(pr)
	await seg(0.6)
	var a := OS.get_cmdline_user_args(); var caso: String = a[0] if a.size() else "titulo"
	match caso:
		"titulo": await foto("titulo")
		"quadro": # quadro <nome> [valor] [segundos]: uma ilustração de tela cheia, com uma fala por cima
			await jogar(estado("vila", "8:b", { "valor": a[2] if a.size() > 2 else "2", "bandeiras": { "acordou": 1 } }))
			pr.m.rodar(func(): await pr.m.comando("quadro", [a[1]], {}); await pr.m.narrar("Uma linha de narração, para ver a ilustração com a caixa de fala por cima."))
			await seg(float(a[3]) if a.size() > 3 else 1.6); await foto("quadro_" + a[1])
		"mapa":
			await jogar(estado(a[1], a[2], { "vigilancia": 30, "missoes": { "una": "procurar" }, "ordem_missoes": ["una"], "bandeiras": { "acordou": 1, "falouVo": 1, "somou": 1 if a.size() > 3 else 0, "caderno": 1 } }))
			await seg(0.8); await foto("mapa_" + a[1])
		"tudo": # tudo <mapa> <marca> [marcas,separadas]: o mapa inteiro numa foto só
			var bs := { "acordou": 1 }
			if a.size() > 3: for k in a[3].split(","): bs[k] = 1
			await jogar(estado(a[1], a[2], { "bandeiras": bs })); pr.palco.camera.set_process(false)
			var g: Array = pr.m.mapa().grade; var tam := Vector2(g[0].length(), g.size()) * Palco.T; pr.palco.set_process(false); pr.painel.visible = false
			var c := pr.palco.camera; c.limit_left = -9999; c.limit_top = -9999; c.limit_right = 99999; c.limit_bottom = 99999; c.position_smoothing_enabled = false
			c.zoom = Vector2.ONE * minf(root.get_visible_rect().size.x / tam.x, root.get_visible_rect().size.y / tam.y); c.position = tam / 2; await seg(2.4); await foto("tudo_" + a[1])
		"estados": # fotografa os estados guardados pelo jogada.gd
			for arq in a.slice(1):
				var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(arq))
				if pr.titulo_ == null: pr.mostrar_titulo()
				await jogar(Estado.de_dados(d.estado))
				if d.has("luta"): pr.m.batalhar(d.luta, d.op); await seg(1.9)
				else: await seg(0.3)
				await foto("e_" + arq.get_file().get_basename())
				if d.has("luta"): break
		"cena": # cena <estado.json> <mapa> <marca> <cena> <marcas,separadas> <cada quantos segundos> <quantas fotos>
			var es := Estado.de_dados(JSON.parse_string(FileAccess.get_file_as_string(a[1])).estado); es.mapa = a[2]
			for k in a[5].split(",", false): es.bandeiras[k] = 1
			Mundo.new(null, es).por(a[3]); await jogar(es)
			if not Roteiro.cenas.has(a[4]): print(">> não existe: ", Roteiro.erros); quit(1); return
			var fim := [false]
			pr.m.rodar(func(): await Roteiro.rodar(a[4], pr.m); fim[0] = true)
			for i in int(a[7]):
				var ate := Time.get_ticks_msec() + int(float(a[6]) * 1000)
				while Time.get_ticks_msec() < ate: await seg(0.12); if pr.aberto == null and pr.luta == null: tecla("confirmar")
				await foto("c_%s_%02d" % [a[4], i])
				if fim[0]: break
		"esquiva": # esquiva <estado.json> <mapa> <marca> <bicho@v,bicho@v>
			var es := Estado.de_dados(JSON.parse_string(FileAccess.get_file_as_string(a[1])).estado); es.mapa = a[2]; es.valor = "3"; es.curar(); es.bandeiras.erase("sabeDesviar")
			Mundo.new(null, es).por(a[3]); await jogar(es)
			pr.m.batalhar(Array(a[4].split(",")), {}); await seg(1.2)
			for h in pr.luta.b.herois: h.agiu = true
			for i in pr.luta.b.inimigos: i.perde_vez = false; if i.intencao.t != "atacar": i.intencao = { "t": "atacar", "alvo": "voce" }
			pr.luta.escolheu.emit({ "t": "passar" }); await seg(1.75); await foto("q_%s_0" % a[4]); await seg(0.95); await foto("q_%s_1" % a[4])
		"caixa": # caixa <aula|igual|una|muda|avesso|bicho@v,…> <tempos em segundos, separados por vírgula>: a esquiva parada, fotografada nesses instantes (ou em triz, grito, solto)
			var como: String = a[1]; var bs := { "acordou": 1, "somou": 1, "sabeDesviar": 1 }
			if como != "igual": bs.conheceIgual = 1
			if como not in ["muda", "igual"]: bs.unaVoz = 1
			if como not in ["aula", "muda", "igual"]: bs.sabeSoltar = 1
			await jogar(estado("vila", "8:b", { "valor": "2", "sinais": ["+", "−"], "pode_igualar": true, "grupo": ["voce"] + Array(a).filter(func(x): return Corpo.FALA.has(x)), "bandeiras": bs }))
			for x in a: if x.begins_with("clima="): Mapas.todos.vila.clima = x.trim_prefix("clima="); como += "_" + Mapas.todos.vila.clima; bs["clima_" + Mapas.todos.vila.clima] = 1
			pr.m.batalhar({ "aula": ["grude@14", "grude@21"], "igual": ["oito"], "una": ["umUm@17"], "muda": ["umUm@17"], "avesso": ["juros@-12"] }.get(como, Array(como.get_slice("_", 0).split(","))), {}); await seg(1.2)
			for i in pr.luta.b.inimigos: i.intencao = { "t": "atacar", "alvo": pr.m.e.grupo[-1] }; i.memoria.golpes = 1 if "segundo" in a else 0
			for x in a: if x.begins_with("moldura="): pr.luta.b.inimigos[0].intencao.merge({ "moldura": x.trim_prefix("moldura="), "jeito": "chaveiros" if a[1].begins_with("carcereiro") else Golpes.JEITO[a[1].get_slice("@", 0)] }, true)
			for x in a: if x.begins_with("caiu="): pr.luta.b.heroi(x.trim_prefix("caiu=")).vida = 0
			var cx: Caixa = null
			for q in 900:
				if pr.luta.modo == "acao": pr.luta.escolheu.emit({ "t": "passar" })
				await process_frame
				for f in pr.luta.get_children(): if f is Caixa: cx = f
				if cx != null: break
			if cx == null: print(">> a caixa não abriu"); quit(1); return
			if cx.g.caido != null: cx.g.eu = cx.g.caido.p + Vector2(34, 0)
			for s in a[2].split(","):
				# em vez de um tempo: triz (a grade em cima de você), grito (a Una falando), solto (vocês separados)
				while is_instance_valid(cx) and not (cx.g.tempo >= float(s) if s.is_valid_float() else { "triz": cx.dentro._triz >= 1, "grito": cx.dentro._t < 0.3, "solto": cx.g.abertura > 80 }[s]): await process_frame
				await foto("x_%s_%s" % [como.replace("@", ""), s])
				if como == "aula" and is_instance_valid(cx) and cx.g.por_um_triz(): cx.g.passo(0.01, Vector2.ZERO, false, true)
		"miras": # miras <heroi> <tempos>: o jeito de cada um acertar
			var h: String = a[1]
			await jogar(estado("vila", "8:b", { "valor": "2", "sinais": ["+", "−"], "pode_igualar": true, "grupo": ["voce"] + ([] if h == "una" else [h]), "bandeiras": { "acordou": 1, "somou": 1, "mira_" + h: 1 } })); pr.m.batalhar(["oito@28"], {}); await seg(1.6)
			var mi := Miras.criar(h, 0.4); mi.muda = "muda" in a; mi.position = pr.luta.inim[1].position + Vector2(0, -90); pr.luta.arena.add_child(mi)
			for s in a[2].split(","):
				while mi.t < float(s): mi.passo(0.02, false, true); if h == "treze": mi.segurando = 0.1
				await foto("m_%s_%s" % [h, s])
		"fuga": # fuga <estado.json>: os becos, com fiscais no rastro
			var es := Estado.de_dados(JSON.parse_string(FileAccess.get_file_as_string(a[1])).estado); es.mapa = "fundos"; es.missoes.una = "torre"; es.bandeiras.entrouFundos = 1
			Mundo.new(null, es).por("b:c"); await jogar(es); await foto("fuga0")
			for i in 3:
				var alvo: Vector2i = [Vector2i(14, 15), Vector2i(19, 9), Vector2i(31, 5)][i]; pr.palco.rota = pr.m.caminho(alvo) if pr.m.caminho(alvo) != null else []
				await seg(1.5); await foto("fuga%d" % (i * 2 + 1)); await seg(1.1); await foto("fuga%d" % (i * 2 + 2))
		"corrida":
			await jogar(estado("vila", "8:b", { "grupo": ["voce", "cinco", "meia"], "valor": "8" })); pr.robo = true; pr.palco.p = Paletas.TODAS.parelha; pr.corrida(Corrida.new(Bichos.FUGA, 4))
			await seg(5.0); await foto("corrida0")
			for i in 5: await seg(float(a[1]) if a.size() > 1 else 3.0); await foto("corrida%d" % (i + 1))
		"queda": # a queda do começo do ato 4: antes do zero, o zero e depois
			await jogar(estado("patioVazio", "c:b", { "grupo": ["voce", "cinco", "meia", "treze"], "valor": "13" })); pr.robo = true; pr.corrida(Corrida.new([], 4, "queda"))
			await seg(5.0); await foto("queda0"); await seg(7.0); await foto("queda1"); await seg(6.3); await foto("queda2"); await seg(2.0); await foto("queda3"); await seg(8.0); await foto("queda4")
		"carrinho": # o carrinho de sorvete no lago que quebra, no fim do ato 4
			await jogar(estado("vermelho", "M:b", { "grupo": ["voce", "cinco", "meia", "menosQuatro"], "valor": "-7" })); pr.robo = true; pr.corrida(Corrida.new(Bichos.LAGO, 4, "lago"))
			await seg(5.0); await foto("carrinho0")
			for i in 4: await seg(float(a[1]) if a.size() > 1 else 5.0); await foto("carrinho%d" % (i + 1))
		"ajustes":
			await jogar(estado("vila", "8:b", {})); pr.abrir_caderno(); await seg(0.6); pr.aberto._abrir(5); await seg(0.6); await foto("ajustes")
		"longa": # a fala mais comprida do jogo tem de caber na caixa
			await jogar(estado("vila", "8:b", {})); var maior := ""
			for n in Roteiro.cenas: maior = _maior(Roteiro.cenas[n], maior)
			pr.fala_.dizer(pr.m.quem("Dona Vinte e Cinco"), maior); await seg(9.0); await foto("longa")
		"mira":
			await jogar(estado("vila", "8:b", { "valor": "2", "sinais": ["+", "−"], "pode_igualar": true })); pr.m.batalhar(["resto@3"], {}); await seg(1.6)
			pr.luta.escolheu.emit({ "t": "operar", "sinal": "−" }); await seg(0.42); await foto("mira")
		"fala":
			await jogar(estado("casaVo", "9:b", { "bandeiras": { "acordou": 1 } })); pr.palco.eu.position += Vector2(0, 0); pr.m.e.dir = "c"
			tecla("confirmar"); await seg(1.6); await foto("fala")
			pr.fala_.escolher(pr.m.quem("Seu Sete"), "Você, que tem perna boa, não quer procurar no *pomar* para mim?", ["Procuro, sim", "Agora não"]); await seg(2.4); await foto("escolha")
		"chefe": # chefe [segundos]: a tira de papel com o nome, no começo de uma luta de chefe
			await jogar(estado("vila", "8:b", { "valor": "2", "sinais": ["+", "−"], "pode_igualar": true, "grupo": ["voce"], "bandeiras": { "acordou": 1, "somou": 1 } }))
			pr.m.batalhar(["oito"], { "chefe": 1 }); await seg(float(a[1]) if a.size() > 1 else 1.4); await foto("chefe")
		"efeitos": # efeitos [segundos depois do começo]: cada efeito de golpe (luta/efeitos.gd) em cima de um inimigo, uma foto por efeito
			await jogar(estado("vila", "8:b", { "valor": "2", "sinais": ["+", "−"], "grupo": ["voce"], "bandeiras": { "acordou": 1, "somou": 1 } }))
			pr.m.batalhar(["grude@14", "grude@21"], {}); await seg(1.4)
			var ls: Array = pr.luta.inim.values(); var eu_: Lugar = pr.luta.her.values()[0]; var tp := Color(pr.luta.p.tinta)
			for s in ["+", "−", "×", "÷", "√", "="]:
				Efeitos.golpe(pr.luta.arena, ls[0], s, Color(eu_.gente.cor), tp); Efeitos.dano(pr.luta.arena, eu_, tp)
				if ls.size() > 1 and s in ["+", "×", "√"]: Efeitos.cresceu(pr.luta.arena, ls[1], Color(ls[1].gente.cor), tp)
				elif ls.size() > 1: Efeitos.zerou(pr.luta.arena, ls[1], tp)
				await seg(float(a[1]) if a.size() > 1 else 0.22); await foto("efeito_" + str(["+", "−", "×", "÷", "√", "="].find(s))); await seg(0.8)
		"luta":
			var e := estado("vila", "8:b", { "valor": "2", "sinais": ["+", "−", "×", "÷"], "pode_igualar": true, "pode_conluio": true, "grupo": ["voce", "cinco"], "vestigios": { "3": 2, "1": 1 }, "itens": { "pao": 2 } })
			await jogar(e); pr.m.batalhar(["oito", "resto@3"], { "tutorial": "igual" }); await seg(2.2); await foto("luta1")
			pr.luta.linha_sinal.get_child(1).grab_focus(); await seg(0.5); await foto("luta2")
			pr.luta.escolheu.emit({ "t": "operar", "sinal": "−" }); await seg(0.3); pr.luta.escolheu.emit({ "t": "alvo", "uid": 1 }); await seg(0.55); await foto("luta3"); await seg(0.5); await foto("luta4"); await seg(1.2)
			await foto("luta5")
		"mao": # mao [frente]: a mão esquerda no mapa. Pelas costas, o selo ao lado do balão; de frente, o olho de quem está vendo
			var fr := a.size() > 1
			await jogar(estado("vila", "8:b" if fr else "8:c", { "virgulas": 12, "bandeiras": { "acordou": 1, "caderno": 1, "maoSolta": 1 } })); pr.m.e.dir = "c" if fr else "b"; await seg(1.0); await foto("mao_frente" if fr else "mao_costas")
		"acordar": # o primeiro quadro do jogo: você na cama, e o que a tela mostra antes de qualquer tecla
			pr.jogar(3); await seg(3.0); await foto("acordar1")
			for i in 12: if pr.m.ocupado: await tecla("confirmar"); await seg(0.5)
			await seg(1.0); await foto("acordar2"); await tecla("baixo"); await seg(0.25); await foto("acordar3"); await seg(1.0); await foto("acordar4")
		"viola": # viola [mapa]: o selo do estalo com ronda por perto, e o Cinco tocando com a plateia virada
			await jogar(estado(a[1] if a.size() > 1 else "desparelha", "7:b", { "virgulas": 12, "valor": "2", "grupo": ["voce", "cinco"], "bandeiras": { "acordou": 1, "caderno": 1, "maoSolta": 1, "somou": 1, "cincoEntrou": 1, "violaSolta": 1 } }))
			var bi: Array = pr.m.coisas.filter(func(c): return c.tipo == "bicho" and pr.m.ativa(c))
			print(">> bichos ", bi.size())
			if bi.size():
				for d in [Vector2i(0, 4), Vector2i(4, 0), Vector2i(-4, 0), Vector2i(0, -4), Vector2i(0, 3), Vector2i(3, 0)]:
					if pr.m.livre(Vector2i(bi[0].x, bi[0].y) + d, true): pr.m.e.x = bi[0].x + d.x; pr.m.e.y = bi[0].y + d.y; break
			else:
				var un = pr.m.coisa("Unzinho"); if un != null: pr.m.e.x = un.x; pr.m.e.y = un.y + 2
			pr.m.montar(); pr.mudou_mapa(); await seg(1.2); await foto("viola_selo")
			await pr.m.mao_esquerda(); await seg(1.6); await foto("viola_toca")
		"gelo": # gelo [clarao] [lanterna]: a sala de testes do gelo, limpa, na nevasca e na nevasca com a lanterna escura
			Mapas.ler(TesteGelo.SALA.replace("regiao vila", "regiao abaixo").replace("#b.----s#", "#..----s#").replace("#i.----.#", "#i.----b#"), "teste")
			if "clarao" in a: Mapas.todos.teste_gelo.clarao = true
			var e := estado("teste_gelo", "i", { "virgulas": 12, "bandeiras": { "acordou": 1 } })
			await jogar(e); pr.m.coisa("b").pausa = 99.0; if "clarao" in a: pr.m.coisa("b").escuro = "2"
			if "lanterna" in a: pr.m.e.itens.lanternaEscura = 1
			await seg(1.6); await foto("gelo" + ("_clarao" if "clarao" in a else "") + ("_lanterna" if "lanterna" in a else ""))
		"premio": # premio [subiu]: o aviso do fim da luta, com a experiência enchendo; com `subiu`, o aviso do nível novo junto
			var e := estado("vila", "8:b", { "virgulas": 12, "nivel": 3, "xp": 20, "bandeiras": { "acordou": 1, "mediu": 1 } }); await jogar(e)
			var sub := 1 if a.size() > 1 else 0; var ganho := 30 if sub else 14
			sub = pr.m.e.ganhar_xp(ganho); pr.efeito("premio", { "xp": ganho, "virgulas": 6, "vestigios": [N.de(3)], "esquivas": 2, "estilo": 2, "subiu": sub, "nivel": pr.m.e.nivel })
			await seg(0.4); await foto("premio0"); await seg(1.4); await foto("premio1")
		"painel": # o painel do mapa: quieto ao chegar, inteiro depois de parar, e um aviso de ganho
			await jogar(estado("vila", "8:b", { "vigilancia": 30, "virgulas": 12, "missoes": { "una": "procurar" }, "ordem_missoes": ["una"], "bandeiras": { "acordou": 1 } }))
			if a.size() > 1: pr.ajustes.painel = true; pr.aplicar_ajustes(false) # painel sempre: o ajuste de quem quer tudo à vista
			await seg(11.0); await foto("painel_quieto"); pr.painel._parado = 9.0; await seg(0.6); await foto("painel_inteiro")
			pr.m.e.virgulas += 5; pr.aviso("+5 vírgulas", Estilo.SOL); pr.aviso("Vestígio de 3", Estilo.FOCO); pr.aviso("Pão na chapa", Estilo.PAPEL, "Recupera 12 de integridade."); await seg(0.8); await foto("painel_ganho")
		"olho": # o olho da Régua no painel: de olho em você, e de olho fechado porque você virou outro número
			await jogar(estado("vila", "8:b", { "valor": "5", "vigilancia": 70, "virgulas": 12, "bandeiras": { "acordou": 1, "procurando": 1, "procurado:5": 1, "procurados": 1 } }))
			await seg(1.5); await foto("olho_sou")
			pr.m.e.bandeiras.erase("procurado:5"); pr.m.e.bandeiras["procurado:12"] = 2; pr.m.e.bandeiras["procurado:7"] = 3; pr.m.e.bandeiras.procurando = 2; await seg(1.0); await foto("olho_outro")
		"vezdeles": # vezdeles [bicho@v,bicho@v] [grupo]: a vez deles, com a caixa de esquiva aberta
			await jogar(estado("vila", "8:b", { "valor": "3", "sinais": ["+", "−"], "grupo": Array(a[2].split(",")) if a.size() > 2 else ["voce", "cinco"], "bandeiras": { "acordou": 1, "somou": 1 } }))
			pr.m.batalhar(Array((a[1] if a.size() > 1 else "oito,resto@5").split(",")), {}); await seg(1.2)
			for h in pr.luta.b.herois: h.agiu = true
			for i in pr.luta.b.inimigos: i.perde_vez = false; if i.intencao.t != "atacar": i.intencao = { "t": "atacar", "alvo": "voce" }
			pr.luta.escolheu.emit({ "t": "passar" }); await seg(1.75); await foto("vez0"); await seg(0.95); await foto("vez1"); await seg(6.0); await foto("vez2")
		"narra": # o narrador, a voz de dentro e uma escolha de quatro
			await jogar(estado("vila", "8:b", { "valor": "2", "bandeiras": { "acordou": 1, "somou": 1 } }))
			pr.fala_.dizer(null, "A ponte só abre para pares. Você nunca tinha reparado, porque nunca tinha precisado."); await seg(2.6); await foto("narra"); pr.fala_.confirmou.emit(); await seg(0.3)
			pr.fala_.dizer(Gente.HEROIS.una.merged({ "dentro": true }), "Filhos da puta. *Corre.*"); await seg(1.6); await foto("dentro"); pr.fala_.confirmou.emit(); await seg(0.3)
			pr.fala_.escolher(pr.m.quem("Seu Sete"), "E então?", ["Procuro, sim", "Agora não", "Quanto o senhor paga?", "O que o senhor fazia no pomar?"]); await seg(1.6); await foto("escolha4")
		"primeira": # a primeira luta do jogo: a mesa só com o que já foi ensinado
			await jogar(estado("vila", "8:b", { "valor": "1", "sinais": ["−"] })); pr.m.batalhar(["resto@3"], { "tutorial": "menos" }); await seg(2.2); await foto("primeira")
		"cheia": # a luta mais cheia que o jogo consegue montar: quatro contra quatro, bolso gordo
			var e := estado("vila", "8:b", { "valor": "8", "nivel": 9, "sinais": ["+", "−", "×", "÷"], "pode_igualar": true, "pode_conluio": true, "grupo": ["voce", "cinco", "meia", "treze"], "vestigios": { "3": 2, "1": 1, "7": 1, "11": 3, "2": 1, "34": 1 }, "itens": { "pao": 2, "cafe": 1, "rapadura": 3, "boaIdeia": 1 }, "bandeiras": { "acordou": 1, "somou": 1 } })
			await jogar(e); pr.m.batalhar(Array((a[1] if a.size() > 1 else "oito,resto@3,resto@12,resto@27").split(",")), {}); await seg(2.2); await foto("cheia1")
			pr.luta.linha_sinal.get_child(1).grab_focus(); await seg(0.4); await foto("cheia2")
			pr.luta.gaveta = "parceiro"; pr.luta._encher(); pr.luta._focar_aba("meia"); await seg(0.4); await foto("cheia_conluio"); pr.luta.gaveta = ""; pr.luta._encher(); await seg(0.2) # a gaveta do conluio aberta, com três colegas
			pr.luta.escolheu.emit({ "t": "operar", "sinal": "−" }); await seg(0.4); await foto("cheia3")
		"fundo": # fundo <mapa> <marca> <bicho,bicho…> [grupo]: a luta naquele lugar
			await jogar(estado(a[1], a[2], { "valor": "8", "sinais": ["+", "−", "×", "÷"], "pode_igualar": true, "grupo": Array(a[4].split(",")) if a.size() > 4 else ["voce", "cinco", "meia"], "bandeiras": { "acordou": 1 } }))
			pr.m.batalhar(a[3].split(","), {}); await seg(2.4); await foto("fundo_" + a[1])
		"cartoes":
			await jogar(estado("vila", "8:b", { "valor": "2" }))
			Cartoes.aprendeu(pr, "="); await seg(1.1); await foto("aprendeu"); await tecla("confirmar"); await seg(0.3)
			Cartoes.mudou(pr, { "antes": N.de(1), "depois": N.de(2), "entrou": ["primos", "pares"], "saiu": ["impares"] }); await seg(2.2); await foto("mudou"); await tecla("confirmar"); await seg(0.3)
			Cartoes.memoria(pr, "recado"); await seg(0.9); await foto("memoria"); await tecla("confirmar"); await seg(0.3)
			Cartoes.soma(pr); await seg(3.2); await foto("soma1"); await seg(3.9); await foto("soma2")
		"menus":
			var e := estado("vila", "8:b", { "valor": "2", "sinais": ["+", "−"], "pode_igualar": true, "grupo": ["voce", "cinco"], "vestigios": { "3": 2, "1": 1, "8": 1 }, "itens": { "pao": 2, "caderno": 1 }, "virgulas": 34, "codice": { "resto": 3, "oito": 1 }, "memorias": ["altura", "recado", "pomar"], "valores": ["1", "2"], "missoes": { "una": "sinais", "fila": "feita", "cartazes": "feita", "meia": "par", "quarenta": "achar" }, "ordem_missoes": ["una", "fila", "cartazes", "meia", "quarenta"], "nivel": int(a[1]) if a.size() > 1 else 3, "xp": 17 }) # menus [nível]: com nível 9 a tinta vai a 12, o pior caso do alto do Grupo
			e.vida.cinco = 6
			if a.size() > 1: e.sinais = ["+", "−", "×", "÷"]
			await jogar(e); pr.abrir_caderno(); await seg(0.5); await foto("cad0")
			for i in [1, 2, 3, 4, 5]: pr.aberto.botoes[i].grab_focus(); await seg(0.3); await foto("cad%d" % i)
			pr.aberto.fechou.emit(); await seg(0.2); pr.mesa(); await seg(0.5); await foto("mesa"); pr.aberto.fechou.emit(); await seg(0.2)
			pr.loja({ "nome": "Um da Padaria", "vende": "pao,cafe" }); await seg(0.5); await foto("loja"); pr.aberto.fechou.emit(); await seg(0.2)
			pr.loja({ "nome": "Armazém do Dezessete", "vende": "pao,rapadura,cafe,documento,cachecol,colete,alianca,v7" }); await seg(0.5); await foto("loja_grande")
		"vagas": # o título com cadernos já escritos
			var criei := [] # nunca escreve por cima de um caderno de verdade
			for i in [1, 2]:
				if FileAccess.file_exists(Estado.caminho(i)): continue
				estado("vila", "8:b", { "valor": ["8", "2"][i - 1], "tempo": [8300.0, 640.0][i - 1] }).salvar(i); criei.append(i)
			pr.mostrar_titulo(); await seg(0.8); await foto("titulo2"); pr.titulo_.vagas(false); await seg(0.8); await foto("vagas")
			for i in criei: DirAccess.remove_absolute(ProjectSettings.globalize_path(Estado.caminho(i)))
	quit()

func _maior(b: Array, m: String) -> String:
	for x in b:
		if x.t == "se": for r in x.ramos: m = _maior(r[1], m)
		if x.t in ["escolha", "rodizio"]: for o in x.opcoes: m = _maior(o.bloco, m)
		if x.t == "fala" and x.texto.length() > m.length(): m = x.texto
	return m

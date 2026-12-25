extends "res://testes/telas.gd"
## Fotos da progressão: tela telas_progressao -- batente | mania | fiado | vestir | presente | padaria | caderno | dupla | correio | sono | carta   (salvam em /tmp/f_*.png)
func _ir() -> void:
	pr = load("res://cena/principal.tscn").instantiate(); root.add_child(pr); await seg(0.6)
	var caso: String = OS.get_cmdline_user_args()[0]
	var op := { "valor": "7", "nivel": 9, "grupo": ["voce", "cinco", "meia", "treze"], "sinais": ["+", "−", "×", "÷"], "pode_igualar": true, "riscos": { "voce": 2, "cinco": 3, "treze": 1 }, "bandeiras": { "acordou": 1, "somou": 1, "unaVoz": 1, "mediu": 1, "mediuJunto": 1 } }
	match caso:
		"batente":
			await jogar(estado("casaVo", "9:b", op)); Batente.noite(pr.m, "no batente da cozinha da Vó"); await seg(2.2); await foto("batente1")
			pr.fala_.ops.get_child(0).pressed.emit(); await seg(2.0); await foto("batente2")
			for i in 6: await tecla("confirmar"); await seg(0.25)
			await seg(0.6); await foto("batente3")
		"mania":
			op.habitos = { "respiro": 7 }; await jogar(estado("vila", "8:b", op)); pr.m.batalhar(["capanga", "resto@3"], {}); await seg(2.2)
			pr.luta.escolheu.emit({ "t": "respirar" }); await seg(0.8); await foto("mania"); await seg(1.0); await foto("mania_fala"); await seg(2.4); await foto("mania2")
		"fiado":
			op.virgulas = 9; op.valor = "2"; await jogar(estado("alfaiate", "A:b", op)); var c = pr.m.coisas.filter(func(x): return x.tipo == "loja")[0]
			pr.m.rodar(func(): await pr.loja(c)); await seg(0.8); await foto("fiado1"); await tecla("confirmar"); await seg(1.5); await foto("fiado2")
			for i in 20: if pr.fala_.ops.get_child_count() == 0 or not pr.fala_.ops.is_visible_in_tree(): await tecla("confirmar"); await seg(0.3)
			await foto("fiado3"); await tecla("confirmar"); await seg(1.0); await tecla("confirmar"); await seg(1.6); await tecla("confirmar"); await seg(0.8); await foto("fiado4")
			await tecla("voltar"); await seg(0.7); await foto("fiado5")
		"vestir": # cada adereço em cada pessoa, no tamanho do mapa e da fala
			root.remove_child(pr)
			var f := ColorRect.new(); f.color = Color("#ffe9c2"); f.size = Vector2(1280, 720); root.add_child(f)
			var es := Estado.new(); es.valor = "2"; var ids := Itens.TODOS.keys().filter(func(i): return Vestir.e_adereco(i)); var gente := ["voce", "cinco", "meia", "treze", "menosQuatro"]
			for x in ids.size():
				es.itens = { ids[x]: 1 }; es.retalhos = 12; es.zerados = 30
				for y in gente.size():
					es.vestidos = { ids[x]: gente[y] }
					var g := Pessoa.criar(Vestir.heroi(es, gente[y]).merged({ "valor": es.valor_de(gente[y]) }, true), Paletas.TODAS.vila, 96); g.position = Vector2(50 + x * 97, 130 + y * 140); f.add_child(g)
			await seg(0.4); await foto("vestir")
		"presente":
			op.itens = { "cachecol": 1, "luvaAvulsa": 1, "paleto": 1, "colcha": 1 }; op.retalhos = 7; op.vestidos = { "colcha": "treze", "cachecol": "voce", "luvaAvulsa": "cinco", "paleto": "meia" }; await jogar(estado("alfaiate", "A:b", op)); pr.m.comando("item", ["gorro"], {}); await seg(2.0); await foto("presente1")
			pr.fala_.ops.get_child(3).pressed.emit(); await seg(1.4); await foto("presente2"); await tecla("confirmar"); await seg(0.3); await tecla("confirmar"); await seg(0.6)
			pr.abrir_caderno(); await seg(0.5); pr.aberto._abrir(1); await seg(0.3); await foto("presente3")
		"carta":
			op.bandeiras.vale = 1; await jogar(estado("pensao", "c:b", op)); pr.m.rodar(func(): await Receitas.noite(pr.m)); await seg(2.5); await tecla("confirmar"); await seg(0.2); await tecla("confirmar"); await seg(4.0); await foto("carta")
			for i in 14: await tecla("confirmar"); await seg(0.25)
			await seg(0.5); await foto("carta2")
		"sono": await jogar(estado("pensao", "c:b", op)); await seg(2.6); await foto("sono")
		"correio":
			op.virgulas = 200; await jogar(estado("desparelha", "7:b", op)); pr.m.e.x = 16; pr.m.e.y = 24; pr.m.montar(); pr.mudou_mapa(); await seg(1.0); await foto("correio1")
			pr.m.rodar(func(): await Receitas.caixa(pr.m)); await seg(2.0); await foto("correio2")
		"dupla":
			for d in ["cinco_treze", "meia_treze"]: op.bandeiras["dupla:" + d] = 1
			op.pode_conluio = true; await jogar(estado("vila", "8:b", op)); pr.m.batalhar(["capanga@96", "resto@30"], {}); await seg(2.2)
			pr.luta._animar(pr.luta.b.agir({ "heroi": "cinco", "parceiro": "treze", "interno": "+", "sinal": "−", "alvo": 1 }).eventos); await seg(0.35); await foto("dupla")
		"padaria": await jogar(estado("padaria", "k:b", { "bandeiras": { "acordou": 1 } })); await seg(0.8); await foto("padaria")
		"caderno":
			op.bandeiras.receitas = 6; op.manias = ["respiro", "dueto"]; for d in Duplas.NOMES: op.bandeiras["dupla:" + d] = 2 if d.contains("cinco") else 1
			await jogar(estado("casaVo", "9:b", op)); pr.abrir_caderno(); await seg(0.6); await foto("caderno_grupo"); pr.aberto.botoes[6].grab_focus(); await seg(0.4); await foto("caderno_costumes"); pr.aberto.rolagem.scroll_vertical = 9999; await seg(0.2); await foto("caderno_manias")
	quit()

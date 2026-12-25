extends "res://testes/telas.gd"
## Fotos da progressão: tela telas_progressao -- batente | caderno   (salvam em /tmp/f_*.png)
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
			pr.luta.escolheu.emit({ "t": "respirar" }); await seg(0.8); await foto("mania"); await seg(3.4); await foto("mania2")
		"caderno":
			op.manias = ["respiro", "dueto"]
			await jogar(estado("casaVo", "9:b", op)); pr.abrir_caderno(); await seg(0.6); await foto("caderno_grupo"); pr.aberto.rolagem.scroll_vertical = 9999; await seg(0.2); await foto("caderno_manias")
	quit()

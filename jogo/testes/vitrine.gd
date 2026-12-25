extends SceneTree
## Mostra desenhos soltos: xvfb-run godot --path jogo -s testes/vitrine.gd → /tmp/vitrine.png
func _init() -> void: _ir.call_deferred()
func _ir() -> void:
	root.size = Vector2i(1280, 720)
	var p: Dictionary = Paletas.TODAS.vila
	RenderingServer.set_default_clear_color(Color(p.chao))
	var no := Node2D.new(); root.add_child(no)
	var x := 60.0
	for q in [["1", "cor1", "lenco"], ["2", "cor1", "lenco"], ["12", "cor1", "lenco"], ["1", "cor2", "laco"], ["9", "cor2", "coque"], ["8", "regua", "quepe"], ["7", "cor3", "bigode"], ["5", "cor2", "chapeu violao"], ["1", "cor1", "avental"], ["1", "cor2", "mochila"], ["97", "cor3", "coroa"], ["-4", "cor1", "gravata"], ["1/2", "cor2", "flor"], ["√2", "cor3", "bandana"], ["100", "cor1", ""]]:
		var g := Pessoa.criar({ "valor": q[0], "cor": q[1], "veste": q[2] }, p, 90); g.position = Vector2(x, 130); no.add_child(g); x += 82
	x = 60
	for q in ["0", "3", "4", "6", "π", "e", "∞", "i"]:
		var g := Pessoa.criar({ "valor": q, "cor": "cor3" }, p, 90); g.position = Vector2(x, 260); g.humor = ["", "bravo", "triste", "dorme"][int(x) % 4]; no.add_child(g); x += 90
	for q in [1, 3, 13]:
		var g := Pessoa.criar({ "valor": q, "visual": "resto" }, p, 90); g.position = Vector2(x + 30, 260); no.add_child(g); x += 90
	x = 60
	for v in 6:
		var s := Sprite2D.new(); s.texture = Arte.arvore(v, p.arvores[v % 3], p.tinta); s.centered = false; s.offset = Vector2(-46, -104) * 2; s.scale = Vector2.ONE / 2; s.position = Vector2(x, 400); no.add_child(s); x += 80
	for o in ["pedra", "placa", "cartaz", "cartazRasgado", "poco", "vestigio", "memoria", "tracinho", "portao"]: x = _obj(no, p, o, x, 400)
	x = 60
	for o in ["cama", "poltrona", "escrivaninha", "batente", "mesa", "fogao", "lousa", "carteira", "armario", "mesaConta", "mesaQuebrada", "cerca"]: x = _obj(no, p, o, x + 10, 510)
	var c := Arte.casa(5, 4, p.cor1, p, 2, false); var s := Sprite2D.new(); s.texture = c.tex; s.centered = false; s.scale = Vector2.ONE / 2; s.position = Vector2(20, 712) + c.pe; no.add_child(s)
	x = 420
	for k in ["+", "−", "×", "÷", "=", "^", "√", "conluio"]:
		var z := Sprite2D.new(); z.texture = Arte.sinal(k, p.cor1, p.tinta); z.scale = Vector2.ONE / 4; z.position = Vector2(x, 620); no.add_child(z); x += 90
	for i in 6: await process_frame
	root.get_texture().get_image().save_png("/tmp/vitrine.png"); quit()
func _obj(no: Node, p: Dictionary, o: String, x: float, y: float) -> float:
	var d := Arte.objeto(o, p); var s := Sprite2D.new(); s.texture = d.tex; s.centered = false; s.scale = Vector2.ONE / 2; s.position = Vector2(x, y) + d.pe; no.add_child(s); return x + 88

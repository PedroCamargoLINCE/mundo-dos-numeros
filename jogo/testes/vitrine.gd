extends SceneTree
## Mostra desenhos soltos: tela vitrine <paleta> [pessoas|objetos] [nome,nome… ou valor:roupa+roupa:cor]   → /tmp/f_vitrine.png
func _init() -> void: _ir.call_deferred()
func _ir() -> void:
	root.size = Vector2i(1280, 720)
	var a := OS.get_cmdline_user_args(); var p: Dictionary = Paletas.TODAS[a[0]]
	RenderingServer.set_default_clear_color(Color(p.chao))
	var no := Node2D.new(); root.add_child(no)
	if a.size() > 1 and a[1] == "fundo": # tela vitrine <paleta> fundo <região> [dentro]: o fundo de luta, com o chão por baixo
		RenderingServer.set_default_clear_color(Color(p.cor3))
		var f := Cenario.new(); f.p = p; f.regiao = a[2]; f.dentro = a.size() > 3; f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.add_child(f)
		var ch := ColorRect.new(); ch.color = Color(p.chao); ch.position = Vector2(0, 720 - Cenario.RODAPE); ch.size = Vector2(1280, Cenario.RODAPE); root.add_child(ch)
		for i in 6: await process_frame
		root.get_texture().get_image().save_png("/tmp/f_vitrine.png"); quit(); return
	var o := Vector2(90, 170); var gente: bool = a.size() < 2 or a[1] == "pessoas"
	var nomes: Array = Array(a[2].split(",")) if a.size() > 2 else Gente.PESSOAS.keys().slice(-24)
	for n in nomes:
		if gente and n.contains(":"): var g := Pessoa.criar({ "valor": n.get_slice(":", 0), "cor": n.get_slice(":", 2) if n.get_slice_count(":") > 2 else "cor1", "veste": n.get_slice(":", 1).replace("+", " ") }, p, 120); g.position = o; no.add_child(g) # valor:roupa+roupa[:cor]
		elif gente: var g := Pessoa.criar(Gente.PESSOAS[n] if Gente.PESSOAS.has(n) else Bichos.TODOS[n], p, 120); g.position = o; no.add_child(g)
		else: var d := Arte.objeto(n, p); var s := Sprite2D.new(); s.texture = d.tex; s.centered = false; s.scale = Vector2.ONE * 0.7; s.position = o + d.pe * 1.4; no.add_child(s)
		var l := Estilo.rotulo(n, 13, Color(p.tinta)); l.position = o + Vector2(-60, 12); no.add_child(l)
		o.x += 158 if gente else 176
		if o.x > 1230: o = Vector2(90, o.y + 190)
	for i in 6: await process_frame
	root.get_texture().get_image().save_png("/tmp/f_vitrine.png"); quit()

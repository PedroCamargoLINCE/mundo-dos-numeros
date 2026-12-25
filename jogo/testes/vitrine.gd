extends SceneTree
## Mostra desenhos soltos: tela vitrine <paleta> [pessoas|objetos] [nome,nome…]   → /tmp/f_vitrine.png
func _init() -> void: _ir.call_deferred()
func _ir() -> void:
	root.size = Vector2i(1280, 720)
	var a := OS.get_cmdline_user_args(); var p: Dictionary = Paletas.TODAS[a[0]]
	RenderingServer.set_default_clear_color(Color(p.chao))
	var no := Node2D.new(); root.add_child(no)
	var o := Vector2(90, 170); var gente: bool = a.size() < 2 or a[1] == "pessoas"
	var nomes: Array = Array(a[2].split(",")) if a.size() > 2 else Gente.PESSOAS.keys().slice(-24)
	for n in nomes:
		if gente: var g := Pessoa.criar(Gente.PESSOAS[n] if Gente.PESSOAS.has(n) else Bichos.TODOS[n], p, 120); g.position = o; no.add_child(g)
		else: var d := Arte.objeto(n, p); var s := Sprite2D.new(); s.texture = d.tex; s.centered = false; s.scale = Vector2.ONE * 0.7; s.position = o + d.pe * 1.4; no.add_child(s)
		var l := Estilo.rotulo(n, 13, Color(p.tinta)); l.position = o + Vector2(-60, 12); no.add_child(l)
		o.x += 158 if gente else 176
		if o.x > 1230: o = Vector2(90, o.y + 190)
	for i in 6: await process_frame
	root.get_texture().get_image().save_png("/tmp/f_vitrine.png"); quit()

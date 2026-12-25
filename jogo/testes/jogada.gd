extends SceneTree
## Joga a história inteira pela tela de verdade, sem ninguém tocar. Uso: godot --headless --fixed-fps 60 --path . -s testes/jogada.gd [-- pasta]
func _init() -> void: _ir.call_deferred()
func _ir() -> void:
	seed(5)
	var pr: Principal = load("res://cena/principal.tscn").instantiate(); root.add_child(pr)
	await process_frame
	var r := Maos.new(pr)
	if OS.get_cmdline_user_args().size(): r.guardar = OS.get_cmdline_user_args()[0]
	await Percurso.prologo(r)
	if r.falhas.is_empty(): await Percurso.desparelha(r)
	for f in r.falhas: print("FALHA ", f)
	print(">> %s: %s, %s, %d min de jogo, memórias %s, missões %s" % ["TUDO CERTO" if r.falhas.is_empty() else "PAROU", r.m.e.mapa, r.m.e.valor, r.quadros / 3600, r.m.e.memorias, r.m.e.missoes])
	quit(1 if r.falhas.size() else 0)

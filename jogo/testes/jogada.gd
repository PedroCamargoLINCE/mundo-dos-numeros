extends SceneTree
## Joga pela tela de verdade, sem ninguém tocar. O que vem antes do trecho pedido é feito às pressas pelo Robo.
## Uso: godot --headless --fixed-fps 60 --path . -s testes/jogada.gd [-- trecho [pasta [desvia]]]   (trechos: ver Percurso.TRECHOS)
func _init() -> void: _ir.call_deferred()
func _ir() -> void:
	seed(5); SomSeguro.ligar(self)
	var a := OS.get_cmdline_user_args()
	var trecho: String = a[0] if a.size() else Percurso.TRECHOS[0]
	var pr: Principal = load("res://cena/principal.tscn").instantiate(); root.add_child(pr)
	await process_frame
	var r := Maos.new(pr)
	if a.size() > 1: r.guardar = a[1]
	r.desvia = a.size() > 2
	var ate := Percurso.TRECHOS.find(trecho)
	if ate:
		var antes := Robo.new(5)
		for t in ate: await Percurso.trecho(antes, Percurso.TRECHOS[t])
		await pr.jogar(3, antes.m.e)
	await Percurso.trecho(r, trecho)
	for f in r.falhas: print("FALHA ", f)
	print(">> %s: %s, %s, %d min de jogo, nível %d, memórias %s, missões %s" % ["TUDO CERTO" if r.falhas.is_empty() else "PAROU", r.m.e.mapa, r.m.e.valor, r.quadros / 3600, r.m.e.nivel, r.m.e.memorias, r.m.e.missoes])
	SomSeguro.soltar(self); quit(1 if r.falhas.size() else 0)

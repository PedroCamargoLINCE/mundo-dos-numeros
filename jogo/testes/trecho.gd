extends SceneTree
## Só o robô, sem tela, num trecho da história: diz onde parou, as lutas e, com "diario", tudo que foi dito.
## Uso: godot --headless --path . -s testes/trecho.gd -- <trecho,trecho…> [estado.json] [semente] [diario]
## Sem o estado, joga antes tudo que vem antes. No fim guarda o estado em /tmp/r_<trecho>.json.
func _init() -> void: _ir.call_deferred()
func _ir() -> void:
	Roteiro.carregar(); Mapas.carregar()
	var a := OS.get_cmdline_user_args(); var quais := a[0].split(","); var sem := 1
	for x in a: if x.is_valid_int(): sem = int(x)
	var r: Robo
	if a.size() > 1 and a[1].ends_with(".json"):
		r = Robo.new(sem, Estado.de_dados(JSON.parse_string(FileAccess.get_file_as_string(a[1])).estado)); r.m.montar()
	else:
		r = Robo.new(sem)
		for t in Percurso.TRECHOS.find(quais[0]): await Percurso.trecho(r, Percurso.TRECHOS[t])
		r.lutas = []
	for q in quais:
		var d := r.diario.size()
		await Percurso.trecho(r, q)
		if "diario" in a: print("\n".join(r.diario.slice(d)))
		FileAccess.open("/tmp/r_%s.json" % q, FileAccess.WRITE).store_string(JSON.stringify({ "estado": r.m.e.para_dados() }))
	for f in r.falhas: print("FALHA ", f)
	for l in r.lutas: print("  %s: %s em %d rodadas %s" % [l.nome, l.fim, l.rodadas, l.vida])
	print(">> %s em %s, valor %s, nível %d, %d vírgulas, grupo %s, missões %s, memórias %s" % ["CERTO" if r.falhas.is_empty() else "PAROU", r.m.e.mapa, r.m.e.valor, r.m.e.nivel, r.m.e.virgulas, r.m.e.grupo, r.m.e.missoes, r.m.e.memorias])
	quit(1 if r.falhas.size() else 0)

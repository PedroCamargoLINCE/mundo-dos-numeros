extends SceneTree
## Mede a fuga de cama com três motoristas: o piloto, um distraído e um que não mexe em nada.
## godot --headless --path . -s testes/fuga.gd
func _init() -> void:
	Bichos; print("motorista     tempo  batidas  trocas  caixas  (média de 30)")
	for quem in ["atento", "distraído", "parado"]:
		var s := [0.0, 0.0, 0.0, 0.0]
		for n in 30:
			var c := Corrida.new(Bichos.FUGA, n + 1); var q := 0; var m := Vector2.ZERO
			while c.fim == "" and c.tempo < 400:
				q += 1
				if quem == "atento": m = c.piloto()
				elif quem == "distraído" and q % 26 == 0: m = c.piloto() if c.dado.randf() < 0.8 else Vector2(0, c.dado.randi_range(-1, 1))
				c.passo(1 / 60.0, m)
			for i in 4: s[i] += [c.tempo, c.conta.batidas, c.conta.trocas, c.conta.caixas][i] / 30.0
		print("  %-10s %6.1f %7.1f %7.1f %7.1f" % [quem, s[0], s[1], s[2], s[3]])
	quit()

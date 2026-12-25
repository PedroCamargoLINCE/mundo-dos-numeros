extends SceneTree
## Carrega todo script do jogo, um por um. Erro de escrita ou marcador de conflito em qualquer arquivo aparece aqui,
## mesmo nos que os outros testes não abrem (a tela de luta, por exemplo).
## godot --headless --path . -s testes/compila.gd
func _init() -> void:
	var ruins := 0; var n := 0
	for f in _scripts("res://"):
		n += 1
		var t := FileAccess.get_file_as_string(f)
		if t.contains("\n<<<<<<< ") or t.contains("\n>>>>>>> "): printerr("FALHOU  marcador de conflito em ", f); ruins += 1; continue
		var s = load(f)
		if s == null or not (s as GDScript).can_instantiate(): printerr("FALHOU  não compila: ", f); ruins += 1
	print("%d scripts, %d com problema" % [n, ruins])
	quit(1 if ruins else 0)

func _scripts(pasta: String) -> Array:
	var r := []
	for d in DirAccess.get_directories_at(pasta): if not d.begins_with("."): r.append_array(_scripts(pasta.path_join(d)))
	for f in DirAccess.get_files_at(pasta): if f.ends_with(".gd"): r.append(pasta.path_join(f))
	return r

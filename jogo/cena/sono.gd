class_name Sono
extends Node2D
## Três letras Z subindo de uma cama, quando dormir ali vai trazer alguma coisa (nucleo/noite.gd). Some depois da noite.
var m: Mundo; var cor: Color; var tinta: Color; var t := 0.0; var forca := 0.0; var tem := false; var olha := 0.0

func _ready() -> void: t = randf() * 9 # cada cama no seu tempo

func _process(d: float) -> void:
	olha -= d
	if olha <= 0: olha = 0.5; tem = Noite.espera(m)
	if not tem and forca == 0: return
	t += d; forca = move_toward(forca, 1.0 if tem else 0.0, d * 2); queue_redraw()

func _draw() -> void:
	var f: Font = Estilo.titulo()
	for k in 3:
		var x := fmod(t * 0.35 + k / 3.0, 1.0); var tam := int(15 + x * 17); var claro := forca * sin(x * PI)
		var onde := Vector2(14 + sin(t * 1.6 + k * 2.1) * 6 + x * 16, -62 - x * 62)
		draw_string_outline(f, onde, "Z", HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 9, Color(tinta, claro)); draw_string(f, onde, "Z", HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(cor, claro))

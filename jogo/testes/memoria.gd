extends SceneTree
## Sessão longa: passa por todos os lugares do jogo duas vezes. A segunda volta não pode custar memória, e os desenhos guardados têm um teto.
## Uso: FPS=60 gd memoria
const TETO := 400.0 ## MB de desenhos com o jogo inteiro visitado. Em 25/12/2026 eram 304
const FOLGA := 8.0 ## MB que a segunda volta pode variar
var erros := 0
func _init() -> void: _ir.call_deferred()
func q(n: int) -> void: for i in n: await process_frame
func e(ok: bool, texto: String) -> void: if not ok: erros += 1; print("FALHOU  ", texto)

func _ir() -> void:
	seed(5); SomSeguro.ligar(self)
	var pr: Principal = load("res://cena/principal.tscn").instantiate(); root.add_child(pr); await q(2)
	var r := Robo.new(5)
	for t in Percurso.TRECHOS: await Percurso.trecho(r, t)
	await pr.jogar(3, r.m.e)
	var a := await _volta(pr); var b := await _volta(pr)
	var d := _desenhos(); var tudo := 0.0
	for k in d: tudo += d[k]
	print("memória: %.0f MB na primeira volta, %.0f na segunda | nós %d e %d | desenhos %.0f MB %s" % [a.mb, b.mb, a.nos, b.nos, tudo, d])
	e(b.mb - a.mb < FOLGA, "a segunda volta gastou %.1f MB a mais: alguma coisa fica na memória a cada lugar" % (b.mb - a.mb))
	e(b.nos <= a.nos + 5 and b.soltos <= a.soltos, "sobraram nós: %d e %d, soltos %d e %d" % [a.nos, b.nos, a.soltos, b.soltos])
	e(tudo < TETO, "os desenhos guardados passaram de %d MB. Arte.svg tem `justo` para guardar só a parte pintada" % TETO)
	print("memória: %s" % ("TUDO CERTO" if erros == 0 else "%d erradas" % erros))
	SomSeguro.soltar(self); quit(1 if erros else 0)

func _volta(pr: Principal) -> Dictionary:
	for id in Mapas.todos: await _ir_para(pr, id)
	await _ir_para(pr, "vila")
	while not Som.maestro._vem.is_empty() or not Som.maestro._soltos.is_empty(): OS.delay_msec(2); await process_frame # a leitura é de verdade, os quadros do teste não
	await q(400)
	return { "mb": OS.get_static_memory_usage() / 1048576.0, "nos": Performance.get_monitor(Performance.OBJECT_NODE_COUNT), "soltos": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) }
func _ir_para(pr: Principal, id: String) -> void: pr.m.e.mapa = id; pr.m.montar(); pr.mudou_mapa(); await q(6)

## Quantos MB cada tipo de desenho ocupa.
func _desenhos() -> Dictionary:
	var d := {}
	for k in Arte._tex:
		var t: Texture2D = Arte._tex[k].atlas if Arte._tex[k] is AtlasTexture else Arte._tex[k]
		var tipo := str(k).get_slice(" ", 0); d[tipo] = snappedf(d.get(tipo, 0.0) + t.get_width() * t.get_height() * 4 / 1048576.0, 0.1)
	return d

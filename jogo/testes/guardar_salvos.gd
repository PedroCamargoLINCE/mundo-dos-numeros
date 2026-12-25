extends SceneTree
## Joga com o robô desta versão e guarda, uma linha por vez, o que o jogo gravaria: a primeira gravação em cada mapa e o fim de cada trecho.
## Rode ao lançar uma versão, e guarde o arquivo em testes/salvos/. O antigos.gd confere que ele continua abrindo para sempre.
## Uso: godot --headless --path . -s testes/guardar_salvos.gd -- <arquivo.jsonl>

class Escriba extends "res://testes/robo.gd":
	var arquivo: FileAccess
	var trecho := ""
	var vistos := {}
	func salvar() -> void:
		if not vistos.has(m.e.mapa): vistos[m.e.mapa] = 1; anotar(false)
	func anotar(fim: bool) -> void: arquivo.store_line(JSON.stringify({ "trecho": trecho, "fim": fim, "estado": m.e.para_dados() }))

func _init() -> void: _ir.call_deferred()
func _ir() -> void:
	Roteiro.carregar(); Mapas.carregar()
	var P = load("res://testes/percurso.gd"); var r := Escriba.new(3)
	r.arquivo = FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	var ts: Array = P.get_script_constant_map().get("TRECHOS", ["prologo"]) # a 0.1.0 só tinha o prólogo
	for t in ts:
		r.trecho = t
		if ts.size() > 1: await P.trecho(r, t)
		else: await P.prologo(r)
		r.anotar(true)
	for f in r.falhas: print("FALHA ", f)
	r.arquivo.close(); quit(1 if r.falhas.size() else 0)

class_name Fontes
extends Node2D
## As coisas do mapa que têm som: a fogueira, a goteira, a máquina. Cada tipo toca uma vez só, no exemplar mais perto de você.
const COISAS := { "fogueira": "fogueira", "fogao": "fogao", "goteira": "goteira", "poco": "poco", "derivada": "derivada", "abajur": "abajur", "balanco": "balanco" }
const CASAS := { "~": "agua", "^": "folhas" }
const ALCANCE := { "derivada": 620.0, "agua": 330.0, "poco": 260.0, "fogao": 200.0, "abajur": 130.0 } ## até onde se ouve; o resto é 290
var palco: Palco
var fixas := {} ## som → [lugares], do desenho do mapa
var tocam := {} ## som → tocador
var _conta := 0.0

func _init(q: Palco) -> void:
	palco = q; var g: Array = q.m.mapa().grade
	for y in g.size(): for x in g[y].length():
		var s: String = CASAS.get(q.m.chao(Vector2i(x, y)), "")
		if s != "": fixas.get_or_add(s, []).append(Palco.pe(x, y))

func lugares() -> Dictionary:
	var r := fixas.duplicate(true)
	for c in palco.m.coisas:
		if not palco.m.ativa(c): continue
		var s: String = COISAS.get(c.get("visual", c.tipo), "")
		if s != "": r.get_or_add(s, []).append(Palco.pe(c.x, c.y))
	return r

func _process(d: float) -> void:
	if palco.eu == null or palco.m == null: return
	_conta -= d
	if _conta <= 0.0: _conta = 0.25; _achar()
	for s in tocam:
		var t: AudioStreamPlayer2D = tocam[s]; var quer: float = t.get_meta("vol") if palco.visible else 0.0
		t.set_meta("agora", move_toward(t.get_meta("agora"), quer, d * 2.5)); t.volume_db = Som.db(Som.volume_efeitos) + linear_to_db(maxf(t.get_meta("agora"), 0.001))

func _achar() -> void:
	var todos := lugares()
	for s in todos:
		var perto: Vector2 = todos[s][0]
		for l in todos[s]: if l.distance_squared_to(palco.eu.position) < perto.distance_squared_to(palco.eu.position): perto = l
		var v := pow(clampf(1.0 - perto.distance_to(palco.eu.position) / ALCANCE.get(s, 290.0), 0.0, 1.0), 1.5)
		if not tocam.has(s):
			var arq := "res://som/f_%s.ogg" % s
			if v <= 0.0 or not ResourceLoader.exists(arq): continue
			var t := AudioStreamPlayer2D.new(); var som: AudioStreamOggVorbis = load(arq); som.loop = true; t.stream = som; t.bus = "Efeitos"; t.attenuation = 0.0001; t.max_distance = 4000.0; t.set_meta("agora", 0.0); t.volume_db = -60.0
			add_child(t); t.play(randf() * som.get_length() * 0.9); tocam[s] = t
		tocam[s].position = perto; tocam[s].set_meta("vol", v)
	for s in tocam: if not todos.has(s): tocam[s].set_meta("vol", 0.0)

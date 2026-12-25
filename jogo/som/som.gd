class_name Som
## Toca música e efeitos. Os arquivos em som/ são gerados por ferramentas/som.py.
static var no: Node
static var _musica: AudioStreamPlayer
static var _vozes: Array[AudioStreamPlayer] = []
static var _k := 0
static var atual := ""
static var volume_musica := 0.6
static var volume_efeitos := 0.8

static func ligar(raiz: Node) -> void:
	no = raiz
	_musica = AudioStreamPlayer.new(); raiz.add_child(_musica)
	_vozes = []
	for i in 10:
		var v := AudioStreamPlayer.new(); raiz.add_child(v); _vozes.append(v)

static func musica(nome: String, tempo := 0.8) -> void:
	if no == null or nome == atual: return
	atual = nome
	var arq := "res://som/m_%s.ogg" % nome
	var t := no.create_tween()
	if _musica.playing: t.tween_property(_musica, "volume_db", -60.0, tempo)
	t.tween_callback(func():
		_musica.stop()
		if nome != "silencio" and ResourceLoader.exists(arq):
			var s = load(arq); s.loop = true
			_musica.stream = s; _musica.volume_db = db(volume_musica); _musica.play())
static func db(v: float) -> float: return linear_to_db(maxf(v * v, 0.0001))
static func ajustar() -> void: if _musica != null: _musica.volume_db = db(volume_musica)
## A música do lugar baixa (q < 1) para deixar outra coisa tocar por cima, e volta (q = 1).
static func abafar(q: float) -> void:
	if no == null or _musica == null or not _musica.playing: return
	no.create_tween().tween_property(_musica, "volume_db", db(volume_musica * q), 0.4)

static func toque(nome: String, tom := 1.0, vol := 1.0) -> void:
	if no == null or volume_efeitos <= 0: return
	var arq := "res://som/e_%s.wav" % nome
	if not ResourceLoader.exists(arq): return
	_k = (_k + 1) % _vozes.size()
	var v := _vozes[_k]
	v.stream = load(arq); v.pitch_scale = tom; v.volume_db = db(volume_efeitos * vol); v.play()

## Cada número fala na sua altura: quanto maior, mais grave.
static func voz(valor: int) -> void: toque("voz", clampf(1.9 / pow(maxf(1, valor), 0.28), 0.35, 2.0) * randf_range(0.95, 1.06), 0.55)
static func passo(dentro: bool) -> void: toque("passo", randf_range(0.9, 1.1) * (1.25 if dentro else 1.0), 0.4)

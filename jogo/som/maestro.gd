class_name Maestro
extends Node
## Rege a música conforme o jogo. Olha o jogo sozinho a cada quadro: ninguém precisa avisar.
##
## Cada música vem em camadas que tocam juntas (som/m_nome__camada.ogg). As três primeiras estão sempre lá, as outras o jogo acende:
##   base, melodia, ritmo   o ritmo recua quando você para, a melodia recua quando alguém fala
##   una                    o assobio da Una, só depois que ela está dentro de você. A marca `unaCalada` apaga
##   cinco, treze, quatro   na luta, cada companheiro de pé toca o seu instrumento. Caiu, parou de tocar
##   aperto                 na luta, quando alguém está por um fio
##   virada                 em chefe, quando ele passa da metade ou a luta passa da quinta rodada
##   perigo                 andando, conforme a vigilância sobe ou quando alguém corre atrás de você
const MUDO := -60.0
const MEMORIA := 150.0 ## por quantos segundos uma música lembra onde parou

class Mesa: ## uma música tocando, com as suas camadas
	var nome := ""
	var tocador: AudioStreamPlayer
	var feixe: AudioStreamSynchronized
	var camadas: Array = []
	var niveis: Array = []
	var volume := 0.0 ## 0 a 1
	var rumo := 1.0
	var pressa := 1.25 ## quanto o volume anda por segundo
	var tempo := 0.0 ## há quantos segundos toca

static var partituras: Dictionary = _ler()
static func _ler() -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://som/partituras.json")) if FileAccess.file_exists("res://som/partituras.json") else {}
var casa: Principal
var mesas: Array[Mesa] = []
var agora: Mesa
var paradas := {} ## música → [segundo em que parou, relógio de quando parou]
var relogio := 0.0
var forcadas := {} ## camada → volume, para cena ou teste mandar na mão
var ambiente := AudioStreamPlayer.new()
var _amb := ""
var _parado := 0.0
var _abafa := 1.0 ## a música do lugar baixa para outra coisa tocar por cima
var _abafa_quer := 1.0
var _longe := 0.0 ## 0 perto, 1 atrás da parede (caderno aberto)
var _onde := Vector2.ZERO
var _luta: Luta

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for q in [["Musica", AudioEffectLowPassFilter.new()], ["Ambiente", AudioEffectLowPassFilter.new()], ["Efeitos", AudioEffectReverb.new()]]:
		if AudioServer.get_bus_index(q[0]) >= 0: continue
		var i := AudioServer.bus_count; AudioServer.add_bus(i); AudioServer.set_bus_name(i, q[0]); AudioServer.set_bus_send(i, "Master"); AudioServer.add_bus_effect(i, q[1])
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Efeitos"), -3.5) # medido no jogo (`grava`): pancada junto com música passava do ponto
	if AudioServer.get_bus_effect_count(0) == 0: var teto := AudioEffectHardLimiter.new(); teto.ceiling_db = -1.0; AudioServer.add_bus_effect(0, teto) # nada estoura, por mais coisa que toque junto
	_filtro("Musica").cutoff_hz = 20000; _filtro("Ambiente").cutoff_hz = 20000
	var r: AudioEffectReverb = _filtro("Efeitos"); r.dry = 1.0; r.wet = 0.0; r.hipass = 0.2
func _ready() -> void:
	ambiente.bus = "Ambiente"; ambiente.volume_db = MUDO; add_child(ambiente); ajustar()
func _filtro(b: String) -> AudioEffect: return AudioServer.get_bus_effect(AudioServer.get_bus_index(b), 0)
func ajustar() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Musica"), Som.db(Som.volume_musica)); AudioServer.set_bus_mute(AudioServer.get_bus_index("Musica"), Som.volume_musica <= 0)

# ---------- trocar de música ----------
static func camadas_de(nome: String) -> Array:
	if ResourceLoader.exists("res://som/m_%s.ogg" % nome): return [""]
	return partituras.get(nome, {}).get("camadas", []).filter(func(c): return ResourceLoader.exists("res://som/m_%s__%s.ogg" % [nome, c]))
static func existe(nome: String) -> bool: return nome in ["silencio", "lugar"] or camadas_de(nome).size() > 0

## As camadas vêm do disco sem travar a tela: a música velha já vai saindo, e a nova entra quando estiver inteira na memória.
var _vem := {} ## { nome, tempo, arquivos } do que está sendo lido
var _na_mao := {} ## a luta deste lugar, já lida, para entrar na hora do susto
static func arquivos_de(nome: String) -> Array: return camadas_de(nome).map(func(c): return "res://som/m_%s%s.ogg" % [nome, "__" + c if c != "" else ""])

func tocar(nome: String, tempo := 0.8) -> void:
	for q in mesas: q.rumo = 0.0; q.pressa = 1.0 / maxf(tempo, 0.05)
	if agora != null: paradas[agora.nome] = [agora.tocador.get_playback_position(), relogio]; agora = null
	_larga(_vem); _vem = {}
	var arqs := arquivos_de(nome)
	if nome == "silencio" or arqs.is_empty(): return
	_vem = { "nome": nome, "tempo": tempo, "arquivos": arqs }
	for a in arqs: if not ResourceLoader.has_cached(a): ResourceLoader.load_threaded_request(a)
	_chegou()
## Deixa uma música lida, sem tocar.
func preparar(nome: String) -> void:
	if _na_mao.get("nome", "") == nome: return
	if not _na_mao.is_empty() and _na_mao.sons.is_empty(): _larga(_na_mao)
	_na_mao = { "nome": nome, "arquivos": arquivos_de(nome), "sons": [] }
	for a in _na_mao.arquivos: ResourceLoader.load_threaded_request(a)
## Todo pedido de leitura precisa ser buscado, mesmo o que ninguém quer mais, ou o som fica na memória para sempre.
var _soltos := []
func _larga(q: Dictionary) -> void: _soltos.append_array(q.get("arquivos", []))
static func _pega(a: String) -> Resource: return ResourceLoader.load_threaded_get(a) if ResourceLoader.load_threaded_get_status(a) == ResourceLoader.THREAD_LOAD_LOADED else load(a)
static func _pronto(a: String) -> bool: return ResourceLoader.has_cached(a) or ResourceLoader.load_threaded_get_status(a) != ResourceLoader.THREAD_LOAD_IN_PROGRESS
func _chegou() -> void:
	if not _na_mao.is_empty() and _na_mao.sons.is_empty() and _na_mao.arquivos.all(_pronto): _na_mao.sons = _na_mao.arquivos.map(_pega)
	for a in _soltos.duplicate():
		if ResourceLoader.load_threaded_get_status(a) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: continue
		if ResourceLoader.load_threaded_get_status(a) == ResourceLoader.THREAD_LOAD_LOADED: ResourceLoader.load_threaded_get(a)
		_soltos.erase(a)
	if _vem.is_empty() or not _vem.arquivos.all(_pronto): return
	var v := _vem; _vem = {}; _entrar(v.nome, v.tempo, v.arquivos)

func _entrar(nome: String, tempo: float, arqs: Array) -> void:
	var cs := camadas_de(nome); var x := Mesa.new(); x.nome = nome; x.camadas = cs; x.feixe = AudioStreamSynchronized.new(); x.feixe.stream_count = cs.size(); agora = x
	var ficha: Dictionary = partituras.get(nome, {})
	for i in cs.size():
		var s: AudioStreamOggVorbis = _pega(arqs[i]); s.loop = ficha.get("laco", true)
		x.feixe.set_sync_stream(i, s); var v := alvo(cs[i]); x.niveis.append(v); x.feixe.set_sync_stream_volume(i, _db(v))
	x.tocador = AudioStreamPlayer.new(); x.tocador.bus = "Musica"; x.tocador.stream = x.feixe; x.tocador.volume_db = MUDO; add_child(x.tocador)
	# a mesma música volta de onde parou, no começo de um compasso
	var de := 0.0
	if paradas.has(nome) and relogio - paradas[nome][1] < MEMORIA and ficha.has("bpm"):
		var comp: float = 60.0 / ficha.bpm * ficha.tempos; de = floorf(fmod(paradas[nome][0], ficha.dura) / comp) * comp
	x.volume = 0.0 if mesas.size() else 1.0; x.pressa = 1.0 / maxf(tempo * 0.7, 0.05); x.tocador.volume_db = _db(x.volume); x.tocador.play(de); mesas.append(x)
static func _db(v: float) -> float: return linear_to_db(maxf(v, 0.001))

# ---------- a cada quadro ----------
func _process(d: float) -> void:
	relogio += d; _chegou(); _olhar(d); _abafa = move_toward(_abafa, _abafa_quer, d * 2.0)
	for q in mesas.duplicate():
		q.volume = move_toward(q.volume, q.rumo, q.pressa * d); q.tocador.volume_db = _db(q.volume * _abafa * _abafa)
		if q.rumo == 0.0 and q.volume <= 0.0: mesas.erase(q); q.tocador.queue_free(); continue
		if q != agora: continue
		q.tempo += d
		for i in q.camadas.size():
			var a := alvo(q.camadas[i])
			if absf(a - q.niveis[i]) > 0.002: q.niveis[i] = lerpf(q.niveis[i], a, 1.0 - exp(-d * (5.0 if a > q.niveis[i] else 2.2))); q.feixe.set_sync_stream_volume(i, _db(q.niveis[i]))

func _olhar(d: float) -> void:
	if casa == null: return
	if casa.palco.eu != null and casa.palco.visible:
		var p := casa.palco.eu.position; _parado = 0.0 if p.distance_to(_onde) > 0.5 else _parado + d; _onde = p
	_longe = move_toward(_longe, 1.0 if casa.aberto != null else 0.0, d * 3.5)
	(_filtro("Musica") as AudioEffectLowPassFilter).cutoff_hz = lerpf(20000.0, 700.0, sqrt(_longe))
	if casa.luta != null and casa.luta.b.fim != "" and _luta != casa.luta: # acabou: a música para e alguém dá a última palavra
		_luta = casa.luta; Som.musica("silencio", 0.2 if _luta.b.fim == "vitoria" else 0.9)
		if _luta.b.fim in ["vitoria", "derrota"]: Som.toque(_luta.b.fim)
	_sala(); _ar(d)

func abafar(q: float) -> void: _abafa_quer = clampf(q, 0.0, 1.0)

func falando() -> bool: return casa != null and casa.fala_.visible
func una() -> bool: return casa != null and casa.m != null and casa.m.v("somou") and not casa.m.v("unaCalada")

## Andando muito tempo no mesmo lugar, a melodia tira folga: em cada três voltas da música, uma vai só com o acompanhamento.
func descansa() -> bool:
	if agora == null or casa.m == null or casa.luta != null or not casa.palco.visible or agora.nome != Som.do_lugar(casa.m): return false
	return int(agora.tempo / maxf(1.0, partituras.get(agora.nome, {}).get("dura", 1.0))) % 3 == 2

## Quanto cada camada soa agora, de 0 a 1.
func alvo(c: String) -> float:
	if forcadas.has(c): return forcadas[c]
	if casa == null: return 1.0 if c in ["", "base", "melodia", "ritmo"] else 0.0
	var b: Batalha = casa.luta.b if casa.luta != null else null
	match c:
		"", "base": return 1.0
		"melodia": return 0.5 if falando() else 0.0 if descansa() else 1.0
		"ritmo": return (0.62 if casa.luta.modo in ["acao", "alvo"] and not casa.luta.op.has("chefe") else 1.0) if b != null else 1.0 if casa.m == null or not casa.palco.visible else 0.35 if falando() else lerpf(1.0, 0.45, smoothstep(4.0, 9.0, _parado))
		"una": return 0.9 if una() else 0.0
		"aperto":
			if b == null: return 0.0
			var pior := 1.0
			for h in b.herois: if h.vida > 0: pior = minf(pior, float(h.vida) / maxf(1, h.vida_max))
			return 1.0 - smoothstep(0.25, 0.45, pior) if b.herois.any(func(h): return h.vida > 0) else 0.0
		"virada":
			if b == null: return 0.0
			return 1.0 if b.fim == "" and (b.rodada >= 6 or _encolheu(b)) else 0.0
		"perigo":
			if casa.m == null: return 0.0
			if casa.m.coisas.any(func(q): return q.has("corre") and q.get("viu", false)): return 1.0
			return smoothstep(35.0, 85.0, casa.m.e.vigilancia) * 0.9
	if b != null: var h = b.heroi("menosQuatro" if c == "quatro" else c); return 1.0 if h != null and h.vida > 0 else 0.0
	return 0.0

## O chefe é o primeiro inimigo. Passou da metade quando o número dele caiu para metade do que era.
static func _encolheu(b: Batalha) -> bool: return b.inimigos.size() and b.inimigos[0].vivo and absf(N.real(b.inimigos[0].valor)) <= absf(N.real(b.inimigos[0].original)) * 0.5

# ---------- o ar do lugar ----------
## Quanto cada lugar ecoa: [quanto, tamanho, amortecimento]
const SALAS := { "porao": [0.3, 0.8, 0.5], "torre": [0.26, 0.75, 0.4], "palacio": [0.24, 0.85, 0.2], "avulsos": [0.24, 0.8, 0.5], "arquivo": [0.2, 0.7, 0.4], "patio": [0.28, 0.9, 0.3], "croche": [0.1, 0.4, 0.7], "crivo": [0.12, 0.6, 0.5], "pomar": [0.08, 0.6, 0.6], "noite": [0.07, 0.6, 0.6], "abaixo": [0.34, 0.95, 0.1], "nevasca": [0.12, 0.9, 0.1], "avesso": [0.2, 0.8, 0.5] }
var _sala_de := ""
func _sala() -> void:
	var r: String = casa.m.mapa().regiao.trim_suffix("_dentro") if casa.m != null else ""
	if r == _sala_de: return
	if casa.m != null: preparar(Som.briga(casa.m.mapa()))
	_sala_de = r; var s: Array = SALAS.get(r, [0.05, 0.3, 0.7]); var e: AudioEffectReverb = _filtro("Efeitos"); e.wet = s[0]; e.room_size = s[1]; e.damping = s[2]
	var a := "res://som/a_%s.ogg" % r; _amb = a if ResourceLoader.exists(a) else ""
func _ar(d: float) -> void:
	var quer := _amb if casa.m != null else ""; var toca: String = ambiente.stream.resource_path if ambiente.stream != null else ""
	var v := db_to_linear(ambiente.volume_db); var cheio := Som.volume_efeitos * Som.volume_efeitos * (0.12 if casa.luta != null else 0.28)
	if quer != toca:
		v = move_toward(v, 0.0, d * 1.4)
		if v <= 0.01:
			ambiente.stop(); ambiente.stream = null
			if quer != "": var s: AudioStreamOggVorbis = load(quer); s.loop = true; ambiente.stream = s; ambiente.play(randf() * s.get_length() * 0.9)
	else: v = move_toward(v, cheio if quer != "" else 0.0, d * 0.7)
	ambiente.volume_db = _db(v)
	var dentro: bool = casa.m != null and casa.m.mapa().dentro and not _amb.contains("_dentro"); var f: AudioEffectLowPassFilter = _filtro("Ambiente")
	f.cutoff_hz = lerpf(f.cutoff_hz, 900.0 if dentro and _sala_de in ABERTAS else 20000.0, 1.0 - exp(-d * 4.0))
const ABERTAS := ["vila", "desparelha", "parelha", "baixa", "crivo", "vermelho", "avesso", "abaixo", "nevasca"] ## lugares em que, dentro de casa, a rua se ouve pela parede

# ---------- afinação ----------
## As notas (0 a 11) do acorde que está soando agora, ou [] se não há música.
func acorde() -> Array:
	if agora == null or not partituras.has(agora.nome): return []
	var f: Dictionary = partituras[agora.nome]; var comp: float = 60.0 / f.bpm * f.tempos; var t := fmod(agora.tocador.get_playback_position(), f.dura) / comp
	var c: Array = f.acordes[mini(int(t), f.acordes.size() - 1)]; return c[mini(int(fmod(t, 1.0) * c.size()), c.size() - 1)]
static func _perto(nota: float, classes: Array) -> float:
	var melhor := nota; var dist := 99.0
	for c in classes:
		var q: float = c + 12.0 * roundf((nota - c) / 12.0)
		if absf(q - nota) < dist: dist = absf(q - nota); melhor = q
	return melhor
## Por quanto acelerar um efeito gravado na nota `base` para ele cair no acorde.
func afinar(base: int) -> float: return pow(2.0, (_perto(base, acorde()) - base) / 12.0) if base > 0 else 1.0
## Por quanto acelerar um efeito gravado em 72 para ele soar o grau g (1 é a primeira) da música de agora.
func grau(g: int) -> float:
	var f: Dictionary = partituras.get(agora.nome if agora != null else "", { "tom": 60, "escala": [0, 2, 4, 5, 7, 9, 11] }); var n: int = f.escala.size()
	return pow(2.0, (fposmod(f.tom, 12.0) + f.escala[(g - 1) % n] + 12 * ((g - 1) / n) - 12.0 * float(fposmod(f.tom, 12.0) > 6)) / 12.0)
func na_escala(nota: float) -> float:
	if agora == null or not partituras.has(agora.nome): return nota
	var f: Dictionary = partituras[agora.nome]; return _perto(nota, f.escala.map(func(g): return fmod(g + f.tom, 12.0)))

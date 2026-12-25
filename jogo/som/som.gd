class_name Som
## A porta de entrada do som: `Som.musica("vila")`, `Som.toque("porta")`. Quem decide como tudo soa é o maestro (maestro.gd).
## As músicas saem de ferramentas/musica/tocar.py e os efeitos de ferramentas/som.py. Veja docs/SOM.md.
static var no: Node
static var maestro: Maestro
static var _vozes: Array[AudioStreamPlayer] = []
static var _k := 0
static var atual := ""
static var volume_musica := 0.6
static var volume_efeitos := 0.8

## Efeitos que são notas: a altura em que foram gravados. O jogo toca cada um na nota do acorde que estiver soando.
const AFINADOS := { "foco": 0, "confirma": 72, "pega": 76, "moeda": 76, "vestigio": 71, "acerta": 50, "cresce": 55, "respira": 67, "missao": 67, "grupo": 60, "nivel": 60, "sinal": 60, "igualou": 60, "dorme": 67, "mudou": 60, "encontro": 57, "elo": 60, "conta_mais": 60, "conta_menos": 60, "conta_vezes": 60, "conta_dividir": 60, "conta_raiz": 60 }
const CORRIDAS := { "queda": "queda", "lago": "gelo" } ## o resto usa "corrida"
const CONTAS := { "+": "conta_mais", "−": "conta_menos", "×": "conta_vezes", "÷": "conta_dividir", "√": "conta_raiz" }
## Que música toca numa luta comum, conforme o lugar. Lugar que não está aqui usa "luta".
const BRIGAS := { "desparelha": "lutaImpar", "torre": "lutaImpar", "porao": "lutaPorao", "parelha": "lutaPar", "palacio": "lutaPar", "motel": "lutaPar", "avulsos": "lutaPar", "baixa": "lutaCrivo", "crivo": "lutaCrivo", "arquivo": "lutaCrivo", "cassino": "lutaCrivo", "patio": "lutaCrivo", "croche": "lutaCrivo", "branco": "lutaCrivo", "vermelho": "lutaAbaixo", "avesso": "lutaAbaixo", "abaixo": "lutaAbaixo", "penhor": "lutaAbaixo", "nevasca": "lutaAbaixo" }

static func ligar(raiz: Node) -> void:
	no = raiz
	maestro = Maestro.new(); maestro.casa = raiz if raiz is Principal else null; raiz.add_child(maestro)
	_vozes = []
	for i in 20:
		var v := AudioStreamPlayer.new(); v.bus = "Efeitos"; raiz.add_child(v); _vozes.append(v)

static func musica(nome: String, tempo := 0.8) -> void:
	if no == null or nome == atual: return
	atual = nome
	maestro.tocar(nome, tempo)
## O lugar que muda de música depois de um acontecimento: música do mapa → [marca, música nova].
const MUDA := { "vila": ["somou", "vilaCalada"], "comicio": ["venceuOnze", "taverna"], "desparelha": ["derivou", "lutoSobrante"], "parelha": ["noiteParelha", "parelhaNoite"] }
static func do_lugar(m: Mundo) -> String:
	var n: String = m.mapa().musica
	return MUDA[n][1] if MUDA.has(n) and m.v(MUDA[n][0]) else n
static func briga(mapa: Dictionary) -> String: return BRIGAS.get(mapa.regiao.trim_suffix("_dentro").trim_suffix("_noite"), "luta")
static func db(v: float) -> float: return linear_to_db(maxf(v * v, 0.0001))
static func ajustar() -> void: if maestro != null: maestro.ajustar()

## A música do lugar baixa (q < 1) para deixar outra coisa tocar por cima, e volta (q = 1).
static func abafar(q: float) -> void: if maestro != null: maestro.abafar(q)

static func toque(nome: String, tom := 1.0, vol := 1.0) -> void:
	if no == null or volume_efeitos <= 0: return
	var arq := "res://som/e_%s.wav" % nome
	if not ResourceLoader.exists(arq): return
	if AFINADOS.has(nome) and tom == 1.0: tom = maestro.afinar(AFINADOS[nome])
	_k = (_k + 1) % _vozes.size()
	var v := _vozes[_k]
	v.stream = load(arq); v.pitch_scale = tom; v.volume_db = db(volume_efeitos * vol); v.play()

## Cada número fala na sua altura: quanto maior, mais grave. E todo mundo fala dentro da música que está tocando.
const VOZ := 67
static func voz(valor: int) -> void:
	if no == null: return
	var alvo := VOZ + 12.0 * log(clampf(1.9 / pow(maxf(1, valor), 0.28), 0.35, 2.0)) / log(2.0) + randf_range(-2.6, 2.6)
	toque("voz", pow(2.0, (maestro.na_escala(alvo) - VOZ) / 12.0), 0.55)

## O chão que cada desenho do mapa é para o pé. O que não está aqui é papel, porque o mundo é um caderno.
const CHAO := { ",": "mato", "*": "mato", "\"": "mato", ";": "calcada", "%": "calcada", "=": "tabua", "_": "piso", "-": "gelo" }
const PISO := { "motel": "tapete", "cassino": "tapete", "croche": "tapete", "vila": "tabua", "estrada": "tabua", "porao": "calcada", "avulsos": "calcada", "patio": "calcada", "torre": "tabua" } ## o piso de dentro, em cada região
static var _pe := 0
## O vidro de botões chacoalha em quem anda com ele, mais alto quanto mais cheio. O Treze segura com as duas mãos.
static func vidro(e: Estado) -> void:
	if e.itens.get("vidroBotoes", 0) > 0 and e.vestidos.get("vidroBotoes", "treze") != "treze": toque("vidro%d" % (1 + randi() % 3), randf_range(0.92, 1.08), 0.12 + 0.03 * Botoes.cheio(e))

static func passo(chao: String, regiao: String) -> void:
	var r := regiao.trim_suffix("_dentro").trim_suffix("_noite"); var q: String = CHAO.get(chao, "papel")
	if q == "piso": q = PISO.get(r, "piso")
	elif q == "papel" and r == "nevasca": q = "neve"
	_pe = (_pe + 1 + randi() % 3) % 4 # nunca o mesmo duas vezes seguidas
	toque("passo_%s%d" % [q, _pe + 1], randf_range(0.95, 1.06), 0.42)

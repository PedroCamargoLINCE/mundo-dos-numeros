class_name Estado
extends RefCounted
## O que se salva. Só dados simples: vira JSON em user://.

const VERSAO := 1
const GRUPO := 4 ## quantos andam e lutam juntos; o resto espera na reserva
const CAMPOS := ["valor", "valor_base", "nivel", "xp", "virgulas", "vigilancia", "grupo", "reserva", "vida", "sinais",
	"pode_igualar", "pode_conluio", "vestigios", "itens", "bandeiras", "vencidos", "missoes", "ordem_missoes", "memorias",
	"codice", "mapa", "x", "y", "dir", "descanso", "zerados", "igualados", "contas", "valores", "passos", "tempo", "riscos",
	"habitos", "manias", "maior_divida", "vestidos", "poupados", "retalhos"]

var valor := "1"
var valor_base := "1"
var nivel := 1
var xp := 0
var virgulas := 0: ## abaixo de zero é fiado (nucleo/fiado.gd)
	set(q): virgulas = q; maior_divida = maxi(maior_divida, -q)
var maior_divida := 0
var vigilancia := 0
var grupo: Array = ["voce"]
var reserva: Array = []
var vida := {}
var sinais: Array = []
var pode_igualar := false
var pode_conluio := false
var vestigios := {}
var itens := {}
var bandeiras := {}
var vencidos := {}
var missoes := {}
var ordem_missoes: Array = []
var memorias: Array = []
var codice := {}
var mapa := "quarto"
var x := 0
var y := 0
var dir := "b"
var descanso := {}
var zerados := 0
var igualados := 0
var contas := 0
var valores: Array = ["1"]
var passos := 0
var habitos := {} ## quantas vezes cada coisa se repetiu nas lutas (nucleo/manias.gd)
var manias: Array = []
var poupados: Array = [] ## tipos de gente que vocês deixaram ir embora, na ordem (nucleo/colcha.gd)
var retalhos := 0 ## quantos desses já mandaram o seu
var vestidos := {} ## adereço → quem usa (nucleo/vestir.gd)
var riscos := {} ## id → quantas vezes a pessoa se mediu no batente (nucleo/batente.gd)
var tempo := 0.0

func _init() -> void:
	vida = { "voce": vida_max("voce") }

## Até a 0.4.0 o nível sozinho dava 4 de vida. Quem vem de lá fica com isso até a primeira medida, para não acordar mais fraco no meio da estrada.
func vida_max(id: String) -> int: return 16 + Gente.HEROIS[id].vida + nivel * (4 if bandeiras.has("deAntes") else 3) + riscos.get(id, 0) * Batente.VIDA + maxi(Vestir.soma(self, id, "vida"), bandeiras.get("bolsoAntigo", 0))
func riscos_livres() -> int: return nivel - 1 - riscos.values().reduce(func(a, b): return a + b, 0)
func dom(id: String) -> bool: return id in grupo and riscos.get(id, 0) >= Batente.DOM
## Soma do que os adereços de quem está no grupo dão para todos.
func passivo(q: String) -> int:
	var s := 0
	for id in grupo: s += Vestir.soma(self, id, q)
	return s
func tinta_max() -> int: return 8 + nivel / 2
func ganho_tinta() -> int: return 3 + nivel / 5
func xp_para() -> int: return 8 + nivel * nivel * 4
func valor_de(id: String) -> Vector3i: return N.de(valor if id == "voce" else Gente.HEROIS[id].valor)

func guardar_vestigio(v, q := 1) -> void:
	var k := N.chave(v)
	vestigios[k] = vestigios.get(k, 0) + q
	if vestigios[k] <= 0: vestigios.erase(k)

func guardar_item(id: String, q := 1) -> void:
	itens[id] = itens.get(id, 0) + q
	if itens[id] <= 0: itens.erase(id)

## Soma experiência; devolve quantos níveis subiu.
func ganhar_xp(q: int) -> int:
	xp += q
	var subiu := 0
	while xp >= xp_para():
		xp -= xp_para(); nivel += 1; subiu += 1
	if subiu: curar()
	return subiu

func curar() -> void:
	for id in grupo + reserva: vida[id] = vida_max(id)

func vigiar(q: int) -> void: vigilancia = clampi(vigilancia + Receitas.vigia(self, q), 0, 100)

func para_dados() -> Dictionary:
	var d := { "v": VERSAO }
	for c in CAMPOS: d[c] = get(c)
	return d.duplicate(true)

static func de_dados(d) -> Estado:
	if not d is Dictionary or not d.has("mapa") or int(d.get("v", 99)) > VERSAO: return null
	var e := Estado.new()
	for c in CAMPOS:
		if d.has(c): e.set(c, _inteiros(d[c]) if c != "tempo" else float(d[c]))
	if not d.has("riscos"): e.bandeiras.deAntes = 1 # salvo até a 0.4.0
	if not d.has("vestidos"): Vestir.arrumar(e)
	for id in e.vida: if Gente.HEROIS.has(id): e.vida[id] = mini(e.vida[id], e.vida_max(id))
	return e

## JSON devolve todo número como decimal; aqui voltam a ser inteiros.
static func _inteiros(v):
	if v is float and v == floorf(v): return int(v)
	if v is Array: return v.map(func(i): return _inteiros(i))
	if v is Dictionary:
		var r := {}
		for k in v: r[k] = _inteiros(v[k])
		return r
	return v

## Grava ao lado e só então troca, guardando a gravação anterior. Se a luz cair no meio, um dos dois arquivos está inteiro.
func salvar(vaga: int) -> bool:
	var c := caminho(vaga); var novo := c + ".novo"
	var f := FileAccess.open(novo, FileAccess.WRITE)
	if f == null: return false
	var d := para_dados()
	d.quando = Time.get_datetime_string_from_system(false, true)
	f.store_string(JSON.stringify(d)); f.flush()
	var certo := f.get_error() == OK; f.close()
	if not certo: return false
	if not _abrir(c).is_empty(): DirAccess.rename_absolute(c, c + ".antes") # um arquivo estragado não toma o lugar da cópia boa
	return DirAccess.rename_absolute(novo, c) == OK

static func caminho(vaga: int) -> String: return "user://caderno_%d.json" % vaga
static func ler(vaga: int) -> Dictionary:
	var d := _abrir(caminho(vaga))
	return d if not d.is_empty() else _abrir(caminho(vaga) + ".antes")
static func _abrir(arq: String) -> Dictionary:
	if not FileAccess.file_exists(arq): return {}
	var j := JSON.new() # o parse_string enche o registro de erro quando o arquivo está cortado
	return j.data if j.parse(FileAccess.get_file_as_string(arq)) == OK and j.data is Dictionary and j.data.has("mapa") else {}
static func carregar(vaga: int) -> Estado: return de_dados(ler(vaga))

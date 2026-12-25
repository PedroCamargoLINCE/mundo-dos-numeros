class_name GolpesSom
extends Node
## A vez do inimigo toca junto com a música: cada coisa que ele joga é uma nota do acorde da hora, no pedacinho de compasso seguinte.
## Quem joga muito toca um arpejo. O que avisa antes de bater se ouve riscar e depois descer.
const TIMBRE := { "boca": "boca", "gancho": "boca", "sombra": "boca", "caco": "metal", "navalha": "metal", "flecha": "metal", "sino": "metal", "chaves": "metal", "ponteiro": "metal", "pingente": "metal", "perola": "metal", "ficha": "metal", "risco": "metal",
	"carimbo": "madeira", "dado": "madeira", "martelo": "madeira", "ombro": "madeira", "barra": "madeira", "bola": "madeira", "neve": "madeira", "punho": "madeira" } ## o resto (papel, número, tiro) é corda
const DEGRAUS := 7 ## quantas notas do acorde o arpejo sobe antes de voltar
var g: Golpes
var fila: Array = [] ## notas esperando a hora: [timbre, volume]
var _i := 0
var _grade := -1
var _calado := 0.0

func _init(q: Golpes) -> void: g = q

func _process(d: float) -> void:
	_calado -= d
	for b in g.balas:
		if not b.has("soou"):
			b.soou = true
			if fila.size() < 3: fila.append([TIMBRE.get(b.get("forma", ""), "corda"), 0.5])
		elif b.get("bateu", -1.0) >= 0 and b.bateu != b.get("ouviu", -1.0): b.ouviu = b.bateu; _toca("quica", randf_range(0.9, 1.15), 0.4)
	for a in g.aneis: if not a.has("soou"): a.soou = true; _toca("onda", 1.0, 0.6)
	for l in g.linhas:
		if not l.has("soou"):
			l.soou = true; l.desceu = false
			if l.avisa > 0.2: _toca("risca", 0.3 / l.avisa + 0.5, 0.45)
		elif not l.desceu and l.avisa <= 0 and l.larg > 0: l.desceu = true; _toca("desce", randf_range(0.94, 1.06), 0.6)
	if fila.is_empty(): return
	var x := _pedaco()
	if x == _grade: return
	_grade = x; var n: Array = fila.pop_front(); Som.toque("golpe_" + n[0], _altura(_i), n[1]); _i = (_i + 1) % DEGRAUS

func _toca(nome: String, tom: float, vol: float) -> void:
	if _calado > 0: return
	_calado = 0.05; Som.toque("golpe_" + nome, tom, vol)

## Em que quarto de tempo a música está. Sem música, o relógio da caixa serve.
func _pedaco() -> int:
	var m := Som.maestro
	if m == null or m.agora == null: return int(g.tempo * 10.0)
	return int(m.agora.tocador.get_playback_position() * Maestro.partituras.get(m.agora.nome, {}).get("bpm", 120.0) / 15.0)
## A nota i do acorde de agora, subindo a partir do dó do meio. As gravações estão em 60.
static func _altura(i: int) -> float:
	var ac: Array = Som.maestro.acorde().duplicate() if Som.maestro != null else []
	if ac.is_empty(): ac = [0, 4, 7]
	ac = ac.map(func(q): return int(q) % 12); ac.sort()
	return pow(2.0, (ac[i % ac.size()] + 12 * (i / ac.size())) / 12.0)

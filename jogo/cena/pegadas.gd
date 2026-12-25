class_name Pegadas
extends Node2D
## Quem anda muito tempo sem achar nada novo vê as pegadas da Una indo na frente, uma de cada vez. Quem está bem nunca vê.

const PERDIDO := 90.0 ## segundos andando sem nada de novo
const LONGE := 8 ## casas de pegadas por vez
const VOLTA := 5.0

var palco: Palco
var perdido := 0.0
var _novo := 0
var _passo := ""
var _mapas := {}
var _pes: Array[Dictionary] = [] ## { p, a, t }: onde, para que lado, e quando aparece
var _t := 0.0
var _soou := 0 ## cada pé é uma nota do tema dela
const TEMA := [1, 1, 2, 3, 5, 8]

func achou_algo() -> void: perdido = 0.0; _pes = []; queue_redraw()

func _process(d: float) -> void:
	var m := palco.m
	if m == null or palco.eu == null: return
	var passo: String = m.e.missoes.get("una", ""); var sabe: int = m.e.bandeiras.size() + m.e.missoes.size()
	if sabe > _novo or passo != _passo or not _mapas.has(m.e.mapa): _mapas[m.e.mapa] = true; achou_algo()
	_novo = sabe; _passo = passo
	if m.ocupado or palco.travado or palco.rastro_.medo > 0.05: if _pes.size(): _pes = []; queue_redraw(); return
	else: perdido += d
	if perdido < PERDIDO: return
	_t += d
	if _pes.is_empty() or _t > VOLTA: _andar()
	while _soou < mini(_pes.size(), TEMA.size()) and _pes[_soou].t <= _t:
		if not m.v("unaCalada"): Som.toque("pegada", Som.maestro.grau(TEMA[_soou]) if Som.maestro != null else 1.0, 0.4)
		_soou += 1
	queue_redraw()

func _andar() -> void:
	_t = 0.0; _pes = []; _soou = 0
	var k := Rumo.caminho(palco.m)
	if k.size() < 3: return # já está em cima
	var antes := palco.eu.position; var n := 0
	for i in range(0, mini(k.size(), LONGE)):
		var o := Palco.pe(k[i].x, k[i].y); var v := (o - antes).normalized()
		if i > 0: for s in [0.25, 0.75]: _pes.append({ "p": antes.lerp(o, s) + v.orthogonal() * (7.0 if n % 2 else -7.0), "a": v.angle(), "t": n * 0.17 }); n += 1
		antes = o

func _draw() -> void:
	if perdido < PERDIDO or palco.p.is_empty(): return
	var cor := Color(palco.p.tinta)
	for q in _pes:
		var ha: float = _t - q.t; if ha < 0: continue
		var k := smoothstep(0.0, 0.12, ha) * (1 - smoothstep(1.6, 2.6, ha))
		if k <= 0: continue
		draw_set_transform(q.p, q.a, Vector2.ONE * (1.35 - 0.35 * smoothstep(0.0, 0.14, ha)))
		for x in [[cor, 2.6, 0.75], [Estilo.SOL, 0.0, 1.0]]:
			var c := Color(x[0], x[2] * k); draw_circle(Vector2(4, 0), 5.0 + x[1], c, true, -1, true); draw_circle(Vector2(-5.5, 0), 3.4 + x[1], c, true, -1, true)
	draw_set_transform(Vector2.ZERO)

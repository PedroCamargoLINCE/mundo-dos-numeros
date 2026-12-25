extends SceneTree
## O compasso da história: em cada trecho, quanto se anda, quanto se lê e quanto se luta, e onde uma dessas coisas dura demais sem trégua.
## É uma estimativa: andar 285 px/s, ler 22 letras por segundo, 13 s por rodada de luta. O robô vai direto; gente de verdade passeia.
## godot --headless --path . -s testes/compasso.gd
const PASSO := 48.0 / 285.0
const LETRAS := 22.0
const RODADA := 13.0

class Anota extends Robo:
	var t := { "anda": 0.0, "le": 0.0, "luta": 0.0 }
	var seguido := { "anda": 0.0, "le": 0.0 }
	var piores := [] ## [segundos, o quê, onde]
	var onde := ""
	var _antes := 0
	func _andou() -> void:
		var n := (m.e.passos - _antes) * PASSO; _antes = m.e.passos
		if n <= 0: return
		_fecha("le"); t.anda += n; seguido.anda += n; onde = m.e.mapa
	func _fecha(q: String) -> void:
		if seguido[q] > 0: piores.append([seguido[q], q, onde if q == "anda" else "%s, até “%s”" % [m.e.mapa, _ultima.left(40)]]); seguido[q] = 0.0
	var _ultima := ""
	func _leu(x: String) -> void: _andou(); _fecha("anda"); var s := 0.5 + x.length() / LETRAS; t.le += s; seguido.le += s; _ultima = x
	func fala(q, x: String) -> void: _leu(x); await super.fala(q, x)
	func escolha(q, x: String, ops: Array) -> int: _leu(x + "".join(ops)); _fecha("le"); return super.escolha(q, x, ops)
	func batalha(b: Batalha, op: Dictionary) -> void:
		_andou(); _fecha("anda"); _fecha("le"); await super.batalha(b, op); t.luta += b.rodada * RODADA
	func corrida(c: Corrida) -> void: _andou(); _fecha("anda"); _fecha("le"); await super.corrida(c); t.luta += c.tempo
	func mesa() -> void: _andou(); _fecha("anda"); _fecha("le"); await super.mesa()

func _init() -> void: _ir.call_deferred()
func _ir() -> void:
	Mapas.carregar(); Roteiro.carregar()
	var r := Anota.new(1); var tudo := []
	for q in Percurso.TRECHOS:
		r.t = { "anda": 0.0, "le": 0.0, "luta": 0.0 }; r.piores = []
		await Percurso.trecho(r, q); r._andou(); r._fecha("anda"); r._fecha("le")
		var soma: float = r.t.anda + r.t.le + r.t.luta
		print("%-11s %4.1f min | anda %2d%% lê %2d%% luta %2d%%" % [q, soma / 60, 100 * r.t.anda / soma, 100 * r.t.le / soma, 100 * r.t.luta / soma])
		for k in ["anda", "le"]:
			var p := r.piores.filter(func(x): return x[1] == k); p.sort_custom(func(a, b): return a[0] > b[0])
			for x in p.slice(0, 3): print("      %s %3.0f s: %s" % ["anda sem nada" if k == "anda" else "só lê        ", x[0], x[2]])
	if r.falhas.size(): print("falhas do robô: ", r.falhas.slice(0, 3))
	quit()

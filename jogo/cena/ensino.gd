class_name Ensino
extends Node2D
## Ensina a andar, falar, correr e abrir o caderno sem dizer nada: a tecla aparece no mundo só para quem hesita
## na hora em que ela serviria, e some para sempre quando a mão descobre.

const PARADO := 3.0 ## segundos sem andar no começo do jogo
const CAMINHANDO := 7.0 ## segundos de caminhada seguida sem nunca ter corrido

var palco: Palco
var _tecla: Tecla
var _t := {} ## há quanto tempo cada coisa faria falta

func sabe(q: String) -> bool: return bool(palco.m.v("sabe" + q))
func aprendeu(q: String) -> void:
	if not sabe(q): palco.m.e.bandeiras["sabe" + q] = 1

func _process(d: float) -> void:
	if palco.m == null or palco.eu == null: _mostra("", Vector2.ZERO); return
	var livre: bool = not palco.m.ocupado and not palco.travado
	if palco.m.e.passos > 2: aprendeu("Andar")
	var perseguido := palco.m.coisas.any(func(c): return c.tipo == "bicho" and c.has("corre") and c.get("viu", false) and palco.m.ativa(c))
	var falta := ""
	if livre:
		if _faz("Andar", not palco.eu.andando, PARADO, d): falta = "andar"
		elif sabe("Andar") and _faz("Falar", palco.na_mao != null, 0.5, d): falta = "confirmar"
		elif sabe("Andar") and _faz("Correr", palco.eu.andando, 0.3 if perseguido else CAMINHANDO, d): falta = "correr"
		elif sabe("Falar") and palco.m.e.missoes.size() > 1 and _faz("Caderno", not palco.eu.andando and palco.na_mao == null, 2.0, d): falta = "caderno"
	var onde := palco.eu.position + Vector2(0, 40)
	if falta == "confirmar": onde = palco.balao.position + Vector2(44, -16)
	_mostra(falta, onde)

func _faz(q: String, agora: bool, quanto: float, d: float) -> bool:
	if sabe(q): return false
	_t[q] = _t.get(q, 0.0) + d if agora else (maxf(quanto, _t.get(q, 0.0)) if q == "Correr" and _t.get(q, 0.0) >= quanto else 0.0)
	return _t[q] >= quanto

func _mostra(acao: String, onde: Vector2) -> void:
	if _tecla != null and _tecla.acao != acao: _tecla.some = true; _tecla = null
	if acao == "": return
	if _tecla == null: _tecla = Tecla.criar(acao, onde); add_child(_tecla)
	_tecla.position = onde

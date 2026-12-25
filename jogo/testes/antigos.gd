extends SceneTree
## Jogo salvo de versão antiga continua para sempre. Os arquivos de testes/salvos/ foram gravados pelo robô de cada versão lançada (guardar_salvos.gd).
##   1. toda gravação abre, num lugar livre e com saída, também depois de cair numa luta;
##   2. do fim de cada trecho dá para jogar o trecho seguinte;
##   3. de onde cada versão acabava dá para ir até o fim da história de hoje;
##   4. a tela abre a última gravação de cada versão, com todas as abas do caderno.
## Uso: godot --headless --path . -s testes/antigos.gd [-- 0.2.0,0.3.0]

var ok := 0
var erros: Array[String] = []
func e(cond: bool, texto: String) -> void:
	if cond: ok += 1
	else: erros.append(texto)

func _init() -> void: _ir.call_deferred()
func _ir() -> void:
	SomSeguro.ligar(self)
	Roteiro.carregar(); Mapas.carregar()
	var a := OS.get_cmdline_user_args(); var quais := Array(a[0].split(",")) if a.size() else Array(DirAccess.get_files_at("res://testes/salvos")).map(func(x): return x.get_basename())
	e(quais.size() > 0, "nenhum jogo salvo para conferir")
	for v in quais:
		var ls := _ler(v); e(ls.size() > 0, "%s: arquivo vazio ou ausente" % v)
		for i in ls.size(): _abrir(ls[i].estado, "%s, gravação %d (%s)" % [v, i + 1, ls[i].estado.mapa])
		var fins := ls.filter(func(l): return l.fim)
		for l in fins: if l != fins[-1]: await _seguir(l, 1, v)
		if fins.size(): await _seguir(fins[-1], 99, v); await _tela(fins[-1].estado, v)
	for x in erros: printerr("FALHOU  ", x)
	print("%s: %d conferências certas, %d erradas" % [", ".join(quais), ok, erros.size()])
	SomSeguro.soltar(self); quit(1 if erros.size() else 0)

func _ler(v: String) -> Array:
	return Array(FileAccess.get_file_as_string("res://testes/salvos/%s.jsonl" % v).split("\n", false)).map(func(l): return JSON.parse_string(l))
## O mesmo caminho do jogo: de_dados, acertar, montar.
func _robo(d: Dictionary) -> Robo:
	var es := Estado.de_dados(d.duplicate(true))
	if es == null: return null
	var r := Robo.new(5, es); r.m.acertar(); r.m.montar(); return r

func _abrir(d: Dictionary, onde: String) -> void:
	var r := _robo(d)
	if r == null: e(false, onde + ": não abre"); return
	_vivo(r.m, onde)
	for id in r.m.e.grupo + r.m.e.reserva: e(Gente.HEROIS.has(id) and r.m.e.vida.has(id), "%s: herói %s" % [onde, id])
	var teve := 16 + int(d.nivel) * 4 # a vida que o nível dava até a 0.4.0, mais o que os adereços no bolso davam a cada um
	for id in Vestir.ANTES: if d.itens.get(id, 0) > 0: teve += Vestir.ANTES[id]
	if not d.has("riscos"): for id in r.m.e.grupo: e(r.m.e.vida_max(id) - Gente.HEROIS[id].vida >= teve, "%s: %s voltou mais fraco, %d de vida" % [onde, id, r.m.e.vida_max(id)])
	for id in r.m.e.itens: e(Itens.TODOS.has(id), "%s: item %s não existe mais" % [onde, id])
	for id in r.m.e.memorias: e(Memorias.TODAS.has(id), "%s: memória %s não existe mais" % [onde, id])
	for id in r.m.e.codice: e(Bichos.TODOS.has(id), "%s: encontro %s não existe mais" % [onde, id])
	for id in r.m.e.missoes: e(Missoes.TODAS.has(id) and (r.m.e.missoes[id] == "feita" or Missoes.TODAS[id].passos.has(r.m.e.missoes[id])), "%s: missão %s, passo %s" % [onde, id, r.m.e.missoes[id]])
	for k in r.m.e.descanso: r.m.e.set(k, r.m.e.descanso[k])
	r.m.montar(); _vivo(r.m, onde + ", depois de cair")
func _vivo(m: Mundo, onde: String) -> void:
	var c = m.coisa_em(m.aqui())
	e(m.livre(m.aqui()) or c != null and c.tipo in ["porta", "portao"], "%s: preso em %s %s" % [onde, m.e.mapa, m.aqui()])
	e(m.coisas.any(func(x): return m.ativa(x) and x.tipo in ["porta", "gatilho", "objeto", "npc"] and m.caminho(Vector2i(x.x, x.y)) != null), "%s: sem saída em %s" % [onde, m.e.mapa])

func _seguir(l: Dictionary, quantos: int, v: String) -> void:
	var r := _robo(l.estado); var i := Percurso.TRECHOS.find(l.trecho)
	if r == null or i < 0: e(false, "%s: trecho %s" % [v, l.trecho]); return
	for t in Percurso.TRECHOS.slice(i + 1, i + 1 + quantos):
		await Percurso.trecho(r, t)
		e(r.falhas.is_empty(), "%s, salvo no fim de %s, jogando %s: %s" % [v, l.trecho, t, r.falhas])
		if r.falhas.size(): return

func _tela(d: Dictionary, v: String) -> void:
	var pr: Principal = load("res://cena/principal.tscn").instantiate(); root.add_child(pr); await process_frame
	await pr.jogar(3, Estado.de_dados(d.duplicate(true)))
	pr.abrir_caderno(); await process_frame; await process_frame
	e(pr.aberto is Caderno, v + ": o caderno não abriu")
	if pr.aberto is Caderno:
		var bs: Array = pr.aberto.botoes; e(bs.size() >= 3, v + ": caderno sem páginas")
		for b in bs: if b.visible and not b.disabled: b.grab_focus(); await process_frame; e(pr.aberto.corpo.get_child_count() > 0, "%s: página %s vazia" % [v, b.text])
	pr.free(); await process_frame

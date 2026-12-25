extends SceneTree
## A trilha: arquivos inteiros e sem sobra, camadas do mesmo tamanho, e o maestro reagindo ao jogo de verdade.
## Uso: godot --headless --fixed-fps 60 --path . -s testes/musica.gd
var certas := 0
var erradas := 0
func e(ok: bool, texto: String) -> void:
	if ok: certas += 1
	else: erradas += 1; print("FALHOU  ", texto)
func _init() -> void: _ir.call_deferred()
func espera(q: int) -> void: for i in q: await process_frame

func chegou() -> void: ## a leitura é de verdade, os quadros do teste não
	while not Som.maestro._vem.is_empty(): OS.delay_msec(2); await process_frame
func _ir() -> void:
	SomSeguro.ligar(self); arquivos()
	var pr: Principal = load("res://cena/principal.tscn").instantiate(); root.add_child(pr); await process_frame
	var r := Robo.new(5); await Percurso.trecho(r, Percurso.TRECHOS[0]); await pr.jogar(3, r.m.e); await chegou(); await espera(30)
	var x := Som.maestro; var m := pr.m
	e(x.agora != null and x.agora.nome == Som.do_lugar(m), "a música do lugar não é a que toca")
	e(x.agora.tocador.playing, "a música do lugar não está tocando")
	m.e.bandeiras.somou = 1; e(x.alvo("una") > 0.5, "a Una não aparece depois da soma")
	m.e.bandeiras.unaCalada = 1; e(x.alvo("una") == 0.0, "a Una calada continua assobiando"); m.e.bandeiras.erase("unaCalada")
	m.e.vigilancia = 0; var a := x.alvo("perigo"); m.e.vigilancia = 90; e(x.alvo("perigo") > a + 0.5, "o perigo não sobe com a vigilância"); m.e.vigilancia = 0
	# voltar de onde parou
	Som.musica("vila", 0.05); await chegou(); await espera(240); Som.musica("casa", 0.05); await chegou(); await espera(20); Som.musica("vila", 0.05); await chegou()
	var comp: float = 60.0 / Maestro.partituras.vila.bpm * Maestro.partituras.vila.tempos
	e(x.paradas.has("vila") and x.agora.nome == "vila", "a vila não voltou"); await chegou(); await espera(60)
	e(x.mesas.size() == 1, "sobrou música tocando por baixo: %d" % x.mesas.size()); e(comp > 0.5, "compasso sem tamanho")
	Som.musica("silencio", 0.05); await chegou(); await espera(10); e(x.agora == null and x.mesas.is_empty(), "o silêncio toca alguma coisa")
	await chegou(); await espera(5)
	Som.musica(Som.do_lugar(m), 0.05); await chegou(); await espera(3); x.agora.tempo = 1.0; e(x.alvo("melodia") == 1.0, "a melodia não toca na primeira volta")
	x.agora.tempo = Maestro.partituras[x.agora.nome].dura * 2.5; e(x.alvo("melodia") == 0.0, "a melodia não descansa na terceira volta"); x.agora.tempo = 0.0
	# a fogueira se ouve de perto e some de longe
	m.e.mapa = "acampamento"; m.montar(); pr.mudou_mapa(); await chegou(); await espera(5)
	var fontes: Array = pr.palco.pilha.get_children().filter(func(q): return q is Fontes and not q.is_queued_for_deletion()); e(fontes.size() == 1, "o mapa não tem as suas fontes de som")
	var fogo: Array = m.coisas.filter(func(c): return c.get("visual", "") == "fogueira")
	pr.palco.eu.position = Palco.pe(fogo[0].x, fogo[0].y) + Vector2(40, 0); await chegou(); await espera(60)
	e(fontes[0].tocam.has("fogueira") and fontes[0].tocam.fogueira.get_meta("agora") > 0.5, "a fogueira não estala de perto")
	pr.palco.eu.position += Vector2(900, 0); await chegou(); await espera(90); e(fontes[0].tocam.fogueira.get_meta("agora") < 0.01, "a fogueira se ouve do outro lado do mapa")
	# as pegadas assobiam dentro da escala da música
	Som.musica("vila", 0.05); await chegou(); var fv: Dictionary = Maestro.partituras.vila
	for g in Pegadas.TEMA: e((roundi(12.0 * log(x.grau(g)) / log(2.0)) - int(fv.tom) % 12 + 24) % 12 in fv.escala.map(func(q): return int(q)), "a pegada do grau %d desafina" % g)
	# o vidro de botões chacoalha em quem anda, menos no Treze
	var ve := Estado.new(); ve.itens.vidroBotoes = 1; ve.zerados = 20; var kk := Som._k
	ve.vestidos.vidroBotoes = "treze"; Som.vidro(ve); e(Som._k == kk, "o Treze segura o vidro com as duas mãos")
	ve.vestidos.vidroBotoes = "voce"; Som.vidro(ve); e(Som._k != kk, "o vidro anda calado")
	# os golpes tocam junto: cada bala vira uma nota do acorde
	Som.musica("lutaImpar", 0.05); await chegou(); await espera(2); var ac: Array = x.acorde().map(func(q): return int(q) % 12)
	for i in 7: var nota := roundi(12.0 * log(GolpesSom._altura(i)) / log(2.0)); e(nota % 12 in ac, "o golpe %d sai do acorde: %d em %s" % [i, nota, ac])
	Som.musica("silencio", 0.05); await espera(10)
	var go := Golpes.new([{ "uid": 1, "tipo": "dado", "valor": 8 }, { "uid": 2, "tipo": "fiscalTres", "valor": 3 }], 3); var gs := GolpesSom.new(go); root.add_child(gs); var linha := false
	for i in 200: go.passo(1.0 / 60.0, Vector2.ZERO); linha = linha or go.linhas.any(func(l): return l.get("desceu", false)); await process_frame
	e(gs._i > 0, "as balas não tocam nada"); e(linha, "a régua desce calada"); gs.queue_free(); Som.musica(Som.do_lugar(m), 0.05)
	# na luta, cada companheiro de pé toca o seu
	await m.entrar_no_grupo("cinco")
	m.batalhar(["oito"]); await chegou(); await espera(120)
	var h = pr.luta.b.heroi("cinco"); e(x.agora.nome == Som.briga(m.mapa()), "a música da luta não entrou")
	e(x.alvo("cinco") == 1.0, "o Cinco de pé não toca"); h.vida = 1; e(x.alvo("aperto") == 1.0, "ninguém percebe que o Cinco está por um fio")
	h.vida = 0; e(x.alvo("cinco") == 0.0, "o Cinco caído continua tocando"); await chegou(); await espera(120)
	e(x.agora.niveis[x.agora.camadas.find("cinco")] < 0.05, "a viola não sumiu da mistura")
	e(x.alvo("virada") == 0.0, "a virada começa cedo demais"); pr.luta.b.inimigos[0].valor = N.de(2); e(x.alvo("virada") == 1.0, "o chefe pela metade e a música não vira")
	pr.luta.b.fim = "vitoria"; await chegou(); await espera(20); e(x.agora == null, "a luta acabou e a música continua")
	print("%d conferências certas, %d erradas" % [certas, erradas]); SomSeguro.soltar(self); quit(1 if erradas else 0)

func arquivos() -> void:
	var esperados := {}
	for n in Maestro.partituras:
		var f: Dictionary = Maestro.partituras[n]; var tams := []
		for c in f.camadas:
			var q := "m_%s.ogg" % n if f.camadas.size() == 1 else "m_%s__%s.ogg" % [n, c]; esperados[q] = true
			if not ResourceLoader.exists("res://som/" + q): e(false, "falta " + q); continue
			tams.append((load("res://som/" + q) as AudioStream).get_length())
		e(tams.size() > 0 and tams.max() - tams.min() < 0.001, "%s: camadas de tamanhos diferentes %s" % [n, tams])
		e(absf(tams.max() - f.dura) < 0.05, "%s: dura %.2f e a partitura diz %.2f" % [n, tams.max(), f.dura])
	for q in DirAccess.get_files_at("res://som"):
		if q.begins_with("m_") and q.ends_with(".ogg"): e(esperados.has(q), "arquivo que nenhuma música usa: " + q)
	for lugar in Som.BRIGAS: e(Maestro.existe(Som.BRIGAS[lugar]), "luta de %s sem música" % lugar)
	for n in Som.MUDA: e(Maestro.existe(n) and Maestro.existe(Som.MUDA[n][1]), "troca de música sem arquivo: " + n)

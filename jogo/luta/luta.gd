class_name Luta
extends Control
## A tela de luta. Inimigos à esquerda, grupo à direita: a cena se lê como uma conta, inimigo − herói = resultado.

signal acabou
signal escolheu(oque)
var b: Batalha
var op := {}
var p: Dictionary
var casa: Principal
var inim := {} ## uid → Lugar
var her := {} ## id → Lugar
var coisa: Sprite2D = null ## ou o que está sendo levado, quando não é gente
var preso: Lugar = null ## quem está sendo arrastado para fora (dados/empreitadas.gd)
var fundo := Fundo.new()
var arena := Control.new()
var mesa := PanelContainer.new()
var linha_op := HFlowContainer.new()
var linha_gav := HFlowContainer.new() ## o que há na gaveta aberta, numa linha só dela
func _ops() -> Array: return linha_op.get_children() + linha_gav.get_children()
var linha_sinal := HBoxContainer.new()
var linha_mais := HBoxContainer.new()
var quem := Estilo.rotulo("", 23, Estilo.TINTA, Estilo.titulo())
var tinta := Tinteiro.new()
var faixa := Estilo.rotulo("", 58, Color.WHITE, Estilo.titulo())
var placa := PlacaCrivo.new()
var dica := PanelContainer.new()
var dica_t := Estilo.rico("", 22)
var atual := "" ## herói da vez
var conta := {} ## operando escolhido
var foco_sinal := ""
var modo := "" ## "" animando, "acao" escolhendo sinal, "alvo" escolhendo inimigo
var robo := false ## joga sozinha (testes de tela)
var alvo_robo := 0
var piloto := Callable() ## robô que também joga a esquiva

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	fundo.p = p; fundo.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(fundo)
	var ce := Cenario.new(); ce.p = p; ce.regiao = op.get("regiao", "").trim_suffix("_dentro"); ce.dentro = op.get("dentro", false); ce.set_anchors_and_offsets_preset(PRESET_FULL_RECT); fundo.add_child(ce)
	arena.set_anchors_and_offsets_preset(PRESET_FULL_RECT); arena.mouse_filter = MOUSE_FILTER_IGNORE; add_child(arena)
	_montar_mesa()
	add_child(faixa); faixa.set_anchors_and_offsets_preset(PRESET_CENTER_TOP); faixa.grow_horizontal = GROW_DIRECTION_BOTH; faixa.offset_top = 34; faixa.modulate.a = 0; faixa.pivot_offset = Vector2(0, 40)
	faixa.add_theme_constant_override("outline_size", 26); faixa.add_theme_color_override("font_outline_color", Color(p.tinta))
	placa.position = Vector2(26, 0); add_child(placa)
	dica.add_theme_stylebox_override("panel", Estilo.caixa(Color("#fff3c4"), 12, 5, 4, 14)); dica.mouse_filter = MOUSE_FILTER_IGNORE; add_child(dica)
	dica_t.custom_minimum_size.x = 510; dica.add_child(dica_t); dica.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT); dica.grow_horizontal = GROW_DIRECTION_BEGIN; dica.offset_left = -26; dica.offset_right = -26; dica.offset_top = 20; dica.visible = false
	for h in b.herois:
		var g: Dictionary = Vestir.heroi(casa.m.e, h.id).merged({ "valor": h.valor }, true)
		var l := Lugar.new(); l.dados = h; l.heroi = true; l.luta = self
		l.gente = Pessoa.criar(g, p, 168); l.gente.olhar = Vector2(-1, 0); her[h.id] = l; arena.add_child(l)
	for i in b.inimigos: _por_inimigo(i)
	if b.empreitada.has("coisa"):
		for l in her.values(): l.gente.veste = Array(l.gente.veste).filter(func(x): return x != b.empreitada.coisa) # já está na mão deles
		coisa = Sprite2D.new(); coisa.texture = Arte.svg("solta " + b.empreitada.coisa, Arte.veste_atras(b.empreitada.coisa, p.tinta), Rect2(-60, -30, 120, 150)); coisa.scale = Vector2.ONE * 1.25 / Arte.ESC; coisa.offset = Vector2(0, -70); arena.add_child(coisa)
	if b.empreitada.has("preso"):
		preso = Lugar.new(); preso.dados = Gente.PESSOAS[b.empreitada.preso].merged({ "vivo": false, "valor": N.de(Gente.PESSOAS[b.empreitada.preso].valor) }, true); preso.luta = self; preso.disabled = true
		preso.gente = Pessoa.criar(preso.dados, p, 136); preso.gente.olhar = Vector2(1, 0); preso.gente.humor = "triste"; arena.add_child(preso)
	var elo := Elo.new(); elo.luta = self; arena.add_child(elo)
	_arrumar(false)
	resized.connect(func(): _arrumar(false))
	# só fala com quem ficou parado olhando para a mesa: o resto se descobre pelo que aparece em cima do inimigo
	if op.get("tutorial", "") == "menos": _se_hesitar("O número é a vida dele, a força dele e o nome dele. Escolha *−* para tirar o seu valor do valor dele. Se chegar a *0*, acabou.")
	elif op.get("tutorial", "") == "igual": _se_hesitar("Você é *2*. Ele é *8*. Tire de dois em dois até ele ficar igual a você, e então mostre o *=*.")
	if op.has("chefe") and not b.inimigos.is_empty(): Efeitos.chefe(fundo, b.inimigos[0].nome, Color(inim[b.inimigos[0].uid].gente.cor), Color(p.tinta))
	_rodar.call_deferred()

## Nada para apertar agora: só animação.
func assistindo() -> bool: return modo == "" and not em_caixa and not mirando
var mirando := false

## Devolve o foco a um botão da mesa, depois de uma pausa.
func focar() -> void:
	if modo == "alvo":
		for l in inim.values(): if l.focus_mode == FOCUS_ALL: l.grab_focus(); return
	for x in linha_sinal.get_children(): if not x.disabled: x.grab_focus(); return

const HESITA := 9.0
func _se_hesitar(t: String) -> void:
	if robo: return
	var ha := 0.0
	while is_inside_tree() and b.fim == "" and ha < HESITA:
		await get_tree().process_frame
		if not is_inside_tree(): return
		ha = ha + get_process_delta_time() if modo == "acao" else 0.0
	if is_inside_tree() and b.fim == "": _dizer_dica(t)
func _dizer_dica(t: String) -> void: dica_t.text = Estilo.realce(t); dica.visible = true

# ---------- montagem ----------
func _montar_mesa() -> void:
	add_child(mesa); mesa.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE); mesa.offset_left = 24; mesa.offset_right = -30; mesa.offset_top = -218; mesa.offset_bottom = -22; mesa.grow_vertical = GROW_DIRECTION_BEGIN
	mesa.add_theme_stylebox_override("panel", Estilo.caixa(Estilo.PAPEL, 16, 7, 5, 16))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); mesa.add_child(v)
	var cima := HBoxContainer.new(); cima.add_theme_constant_override("separation", 18); v.add_child(cima)
	cima.add_child(quem); quem.custom_minimum_size.x = 190; quem.clip_text = true
	linha_op.add_theme_constant_override("h_separation", 10); linha_op.add_theme_constant_override("v_separation", 8); linha_op.size_flags_horizontal = SIZE_EXPAND_FILL; cima.add_child(linha_op)
	cima.add_child(tinta); tinta.size_flags_vertical = SIZE_SHRINK_CENTER; tinta.size_flags_horizontal = SIZE_EXPAND | SIZE_SHRINK_END; linha_op.size_flags_stretch_ratio = 30
	# a gaveta aberta tem uma linha só dela, na largura toda da mesa, alinhada com as contas de cima
	var recuo := MarginContainer.new(); recuo.add_theme_constant_override("margin_left", 208); recuo.add_child(linha_gav); v.add_child(recuo)
	linha_gav.add_theme_constant_override("h_separation", 10); linha_gav.add_theme_constant_override("v_separation", 8)
	linha_gav.visibility_changed.connect(func(): recuo.visible = linha_gav.visible); recuo.visible = false
	var baixo := HBoxContainer.new(); baixo.add_theme_constant_override("separation", 26); v.add_child(baixo)
	linha_sinal.add_theme_constant_override("separation", 12); baixo.add_child(linha_sinal); linha_sinal.size_flags_horizontal = SIZE_EXPAND_FILL
	linha_mais.add_theme_constant_override("separation", 10); baixo.add_child(linha_mais); linha_mais.size_flags_vertical = SIZE_SHRINK_CENTER
	mesa.modulate.a = 0

func _por_inimigo(i: Dictionary) -> void:
	var l := Lugar.new(); l.dados = i; l.luta = self
	l.gente = Pessoa.criar(i, p, 200 if not op.has("chefe") or i.resto else 226); l.gente.olhar = Vector2(1, 0); l.gente.humor = "" if i.resto else "bravo"
	inim[i.uid] = l; arena.add_child(l)
	l.pressed.connect(func(): if modo == "alvo": escolheu.emit({ "t": "alvo", "uid": i.uid }))

func _arrumar(anima := true) -> void:
	var w := size.x if size.x > 0 else 1280.0
	var base := (size.y if size.y > 0 else 720.0) - maxf(maxf(320.0, mesa.get_combined_minimum_size().y + 124), 366.0 if em_caixa else 0.0)
	var v := inim.values().filter(func(l): return l.dados.vivo)
	var xs: Array = [[0.28], [0.18, 0.4], [0.12, 0.28, 0.44], [0.09, 0.21, 0.33, 0.45]][clampi(v.size() - 1, 0, 3)]
	for k in v.size(): v[k].mover(Vector2(w * xs[k], base - (34 if k % 2 else 0)), anima)
	var hs := her.values()
	var hx: Array = [[0.76], [0.69, 0.86], [0.63, 0.77, 0.91], [0.56, 0.68, 0.8, 0.92]][hs.size() - 1]
	for k in hs.size(): hs[k].mover(Vector2(w * hx[k], base - (28 if k % 2 else 0)), anima)
	if preso != null or coisa != null: # do meio da sala até a porta, um passo por vez
		var passo: float = [[0.5, 0.4, 0.12, -0.2], [0.513, 0.29, 0.07, -0.2], [0.54, 0.36, 0.03, -0.2]][clampi(v.size() - 1, 0, 2)][mini(b.puxado, 3)]
		if preso != null: preso.mover(Vector2(w * passo, base + 6), anima)
		elif anima: create_tween().tween_property(coisa, "position", Vector2(w * passo, base + 6), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		else: coisa.position = Vector2(w * passo, base + 6)
	# tela cheia de gente: cada um encolhe até caber no seu pedaço de chão
	for q in [[v, xs], [hs, hx]]:
		var vao: float = w * (q[1][1] - q[1][0] if q[1].size() > 1 else 0.3) * 1.0
		for l in q[0]: l.caber(minf(1.0, vao / maxf(1.0, l.gente._f.larg * l.gente.escala())), anima)

# ---------- a vez do grupo ----------
func _rodar() -> void:
	await casa.espera(0.55)
	for i in b.vivos():
		var f: String = "viu_" + i.get("tipo", "")
		if i.get("apresenta", "") != "" and (i.has("volta") or not casa.m.v(f)): casa.m.e.bandeiras[f] = 1; await inim[i.uid].dizer(i.apresenta, robo); break
	if b.empreitada.has("falas"): await _recado(b.empreitada.falas[0])
	if b.boato.size(): await inim[b.boato.uid].dizer(b.boato.texto, robo)
	await _chegar_batendo()
	while b.fim == "":
		await _vez_do_grupo()
		if b.fim != "": break
		_mesa(false)
		await _animar(b.sortear())
		await casa.espera(0.2)
		var pancadas = await _esquivar()
		em_acao = pancadas != null; await _animar(b.passar(pancadas, pegos)); pegos = {}; em_acao = false
	_mesa(false); dica.visible = false
	await casa.espera(0.55)
	acabou.emit()

## Fora da sua vez a mesa desce e deixa só a beirada, com a tinta: quem pede atenção é a cena.
var mesa_baixa := 0.0: set = _baixar
func _baixar(v: float) -> void:
	mesa_baixa = v; var d: float = v * maxf(0.0, mesa.size.y - 34)
	mesa.offset_top = -218 + d; mesa.offset_bottom = -22 + d
	for x in [quem, linha_op, linha_gav]: x.modulate.a = 1.0 - v
func _mesa(sim: bool) -> void:
	var w := create_tween(); w.tween_property(mesa, "modulate:a", 1.0, 0.15)
	w.parallel().tween_property(self, "mesa_baixa", 0.0 if sim else 1.0, 0.22).set_trans(Tween.TRANS_BACK if sim else Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if not sim:
		modo = ""
		for x in _ops() + linha_sinal.get_children() + linha_mais.get_children(): if x is Button: x.disabled = true; x.release_focus()
		_prever("")

func _vez_do_grupo() -> void:
	_abriu = _relogio; _surda = _abriu + SOBE
	while b.fim == "" and not b.todos_agiram():
		var h = b.heroi(atual)
		if h == null or h.agiu or h.vida <= 0: atual = b.de_pe().filter(func(x): return not x.agiu)[0].id
		conta = { "heroi": atual }; ks = b.crivos(); placa.ks = ks
		if ks.is_empty() and b.juros > 0: placa.titulo = "JUROS DE %d" % b.juros; placa.legenda = "no fim da rodada, toda dívida cresce"
		elif ks.is_empty(): placa.titulo = ""
		_encher(); _mesa(true); modo = "acao"
		var r: Dictionary = await _pedir()
		var res := {}
		match r.t:
			"operar":
				var a := conta.duplicate(); a.sinal = r.sinal
				var alvos := b.vivos().filter(func(i): return b.prever(a.merged({ "alvo": i.uid })).ok)
				if alvos.is_empty(): Som.toque("nao"); continue
				var uid: int = alvos[0].uid
				if b.vivos().size() > 1:
					uid = await _escolher_alvo(alvos)
					if uid < 0: continue
				a.alvo = uid; res = b.agir(a)
				if a.has("parceiro") and res.ok: casa.m.e.bandeiras["sabeConluio"] = 1
			"igualar":
				var u: Array = b.vivos().filter(func(i): return b.iguais(i.uid).size() > 0)
				if u.is_empty(): continue
				var uid: int = u[0].uid
				if u.size() > 1:
					uid = await _escolher_alvo(u)
					if uid < 0: continue
				res = b.igualar(uid)
			"respirar": res = b.respirar(atual)
			"levantar": res = b.levantar(atual, r.quem)
			"item": res = b.usar(atual, r.id, Itens.TODOS[r.id])
			"trocar":
				var livres := b.de_pe().filter(func(x): return not x.agiu); var k := 0
				for x in livres.size(): if livres[x].id == atual: k = x
				atual = livres[(k + 1) % livres.size()].id; Som.toque("foco"); continue
			"heroi": atual = r.id; Som.toque("foco"); continue
			"passar":
				for x in b.herois: x.agiu = true
				continue
			"fugir": res = b.fugir()
		if res.is_empty() or not res.ok: Som.toque("nao"); continue
		_mesa(false)
		await _animar(res.eventos)

## O que se passa fora da briga: diz quem está preso, ou o primeiro de vocês que estiver de pé.
func _recado(texto: String) -> void:
	if preso != null: await preso.dizer(texto, robo); return
	for id in b.empreitada.quem:
		if her.has(id) and b.heroi(id).vida > 0: await her[id].dizer(texto, robo); return

## Alguém ouviu a briga. O apito diz sozinho a que distância está.
func _apito(perto: bool) -> void:
	# quem joga sem som também percebe: todo mundo olha para o mesmo lado, e o apito se escreve na beirada
	var l := Estilo.rotulo("FIIIU!" if perto else "fiiiu", 54 if perto else 30, Color.WHITE, Estilo.titulo()); l.add_theme_constant_override("outline_size", 20 if perto else 12); l.add_theme_color_override("font_outline_color", Color(p.tinta))
	arena.add_child(l); l.reset_size(); l.position = Vector2(18, 92); l.pivot_offset = l.size / 2; l.rotation = -0.12
	var t := l.create_tween(); t.tween_property(l, "position:x", 46.0 if perto else 30.0, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); t.tween_property(l, "modulate:a", 0.0, 0.4); t.tween_callback(l.queue_free)
	for x in inim.values() + her.values(): x.gente.olhar = Vector2(-1, -0.2)
	Som.toque("apito", 1.0 if perto else 0.8, 1.0 if perto else 0.4); await casa.espera(0.5)
	if perto: Som.toque("apito", 1.15); casa.tremer(3); await casa.espera(0.3)
	for x in inim.values(): x.gente.olhar = Vector2(1, 0)
	if casa.m.v("ouviuApito"): return
	casa.m.e.bandeiras.ouviuApito = 1
	for id in ["una", "cinco", "voce"]:
		var dentro: bool = id == "una" and casa.m.v("unaVoz") and not casa.m.v("unaCalada") and her.has("voce")
		if (dentro or her.has(id)) and b.heroi("voce" if dentro else id).vida > 0: await her["voce" if dentro else id].dizer(Ronda.OUVIU[id], robo, dentro); return

## Tem gente que não espera a vez: antes da primeira conta, uma esquiva curta só com quem tem pressa.
func _chegar_batendo() -> void:
	if not casa.m.v("sabeDesviar") or not b.largar(): return
	for i in b.vivos():
		var f: String = "pressa_" + i.get("tipo", "")
		if i.uid in b.correndo and not casa.m.v(f): casa.m.e.bandeiras[f] = 1; i.intencao.fala = i.pressa
	_mesa(false)
	var pancadas = await _esquivar()
	em_acao = pancadas != null; await _animar(b.chegada(pancadas, pegos)); pegos = {}; em_acao = false

## A vez deles: a mesa sai, a caixa entra. Devolve quantas pancadas cada um acertou, ou null se o ataque é automático.
func _esquivar():
	var at := b.atacantes()
	if at.is_empty() or robo and not piloto.is_valid() or casa.ajustes.esquiva == false: return null
	mesa.visible = false; dica.visible = false; em_caixa = true; _arrumar()
	var calado := await _clima_novo()
	for i in vivos_com_fala(): calado = false; await inim[i.uid].dizer(i.intencao.fala, robo)
	var c := Caixa.new(); c.p = p; c.robo = robo; c.piloto = piloto
	var alvo = b.heroi(at[0].alvo)
	if alvo == null or alvo.vida <= 0: alvo = b.de_pe()[0]
	c.g = Golpes.new(at, 0, _dentro_da_caixa(alvo, c))
	if not _dizem_juntos.is_empty():
		var bando := Testemunhas.bando(_dizem_juntos); casa.m.e.bandeiras["juntos_" + bando] = 1
		await inim[_dizem_juntos.uid].dizer(Testemunhas.JUNTOS[bando], robo); _dizem_juntos = {}
	elif c.g.caido != null and not casa.m.v("chao_" + c.g.caido.id):
		casa.m.e.bandeiras["chao_" + c.g.caido.id] = 1; await her[c.g.caido.id].dizer(Corpo.CHAO[c.g.caido.id], robo)
	elif calado and Corpo.FALA.has(alvo.id) and not casa.m.v("corpo_" + alvo.id): # uma novidade de cada vez
		casa.m.e.bandeiras["corpo_" + alvo.id] = 1; await her[alvo.id].dizer(Corpo.FALA[alvo.id], robo)
	c.quem = Vestir.heroi(casa.m.e, alvo.id).merged({ "valor": alvo.valor }, true)
	if "voce" in casa.m.e.grupo and casa.m.v("somou"): c.no_vidro = Gente.HEROIS.una
	c.ensina = not casa.m.v("sabeDesviar"); c.casa = casa
	c.ajuda = [0, mini(3, op.get("caiu", 0)), 3][casa.ajustes.una]
	if "una" in casa.m.e.grupo or casa.m.v("somou") and not casa.m.v("unaCalada"): c.una_cara = Gente.HEROIS.una
	if c.g.caido != null: c.caido = Vestir.heroi(casa.m.e, c.g.caido.id).merged({ "valor": b.heroi(c.g.caido.id).valor }, true)
	add_child(c); c.position = Vector2((size.x - c.size.x) / 2, size.y - c.size.y - 34)
	await c.fim
	if c.dela.acabou(): casa.m.e.bandeiras["sabeDesviar"] = 1
	if c.dela.aprendeu.get("fecha", false): casa.m.e.bandeiras["sabeFecha"] = 1
	if c.dela.aprendeu.has("vidro"): casa.m.e.bandeiras["sabeVidro"] = 1
	c.queue_free(); mesa.visible = true; em_caixa = false; _arrumar()
	pegos = c.g.pegos
	if c.g.ergueu != "": await _animar(b.erguer(c.g.ergueu, alvo.id))
	if pegos.size(): casa.m.e.bandeiras["conheceIgual"] = 1
	if c.g.pegou_gota: b.pingo(); tinta.tem = b.tinta
	return c.g.acertos
## Na primeira luta num lugar que também briga, alguém do grupo repara.
func _clima_novo() -> bool:
	var c: String = op.get("clima", ""); var m: Mundo = casa.m
	if c == "" or m.v("clima_" + c): return true
	m.e.bandeiras["clima_" + c] = 1
	for f in Clima.TODOS[c]:
		var una: bool = f[0] == "una"; var quem: String = "voce" if una else f[0]
		if una and (not m.v("unaVoz") or m.v("unaCalada")) or not her.has(quem) or b.heroi(quem).vida <= 0: continue
		await her[quem].dizer(f[1], robo, una); return false
	return true
var _dizem_juntos := {}
var pegos := {} ## os pedaços iguais que alguém guardou nesta esquiva
## O que a história já trouxe para dentro da caixa: o pedaço igual a você, a voz da Una, o jeito de se separar dela.
func _dentro_da_caixa(alvo: Dictionary, c: Caixa) -> Dictionary:
	var q := { "corpo": alvo.id, "clima": op.get("clima", ""), "curta": b.correndo.size() > 0, "moldura": b.atacantes().map(func(a): return a.get("moldura", "")).reduce(func(x, y): return x if x != "" else y, "") }; var m: Mundo = casa.m; var voce: bool = alvo.id == "voce"
	if voce and m.v("somou") and "voce" in m.e.grupo: c.una = 0 if m.v("unaCalada") else 2 if m.v("unaVoz") else 1
	c.dentro.mente = bool(m.v("unaMente"))
	q.soltar = c.una == 2 and bool(m.v("sabeSoltar"))
	if q.moldura != "": return q # um aperto de cada vez
	if b.no_chao() != "" and b.correndo.is_empty(): q.caido = b.no_chao(); return q
	if c.una == 2 and not m.v("sabeSoltar"):
		m.e.bandeiras["sabeSoltar"] = 1; q.soltar = true; q.porta = "aula"
	elif q.soltar and b.dado.randf() < 0.5 and b.atacantes().any(func(a): return N.par(a.valor) and absi(a.valor.x) >= 10): q.porta = "sim"
	var par := b.dupla(); var nova: bool = par.size() > 0 and not m.v("juntos_" + Testemunhas.bando(par[0]))
	if par.size() and not q.has("porta") and (nova or b.dado.randf() < 0.45):
		q.juntos = [par[0].uid, par[1].uid, par[0].valor, par[1].valor, alvo.valor if b.pode_igualar and m.v("conheceIgual") else null]; if nova: _dizem_juntos = par[0]
	elif not q.has("porta") and b.pode_igualar and (m.v("conheceIgual") and b.dado.randf() < 0.4 or not m.v("conheceIgual") and voce):
		var de := b.parente(alvo)
		if not de.is_empty(): q.parente = de.merged({ "persegue": not m.v("conheceIgual") })
	return q
var _falou := {} ## uid -> a última rodada em que falou antes de atacar
## Um fala por rodada, e a vez passa: vai quem falou há mais tempo.
func vivos_com_fala() -> Array:
	var falam := b.vivos().filter(func(i): return not i.perde_vez and i.intencao.get("t", "") == "atacar" and b.corre(i) and i.intencao.get("fala", "") != "")
	falam.sort_custom(func(x, y): return _falou.get(x.uid, -1) < _falou.get(y.uid, -1))
	if falam.size(): _falou[falam[0].uid] = b.rodada
	return falam.slice(0, 1)

func _pedir() -> Dictionary:
	if robo: return await _pedir_robo()
	var r: Dictionary = await escolheu
	while _sem_querer(): r = await escolheu
	return r

## A mesa volta depois da vez deles, e quem ainda aperta para desviar ou passar uma fala não gasta a rodada: só vale depois que ela subiu.
const SOBE := 0.26
var _abriu := 0.0; var _surda := 0.0; var _relogio := 0.0
func _process(d: float) -> void: _relogio += d
func _sem_querer() -> bool:
	var t := _relogio
	if t >= _surda or t - _abriu > 1.5: return false
	if not ["confirmar", "ui_accept"].any(func(a): return Input.is_action_pressed(a) or Input.is_action_just_released(a)): return false # número ou mouse é escolha
	_surda = t + SOBE; return true
func _pedir_robo() -> Dictionary:
	await casa.espera(0.05)
	if piloto.is_valid(): b.apego = 60.0
	var j := b.melhor_jogada()
	alvo_robo = j.get("alvo", j.get("acao", {}).get("alvo", 0))
	if j.t == "operar":
		conta = { "heroi": j.acao.heroi }
		for k in ["vestigio", "parceiro", "interno", "una"]: if j.acao.has(k): conta[k] = j.acao[k]
		return { "t": "operar", "sinal": j.acao.sinal }
	if j.t in ["respirar", "levantar"]: atual = j.heroi
	return j

func _escolher_alvo(lista: Array) -> int:
	if robo: return alvo_robo
	modo = "alvo"
	var bs := []
	for i in lista: var l: Lugar = inim[i.uid]; l.focus_mode = FOCUS_ALL; l.disabled = false; bs.append(l)
	for k in bs.size(): bs[k].focus_neighbor_left = bs[k - 1].get_path(); bs[k].focus_neighbor_right = bs[(k + 1) % bs.size()].get_path()
	bs[0].grab_focus()
	var r = await escolheu
	for l in bs: l.focus_mode = FOCUS_NONE; l.release_focus()
	modo = "acao"
	return r.uid if r.t == "alvo" else -1

func _unhandled_input(ev: InputEvent) -> void:
	if modo == "": return
	if ev.is_action_pressed("voltar"):
		get_viewport().set_input_as_handled()
		if modo == "alvo": escolheu.emit({ "t": "voltar" })
	elif modo == "acao" and ev is InputEventKey and ev.pressed:
		if ev.physical_keycode in [KEY_Q, KEY_TAB]: get_viewport().set_input_as_handled(); escolheu.emit({ "t": "trocar" })
		else:
			var n: int = ev.physical_keycode - KEY_1
			if n >= 0 and n < b.sinais.size(): get_viewport().set_input_as_handled(); escolheu.emit({ "t": "operar", "sinal": b.sinais[n] })

## Preenche a mesa para o herói da vez: com quanto, qual sinal, o resto.
func _encher() -> void:
	for x in _ops() + linha_sinal.get_children() + linha_mais.get_children(): x.queue_free(); x.get_parent().remove_child(x)
	var h = b.heroi(atual)
	quem.text = h.nome
	tinta.max_ = b.tinta_max; tinta.tem = b.tinta; tinta.gasta = 0
	for id in her: her[id].da_vez = id == atual
	var todos := b.operandos(atual)
	var tantos := { "parceiro": todos.filter(func(o): return o.has("parceiro")).size(), "vestigio": todos.filter(func(o): return o.has("vestigio")).size() }
	# quando há contas demais para caber, conluio e vestígios viram gavetas
	var gavetas: bool = tantos.parceiro + tantos.vestigio > 4
	var junto = _primeiro_conluio(todos)
	if junto != null: gaveta = "parceiro"; gaveta_de = junto.parceiro; foco_sinal = "−"
	# com mais de um colega, a gaveta do conluio mostra um de cada vez: uma aba por colega e só as contas do escolhido
	var colegas: Array = []
	for o in todos: if o.has("parceiro") and not o.parceiro in colegas: colegas.append(o.parceiro)
	var abas: bool = gavetas and colegas.size() > 1
	if abas and not gaveta_de in colegas: gaveta_de = colegas[0]
	var viu := {}
	var conta_de := func(o: Dictionary, onde: Container) -> void:
		var k: Dictionary = { "heroi": atual }
		for q in ["vestigio", "parceiro", "interno", "una"]: if o.has(q): k[q] = o[q]
		var bt := Estilo.botao("", 21)
		bt.text = "%s = %s" % [o.rotulo, N.texto(o.valor)] if o.has("parceiro") else "a Una, 1" if o.has("una") else ("%s%s" % [N.texto(o.valor), " ×%d" % o.quantos if o.quantos > 1 else ""] if o.has("vestigio") else "com %s" % N.texto(o.valor))
		bt.set_meta("conta", k)
		bt.pressed.connect(func(): conta = k; Som.toque("confirma"); _marcar_conta(); _custos(); _focar_sinal())
		bt.focus_entered.connect(func(): conta = k; _marcar_conta(); _custos(); _prever(foco_sinal if foco_sinal in b.sinais else b.sinais[0]))
		onde.add_child(bt)
	# primeira linha: as contas simples e, se há gavetas, um botão por gaveta
	for o in todos:
		var g := "parceiro" if o.has("parceiro") else "vestigio" if o.has("vestigio") else ""
		if g != "" and not viu.has(g):
			viu[g] = true
			if gavetas:
				var ab := Estilo.botao("%s (%d)" % ["conluio" if g == "parceiro" else "vestígios", tantos[g]], 21); ab.set_meta("gaveta", g); linha_op.add_child(ab)
				ab.pressed.connect(func(): gaveta = "" if gaveta == g else g; Som.toque("foco"); _encher(); _focar_gaveta(g))
			elif g == "vestigio":
				var r := Label.new(); r.text = "vestígios"; r.add_theme_font_size_override("font_size", 19); r.add_theme_color_override("font_color", Color(Estilo.TINTA, 0.7)); r.custom_minimum_size.y = 34; r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; linha_op.add_child(r)
		if g == "" or not gavetas: conta_de.call(o, linha_op)
	# segunda linha: o que há na gaveta aberta. No conluio com mais de um colega, uma aba por colega e só as contas do escolhido
	if gavetas and gaveta in ["parceiro", "vestigio"] and tantos[gaveta] > 0:
		if gaveta == "parceiro" and abas:
			for id in colegas:
				var ab := Estilo.botao(b.heroi(id).nome, 21); ab.set_meta("aba", id); linha_gav.add_child(ab)
				var ir := func(): if gaveta_de != id: gaveta_de = id; Som.toque("foco"); _encher(); _focar_aba(id)
				ab.pressed.connect(ir); ab.focus_entered.connect(ir)
		for o in todos:
			if gaveta == "parceiro" and o.has("parceiro") and (not abas or o.parceiro == gaveta_de) or gaveta == "vestigio" and o.has("vestigio"): conta_de.call(o, linha_gav)
	linha_gav.visible = linha_gav.get_child_count() > 0
	linha_op.visible = todos.size() > 1 # sem escolha a fazer, não há botão: o nome ao lado já diz com quanto
	for s in b.sinais:
		var bs := BotaoSinal.new(); bs.sinal = s; bs.p = p; linha_sinal.add_child(bs)
		bs.pressed.connect(func(): escolheu.emit({ "t": "operar", "sinal": s }))
		bs.focus_entered.connect(func(): foco_sinal = s; _prever(s))
	if b.pode_igualar:
		var bs := BotaoSinal.new(); bs.sinal = "="; bs.p = p; bs.aceso = b.vivos().any(func(i): return b.iguais(i.uid).size() > 0); linha_sinal.add_child(bs)
		bs.disabled = not bs.aceso
		bs.pressed.connect(func(): escolheu.emit({ "t": "igualar" })); bs.focus_entered.connect(func(): foco_sinal = "="; _prever("="))
	var usa: Array = b.itens.keys().filter(func(id): return b.itens[id] > 0 and (Itens.TODOS[id].has("cura") or Itens.TODOS[id].has("tinta")))
	var no_bolso := gaveta == "bolso" and usa.size() > 0
	if not no_bolso:
		_mais("Respirar", "+%d de tinta e metade do dano" % b.folego(), { "t": "respirar" })
		for q in b.caidos(): _mais("Levantar %s (2)" % q.nome, "Gasta 2 de tinta. Volta com um terço da integridade.", { "t": "levantar", "quem": q.id })
	# com muita coisa de comer, o bolso também vira gaveta
	if no_bolso or usa.size() <= 2: for id in usa: _mais("%s ×%d" % [Itens.TODOS[id].nome, b.itens[id]], Itens.TODOS[id].sobre, { "t": "item", "id": id })
	if usa.size() > 2:
		var bo := _mais("Fechar o bolso" if no_bolso else "Bolso (%d)" % usa.size(), "O que dá para comer e beber no meio de uma briga", {})
		bo.set_meta("gaveta", "bolso"); bo.pressed.connect(func(): gaveta = "" if no_bolso else "bolso"; Som.toque("foco"); _encher(); _focar_gaveta("bolso"))
	if not no_bolso:
		if b.de_pe().filter(func(x): return not x.agiu).size() > 1: _mais("Trocar (Q)", "Passa a vez para outro do grupo", { "t": "trocar" })
		if b.pode_fugir: _mais("Fugir", "", { "t": "fugir" })
	_marcar_conta(); _custos()
	var aceso = null
	for x in linha_sinal.get_children(): if x.sinal == "=" and x.aceso: aceso = x
	if aceso == null: for x in linha_sinal.get_children(): if x.sinal == foco_sinal and not x.disabled: aceso = x
	if aceso == null and linha_sinal.get_child_count(): aceso = linha_sinal.get_child(0)
	if not robo and aceso != null: aceso.grab_focus()
	if junto != null:
		for x in _ops(): if x is Button and x.get_meta("conta", {}).get("parceiro", "") == junto.parceiro and x.get_meta("conta").interno == junto.interno: x.grab_focus()
	_arrumar()

## Nas três primeiras vezes em que dá para fazer conluio, a mesa já abre em cima do mais forte: você vê os dois ligados antes de escolher.
func _primeiro_conluio(todos: Array):
	if robo or not b.pode_conluio or casa.m.v("sabeConluio") or casa.m.v("viuConluio") >= 3: return null
	var melhor = null; var nota := 0.0
	for o in todos:
		if not o.has("parceiro"): continue
		for i in b.vivos():
			if b.iguais(i.uid).size(): return null # há coisa melhor a fazer agora
			var r := b.prever({ "heroi": atual, "parceiro": o.parceiro, "interno": o.interno, "sinal": "−", "alvo": i.uid })
			if r.ok and N.real(i.valor) - absf(N.real(r.valor)) > nota: nota = N.real(i.valor) - absf(N.real(r.valor)); melhor = o
	if melhor != null: casa.m.e.bandeiras["viuConluio"] = casa.m.v("viuConluio") + 1
	return melhor

var ks: Array = [] ## que primos o crivo vai chamar no fim desta rodada
var gaveta := "" ## "parceiro" ou "vestigio" quando há contas demais para mostrar juntas
var gaveta_de := "" ## com a gaveta do conluio aberta e mais de um colega: de quem são as contas à vista
func _focar_aba(id: String) -> void:
	for x in _ops(): if x is Button and x.get_meta("aba", "") == id: x.grab_focus()
func _focar_sinal() -> void:
	for x in linha_sinal.get_children(): if x.sinal == foco_sinal and not x.disabled: x.grab_focus(); return
	if linha_sinal.get_child_count(): linha_sinal.get_child(0).grab_focus()
func _focar_gaveta(g: String) -> void:
	for x in _ops() + linha_mais.get_children(): if x is Button and x.get_meta("gaveta", "") == g: x.grab_focus()
func _mais(t: String, sub: String, r: Dictionary) -> Button:
	var x := Estilo.botao(t, 20); x.tooltip_text = sub; linha_mais.add_child(x)
	if r.has("t"): x.pressed.connect(func(): gaveta = "" if gaveta == "bolso" else gaveta; escolheu.emit(r))
	x.focus_entered.connect(func(): foco_sinal = ""; _prever(""); tinta.gasta = -b.folego() if r.get("t", "") == "respirar" else 0)
	return x
func _marcar_conta() -> void:
	for x in _ops(): if x is Button:
		if x.has_meta("gaveta"): x.add_theme_stylebox_override("normal", Estilo.caixa(Estilo.SOL if x.get_meta("gaveta") == gaveta else Color("#e4e8f4"), 11, 4, 4, 9)); continue
		if x.has_meta("aba"): x.add_theme_stylebox_override("normal", Estilo.caixa(Estilo.SOL if x.get_meta("aba") == gaveta_de else Color("#e4e8f4"), 11, 4, 4, 9)); continue
		x.add_theme_stylebox_override("normal", Estilo.caixa(Color("#bfe9fb") if x.get_meta("conta") == conta else (Color("#fff0b8") if x.get_meta("conta").has("vestigio") else Estilo.PAPEL), 11, 4, 4, 9))
func _custos() -> void:
	for x in linha_sinal.get_children():
		if x.sinal == "=": continue
		var o := b.operando(conta)
		x.custo = b.custo(b.heroi(atual), x.sinal) + o.get("custo", 0)
		x.serve = b.vivos().any(func(i): return b.prever(conta.merged({ "sinal": x.sinal, "alvo": i.uid })).ok)
		x.queue_redraw()

## Mostra, em cima de cada inimigo, no que ele viraria.
func _prever(s: String) -> void:
	tinta.gasta = 0
	for uid in inim:
		var l: Lugar = inim[uid]; l.previsao = ""; l.curta = ""; l.previsao_ok = false
		if s == "" or not l.dados.vivo or modo == "" and mesa_baixa > 0.5: continue
		if s == "=":
			l.previsao_ok = b.iguais(uid).size() > 0
			l.previsao = "%s = %s" % [N.texto(l.dados.valor), N.texto(b.iguais(uid)[0].valor)] if l.previsao_ok else "%s não é igual a ninguém" % N.texto(l.dados.valor)
			l.curta = "" if l.previsao_ok else "-" # com a tela cheia, quem não é igual a ninguém fica calado
			continue
		var r := b.prever(conta.merged({ "sinal": s, "alvo": uid }))
		l.previsao_ok = r.ok
		if r.ok:
			tinta.gasta = r.custo
			l.previsao = "%s %s %s = %s" % [N.texto(l.dados.valor), s, par(r.operando), N.texto(r.valor)] if not r.has("vidro") else "o vidro devolve, mas repara no %s" % N.texto(r.operando)
			l.curta = "= %s" % N.texto(r.valor) if not r.has("vidro") else "devolve"
			if r.resto != null: l.previsao += "  (resto %s)" % N.texto(r.resto); l.curta += " r%s" % N.texto(r.resto)
			if ks.size() and not r.has("vidro") and b.vai_ser_riscado(l.dados, r.valor, ks): l.previsao += "  e o crivo risca"
			elif not r.has("vidro") and b.leva_baixa(l.dados, r.valor): l.previsao += "  e leva baixa"; l.curta += ", baixa"
		else: l.previsao = r.motivo; l.curta = "não dá"

## Sozinho, o inimigo leva a frase inteira em cima. Com mais gente, cada um leva só o selo.
func cabe_tudo() -> bool: return b.vivos().size() <= 1
static func par(v) -> String: return "(%s)" % N.texto(v) if N.negativo(v) else N.texto(v)

# ---------- animações ----------
var _some: Tween
## Quando um de vocês fala, o letreiro sai da frente do balão.
func calar_faixa() -> void:
	if _some != null: _some.kill()
	faixa.modulate.a = 0
## Por cima de vocês, e não deles: ali não há cabeça nem letreiro de ninguém.
func _conta_na_faixa(t: String, tempo := 1.0) -> void:
	dica.visible = false
	faixa.text = t; faixa.reset_size(); faixa.position.x = size.x * 0.66 - faixa.size.x / 2; faixa.pivot_offset = faixa.size / 2; faixa.scale = Vector2(0.6, 0.6)
	calar_faixa(); _some = create_tween(); var w := _some; w.tween_property(faixa, "modulate:a", 1.0, 0.1); w.parallel().tween_property(faixa, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	w.tween_interval(tempo); w.tween_property(faixa, "modulate:a", 0.0, 0.25)

var crises := 0 ## nesta luta: só a primeira é dita por extenso
var em_caixa := false
var em_acao := false ## a esquiva já mostrou os ataques
func _animar(ev: Array) -> void:
	for e in ev:
		match e.t:
			"operou": await _voar(her[e.heroi], inim[e.alvo], e)
			"cresceu":
				var l: Lugar = inim[e.uid]
				_conta_na_faixa("%s %s %s = %s" % [N.texto(e.antes), e.sinal, par(e.com), N.texto(e.depois)])
				Som.toque("cresce"); Efeitos.cresceu(arena, l, Color(l.gente.cor), Color(p.tinta)); await l.trocar(e.depois)
			"guardou":
				var l: Lugar = inim[e.uid]; l.tremer(); Som.toque("vestigio")
				_conta_na_faixa("%s − %s = %s" % [N.texto(e.antes), par(e.com), N.texto(e.depois)]); await l.trocar(e.depois)
				if e.texto != "": await l.dizer(e.texto, robo)
			"viu":
				var l: Lugar = inim[e.uid]; l.gente.humor = "bravo" if e.animo == "raiva" else "triste"
				if e.animo == "raiva": Som.toque("tremor", 1.6, 0.5); l.tremer()
				l.dizer(e.texto, robo); await casa.espera(0.45) # a reação de quem viu não segura a luta
			"escapou": Som.toque("foge"); await inim[e.uid].ir_embora(); _arrumar()
			"resto":
				var i = b.inimigo(e.uid); _por_inimigo(i); inim[e.uid].position = inim[e.de].position; _arrumar()
				Som.toque("resto"); inim[e.uid].avisar("Sobrou!", Estilo.CORAL); await casa.espera(0.5)
			"crise":
				var l: Lugar = inim[e.uid]; Som.toque("crise"); l.avisar(("Virou %s!" if crises else "Crise de identidade: virou %s!") % e.para, Color("#8a2be2")); crises += 1; await l.girar()
			"zerou":
				var l: Lugar = inim[e.uid]; var tipo: String = l.dados.get("tipo", "")
				if casa.m.v("viuDerivada") and Testemunhas.ULTIMAS.has(tipo) and not casa.m.v("ultima_" + tipo): casa.m.e.bandeiras["ultima_" + tipo] = 1; l.gente.humor = "triste"; await l.dizer(Testemunhas.ULTIMAS[tipo], robo)
				Som.toque("zerou"); l.avisar("Zerou", Estilo.TINTA); Efeitos.zerou(arena, l, Color(p.tinta)); await l.zerar(); _arrumar()
			"igualou":
				Som.toque("igualou"); _conta_na_faixa("%s = %s" % [N.texto(b.inimigo(e.uid).valor), N.texto(b.inimigo(e.uid).valor)], 1.2)
				if e.gemeo: inim[e.gemeo].ir_embora(1.9); await inim[e.uid].reconhecer(inim[e.gemeo])
				else: await inim[e.uid].reconhecer(her[e.heroi])
				_arrumar()
			"virou":
				Som.toque("crise"); await inim[e.uid].trocar(e.depois)
			"arredondou":
				var l: Lugar = inim[e.uid]; Som.toque("foco"); l.avisar("ARREDONDOU!", Color.WHITE); await l.trocar(e.depois)
			"estalou":
				var l: Lugar = inim[e.uid]; Som.toque("rasga"); l.tremer(); l.avisar("crec", Color.WHITE); await casa.espera(0.7); await l.dizer("*" + e.texto + "*", robo)
			"quebrou":
				var l: Lugar = inim[e.uid]; Som.toque("rasga"); casa.tremer(14); l.avisar("CRÁC!", Color.WHITE)
				_manchas(l.position + Vector2(0, -90), Color("#d5f1fb")); l.gente.visible = false; await casa.espera(0.9); _arrumar()
			"casou":
				var l: Lugar = inim[e.uid]; var o: Lugar = inim[e.com]
				_conta_na_faixa("%s + %s = %s" % [N.texto(e.antes), par(e.outro), N.texto(e.depois)])
				Som.toque("soma1"); o.mover(l.position); await casa.espera(0.42); o.gente.visible = false; await l.trocar(e.depois); _arrumar()
			"partiu":
				Som.toque("rasga"); casa.tremer(); inim[e.uid].gente.visible = false
				for k in e.novos.size():
					_por_inimigo(b.inimigo(e.novos[k])); inim[e.novos[k]].position = inim[e.uid].position + Vector2(-40 + 80 * k, 0)
				_manchas(inim[e.uid].position + Vector2(0, -90), Color(inim[e.uid].gente.cor)); _arrumar(); await casa.espera(0.8)
			"atacou":
				var l: Lugar = inim[e.uid]
				if not em_acao: await l.investir(her[e.alvos[0]].position)
			"ileso": Som.toque("ileso"); _conta_na_faixa(["NEM ENCOSTOU!", "LISO!", "ERROU, TROUXA!", "CADÊ? CADÊ?"].pick_random(), 0.7); tinta.tem = b.tinta; await casa.espera(0.5)
			"feriu":
				var l: Lugar = her[e.heroi]; Som.toque("dano"); l.avisar(("%s: −%d" % [e.texto, e.dano]) if e.texto != "" else "−%d" % e.dano, Estilo.CORAL); Efeitos.dano(arena, l, Color(p.tinta)); l.tremer(); await casa.espera(0.4)
			"caiu": her[e.heroi].gente.humor = "dorme"; Som.toque("caiu"); her[e.heroi].avisar("Sem forças", Estilo.TINTA); await casa.espera(0.5)
			"sugou": tinta.tem = b.tinta; Som.toque("suga"); inim[e.uid].avisar("Bebeu %d de tinta" % e.tinta, Color("#2456c9")); await casa.espera(0.5)
			"disse": if not (em_acao and e.get("golpe", false)): await inim[e.uid].dizer(e.texto, robo)
			"perdeu_vez": if not inim[e.uid].dados.memoria.has("azar"): inim[e.uid].avisar("?", Color("#8a2be2")); await casa.espera(0.4)
			"azar": Som.toque("nao"); _conta_na_faixa("QUE AZAR", 0.9); inim[e.uid].tremer(); await inim[e.uid].dizer("*" + e.texto + "*", robo)
			"crivo": placa.passa = 1.0; _conta_na_faixa("CRIVO DO %d" % e.k, 0.8); Som.toque("crivo"); await casa.espera(0.75)
			"baixa":
				var l: Lugar = inim[e.uid]; Som.toque("igualou"); _conta_na_faixa("BAIXA", 0.8); her[e.heroi].passo_a_frente(); l.avisar("Perdoado", Estilo.VERDE); l.gente.humor = ""; await casa.espera(0.45); await l.ir_embora(); _arrumar()
			"juros":
				placa.passa = 1.0; _conta_na_faixa("JUROS DE %d" % e.k, 0.7); Som.toque("crivo")
				for q in e.quem: inim[q.uid].trocar(q.depois)
				await casa.espera(0.7)
			"aviso": inim[e.uid].avisar(e.texto, Color("#8a2be2")); Som.toque("pega"); await casa.espera(0.7)
			"riscou":
				var l: Lugar = inim[e.uid]; Som.toque("rasga"); casa.tremer(8); _riscar(l); l.avisar("Riscado", Color("#e8213a")); await casa.espera(0.3); await l.zerar(); _arrumar()
			"desmanchou":
				var l: Lugar = inim[e.uid]; Som.toque("rasga"); casa.tremer(12); _riscar(l); l.avisar("Um ponto a menos!" if e.faltam else "O último ponto!", Color("#e8213a")); l.tremer(); await casa.espera(0.9)
			"confessou":
				var l: Lugar = inim[e.uid]; Som.toque("igualou"); _conta_na_faixa("%s = %s × %s" % [N.texto(b.inimigo(e.uid).valor), N.texto(e.com), par(e.outro)], 1.6)
				l.gente.humor = ""; l.gente.brilho = 0.7; create_tween().tween_property(l.gente, "brilho", 0.0, 0.6); await casa.espera(0.7)
				if e.texto != "": await l.dizer(e.texto, robo)
				await l.ir_embora(); _arrumar()
			"parou": var l: Lugar = inim[e.uid]; l.gente.humor = "triste"; await casa.espera(0.8)
			"respirou": Som.toque("respira"); her[e.heroi].avisar("+%d de tinta" % e.tinta, Color("#2456c9")); tinta.tem = b.tinta; await casa.espera(0.35)
			"dupla": Som.toque("nivel"); _conta_na_faixa(e.nome.to_upper(), 1.0); await casa.espera(0.7)
			"mania":
				Som.toque("nivel"); _conta_na_faixa(e.nome.to_upper(), 1.2); tinta.tem = b.tinta
				await casa.espera(1.05) # primeiro o letreiro, depois a fala: os dois juntos se atropelam em cima das cabeças
				await her["voce" if e.quem == "una" else e.quem].dizer(e.texto, robo, e.quem == "una")
			"levantou": her[e.quem].gente.humor = ""; tinta.tem = b.tinta; Som.toque("respira"); her[e.quem].avisar("De pé! +%d" % e.cura, Estilo.VERDE); await casa.espera(0.5)
			"usou": Som.toque("pega"); her[e.heroi].avisar("+%d" % e.cura if e.cura else "+%d de tinta" % e.tinta, Estilo.VERDE); tinta.tem = b.tinta; await casa.espera(0.4)
			"chamou": _por_inimigo(b.inimigo(e.novo)); inim[e.novo].position = Vector2(-200, 300); _arrumar(); Som.toque("resto"); await casa.espera(0.5); if e.has("texto"): await inim[e.novo].dizer(e.texto, robo)
			"roubou": Som.toque("pega"); inim[e.uid].avisar("−%d vírgulas" % e.quanto, Estilo.SOL); inim[e.uid].tremer(); await casa.espera(0.6)
			"apito": await _apito(e.perto)
			"esperou": await casa.espera(0.25)
			"recado": await _recado(e.texto)
			"largou": Som.toque("foge"); inim[e.uid].tremer(); if e.texto != "": await inim[e.uid].dizer(e.texto, robo)
			"puxou":
				Som.toque("tremor", 1.4, 0.5); _arrumar()
				if preso != null: preso.gente.andando = true
				await casa.espera(0.45)
				if preso != null: preso.gente.andando = false
				await _recado(e.texto)
			"rodada": tinta.tem = b.tinta; Som.toque("rodada")
			"fugiu": Som.toque("foge"); for l in her.values(): l.mover(l.position + Vector2(700, 0)); await casa.espera(0.4)
		for l in inim.values() + her.values(): l.queue_redraw()

func _voar(de: Lugar, para: Lugar, e: Dictionary) -> void:
	var mira := await _mira_de("una" if e.una else e.heroi, de)
	_conta_na_faixa("%s %s %s = %s" % [N.texto(e.antes), e.sinal, par(e.operando), N.texto(e.depois)] if e.antes != e.depois else "PLIM!")
	tinta.tem = b.tinta
	var com := [de]
	if e.parceiro != "": com.append(her[e.parceiro])
	for l in com: l.passo_a_frente()
	Som.toque("lanca")
	var n := Node2D.new(); arena.add_child(n); n.position = de.position + Vector2(-60, -100)
	var s := Sprite2D.new(); s.texture = Arte.sinal(e.sinal, p.cor2, p.tinta); s.scale = Vector2.ONE * 0.3; s.position.x = -70; n.add_child(s)
	var g := Pessoa.criar(Gente.HEROIS.una if e.una else { "valor": e.operando, "cor": de.gente.cor }, p, 86); g.sombra = false; g.position.y = 40; n.add_child(g)
	n.scale = Vector2.ZERO
	var t := create_tween(); t.tween_property(n, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "position", para.position + Vector2(20, -110), 0.5 if mira == null else mira.chega() - 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if robo: await t.finished
	elif mira != null: await _mirar_de(mira, para)
	else: await _mirar(para, 0.68)
	n.queue_free(); Som.toque("acerta" if e.sinal in ["−", "÷", "√"] else "cresce", 1.0, 0.75); Som.toque(Som.CONTAS.get(e.sinal, "conta_mais"))
	Efeitos.golpe(arena, para, e.sinal, Color(de.gente.cor), Color(p.tinta))
	await para.trocar(e.depois)

## Quem não é você acerta no tempo do seu próprio jeito (luta/miras.gd). Na primeira vez diz como é antes de lançar, e o tempo passa pela metade.
## A Una sem voz ainda grita, mas ninguém lê; calada, sobra o anel de sempre.
func _mira_de(id: String, de: Lugar) -> Miras:
	var muda: bool = id == "una" and not casa.m.v("unaVoz")
	if robo or not Miras.tem(id) or id == "una" and casa.m.v("unaCalada"): return null
	var m := Miras.criar(id, randf()); m.muda = muda; m.primeira = not muda and not casa.m.v("mira_" + id)
	if m.primeira: casa.m.e.bandeiras["mira_" + id] = 1; await de.dizer(Miras.FALA[id], false, id == "una")
	return m
func _mirar_de(m: Miras, para: Lugar) -> void:
	var id := m.quem; m.position = para.position + Vector2(0, -90); arena.add_child(m)
	while not m.acabou():
		await get_tree().process_frame
		var aperta := Input.is_action_just_pressed("confirmar") or Input.is_action_just_pressed("ui_accept")
		m.passo(get_process_delta_time() * m.ritmo(), aperta, Input.is_action_pressed("confirmar") or Input.is_action_pressed("ui_accept"))
	m.queue_free()
	if m.cheio() or id == "meia" and m.quantos() == 1 and b.meia_mosca():
		if m.cheio(): b.na_mosca()
		tinta.tem = b.tinta; Som.toque("nota"); casa.tremer(5); para.avisar(Miras.GRITOS[id].pick_random() + " +1 tinta", Estilo.SOL)
	elif id == "meia" and m.quantos() == 1: Som.toque("nota", 0.8, 0.6); para.avisar("Meio acerto. Guarda.", Color("#9fb4e8"))
## Um anel fecha em cima do alvo. Apertar quando ele encosta é acertar na mosca.
func _mirar(para: Lugar, dura: float) -> void:
	mirando = true
	var m := Mira.new(); m.position = para.position + Vector2(0, -90); arena.add_child(m)
	var t := 0.0; var nota := ""
	# na primeira vez o tempo para no instante certo e espera a mão; na segunda, só passa devagar por ele
	var ja: int = casa.m.e.bandeiras.get("sabeMirar", 0); var tecla: Tecla = null; var preso := 0.0
	while t < dura + 0.09:
		await get_tree().process_frame
		var d := get_process_delta_time()
		if ja == 0 and t + d >= dura and preso < 9.0:
			preso += d; m.falta = 0.0
			if tecla == null: tecla = Tecla.criar("confirmar", m.position + Vector2(0, -92)); arena.add_child(tecla)
			if Input.is_action_just_pressed("confirmar") or Input.is_action_just_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): t = dura; nota = "mosca"; break
			continue
		t += d * (0.4 if ja == 1 and absf(t - dura) < 0.14 else 1.0); m.falta = clampf(1 - t / dura, 0, 1)
		if ja > 0 and nota == "" and t > 0.14 and (Input.is_action_just_pressed("confirmar") or Input.is_action_just_pressed("ui_accept")):
			nota = "mosca" if absf(t - dura) < 0.085 else "cedo"; m.nota = nota
			if nota == "mosca": break
	mirando = false; m.queue_free(); casa.m.e.bandeiras["sabeMirar"] = mini(2, ja + 1)
	if tecla != null: tecla.some = true
	if nota == "mosca":
		b.na_mosca(); tinta.tem = b.tinta; Som.toque("nota"); casa.tremer(5); Controle.vibrar(0.7, 0.3, 0.12); casa.golpe_seco(0.06)
		para.avisar(["NA MOSCA!", "TOMA!", "ISSO, PORRA!", "NO MEIO!"].pick_random() + " +1 tinta", Estilo.SOL)
class Mira extends Node2D:
	var falta := 1.0; var nota := ""
	func _process(_d: float) -> void: queue_redraw()
	func _draw() -> void:
		var c := Color(Estilo.CORAL) if nota == "" else Color("#9aa5c8")
		draw_arc(Vector2.ZERO, 46, 0, TAU, 40, Color(Estilo.TINTA, 0.9), 9, true); draw_arc(Vector2.ZERO, 46, 0, TAU, 40, Color.WHITE, 4, true)
		draw_arc(Vector2.ZERO, 46 + 130 * falta, 0, TAU, 48, Color(Estilo.TINTA, 0.9), 11, true); draw_arc(Vector2.ZERO, 46 + 130 * falta, 0, TAU, 48, c, 6, true)

func _manchas(onde: Vector2, cor: Color) -> void:
	var m := Manchas.new(); m.position = onde; m.cor = cor; m.tinta = Color(p.tinta); arena.add_child(m)
## O traço vermelho por cima de alguém.
func _riscar(l: Lugar) -> void:
	var r := Line2D.new(); r.width = 15; r.default_color = Color("#e8213a"); r.begin_cap_mode = Line2D.LINE_CAP_ROUND; r.end_cap_mode = Line2D.LINE_CAP_ROUND
	var a := l.position + Vector2(-100, -l.gente.altura * 0.2); r.points = [a, a]; arena.add_child(r)
	var t := create_tween(); t.tween_method(func(k): r.points = [a, a + Vector2(200, -l.gente.altura * 0.6) * k], 0.0, 1.0, 0.13); t.tween_interval(0.35); t.tween_property(r, "modulate:a", 0.0, 0.25); t.tween_callback(r.queue_free)
class Manchas extends Node2D:
	var g := []; var cor: Color; var tinta: Color; var t := 0.0
	func _ready() -> void: for i in 16: g.append([Vector2.from_angle(randf() * TAU) * randf_range(90, 420), Vector2.ZERO, randf_range(4, 13), i % 3 == 0])
	func _process(d: float) -> void:
		t += d
		for q in g: q[0] = q[0] * exp(-4.0 * d) + Vector2(0, 420 * d); q[1] += q[0] * d
		modulate.a = 1.0 - smoothstep(0.35, 0.75, t); queue_redraw()
		if t > 0.8: queue_free()
	func _draw() -> void: for q in g: draw_circle(q[1], q[2], tinta if q[3] else cor, true, -1, true)

# ---------- peças ----------
class Fundo extends Control:
	var p: Dictionary
	func _process(_d: float) -> void: queue_redraw()
	func _draw() -> void:
		var c1 := Color(p.cor3); var h := size.y - 312
		draw_rect(Rect2(Vector2.ZERO, size), c1)
		var t := Time.get_ticks_msec() / 1000.0
		# sinais apagados subindo devagar
		for i in 26:
			var x := fmod(i * 211.0, size.x); var y := fposmod(i * 137.0 - t * (9 + i % 5 * 3), h + 80) - 40
			var k := 11.0 + i % 4 * 5; var c := c1.lightened(0.17); var o := Vector2(x, y)
			match i % 4:
				0: draw_line(o - Vector2(k, 0), o + Vector2(k, 0), c, k * 0.55); draw_line(o - Vector2(0, k), o + Vector2(0, k), c, k * 0.55)
				1: draw_line(o - Vector2(k, 0), o + Vector2(k, 0), c, k * 0.55)
				2: draw_line(o - Vector2(k, k) * 0.75, o + Vector2(k, k) * 0.75, c, k * 0.55); draw_line(o + Vector2(k, -k) * 0.75, o + Vector2(-k, k) * 0.75, c, k * 0.55)
				3: draw_line(o + Vector2(-k, -k * 0.5), o + Vector2(k, -k * 0.5), c, k * 0.5); draw_line(o + Vector2(-k, k * 0.5), o + Vector2(k, k * 0.5), c, k * 0.5)
		# chão: papel quadriculado em perspectiva
		var y0 := h - 86
		draw_rect(Rect2(0, y0, size.x, size.y - y0), Color(p.chao))
		var g := Color(p.grade)
		for i in range(-14, 15): draw_line(Vector2(size.x / 2 + i * 74, y0), Vector2(size.x / 2 + i * 210, size.y), g, 3)
		for i in 7: var y := y0 + pow(i / 6.0, 1.7) * (size.y - y0); draw_line(Vector2(0, y), Vector2(size.x, y), g, 3)
		draw_line(Vector2(0, y0), Vector2(size.x, y0), Color(p.tinta), 6)

class Tinteiro extends Control:
	var max_ := 8: set = _a
	var tem := 5: set = _b
	var gasta := 0: set = _c
	func _init() -> void: _a(max_)
	func _a(v: int) -> void: max_ = v; custom_minimum_size = Vector2(66 + max_ * 21, 38); queue_redraw()
	func _b(v: int) -> void: tem = v; queue_redraw()
	func _c(v: int) -> void: gasta = v; queue_redraw()
	func _draw() -> void:
		draw_string(Estilo.texto(750), Vector2(0, 27), "tinta", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Estilo.TINTA)
		for i in max_:
			var o := Vector2(70 + i * 21, 23)
			var cheia := i < tem; var vai := cheia and i >= tem - gasta; var vem := not cheia and gasta < 0 and i < tem - gasta
			var c := Estilo.CORAL if vai else (Estilo.TINTA if cheia else (Color("#9fb4e8") if vem else Color("#dfe4f2")))
			draw_colored_polygon(PackedVector2Array([o + Vector2(0, -15), o + Vector2(6.6, -2), o + Vector2(-6.6, -2)]), c); draw_circle(o, 7.4, c, true, -1, true)

class BotaoSinal extends Button:
	var sinal := "+"; var p: Dictionary; var custo := 0; var serve := true; var aceso := false
	func _ready() -> void:
		custom_minimum_size = Vector2(104, 92); Estilo.vestir_botao(self)
	func _process(_d: float) -> void: if aceso: queue_redraw()
	func _draw() -> void:
		var vivo := serve and not disabled
		var k := 1.0 + (0.08 * sin(Time.get_ticks_msec() / 130.0) if aceso else 0.0) + (0.1 if has_focus() else 0.0)
		var t := Arte.sinal(sinal, p.cor1 if sinal != "=" else "#ffc21f", "#17246b"); var s := Vector2(84, 84) * k
		draw_texture_rect(t, Rect2(size / 2 - s / 2 - Vector2(0, 6), s), false, Color(1, 1, 1, 1.0 if vivo else 0.3))
		if custo:
			for i in custo: var o := Vector2(size.x / 2 + (i - (custo - 1) / 2.0) * 13, size.y - 11); draw_circle(o, 4.6, Color(Estilo.TINTA, 1.0 if vivo else 0.35), true, -1, true)

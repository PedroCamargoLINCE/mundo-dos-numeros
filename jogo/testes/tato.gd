extends SceneTree
## Confere a mão do jogo com teclas de verdade: arranque, freio, Z guardado, aula da esquiva, pausa e refazer.
## godot --headless --fixed-fps 60 --path . -s testes/tato.gd      (com "-- fotos" e tela, guarda /tmp/t_*.png)
var pr: Principal
var erros := 0
var certas := 0
const PARTES := ["cama_", "andar", "conversa", "porta", "escolha", "aula", "pressa", "mira", "pausar", "refazer", "rastro", "cama", "sinais", "conluio", "mesa", "vidro", "ponteiros", "estreia", "patio", "dicas", "teclas", "gesto", "pegadas"]
func _init() -> void: _ir.call_deferred()
func e(cond: bool, t: String) -> void:
	if cond: certas += 1
	else: erros += 1; printerr("FALHOU  ", t)
func q(n: int) -> void: for i in n: await process_frame
func seg(t: float) -> void: await create_timer(t).timeout
func foto(nome: String) -> void:
	if not "fotos" in OS.get_cmdline_user_args(): return
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("/tmp/t_%s.png" % nome)
func aperta(a: String, sim: bool) -> void:
	var ev := InputEventKey.new(); ev.physical_keycode = { "confirmar": KEY_Z, "voltar": KEY_X, "correr": KEY_SHIFT, "caderno": KEY_C, "esc": KEY_ESCAPE, "direita": KEY_RIGHT, "esquerda": KEY_LEFT, "cima": KEY_UP, "baixo": KEY_DOWN }[a]; ev.keycode = ev.physical_keycode; ev.pressed = sim; Input.parse_input_event(ev)
func toca(a: String) -> void: aperta(a, true); await q(2); aperta(a, false); await q(2)
func entrar(mapa: String, marca: String, op := {}) -> void:
	if pr.luta != null: # acaba com a luta do teste anterior
		pr.luta.b.fim = "fuga"
		if pr.luta.modo != "": pr.luta.escolheu.emit({ "t": "passar" })
		while pr.luta != null or pr.m.ocupado: await q(1)
		await q(60)
	var s := Estado.new(); s.mapa = mapa; s.bandeiras = { "acordou": 1, "falouVo": 1 }
	for k in op: s.set(k, op[k])
	for id in s.grupo: s.vida[id] = s.vida_max(id)
	Mundo.new(null, s).por(marca); pr.mostrar_titulo(); await pr.jogar(3, s); await q(40)

func _ir() -> void:
	SomSeguro.ligar(self); pr = load("res://cena/principal.tscn").instantiate(); root.add_child(pr); await q(5)
	pr.ajustes = { "musica": 0.0, "efeitos": 0.0, "texto": 1.0, "cheia": false, "esquiva": true, "una": 1, "corre": false, "vibra": true, "painel": false, "treme": true, "ritmo": 1, "teclas": {} }
	var quais := Array(OS.get_cmdline_user_args()).filter(func(x): return x in PARTES)
	for x in PARTES: if quais.is_empty() or x in quais: await call(x)
	print("tato: %d conferências certas, %d erradas" % [certas, erros]); SomSeguro.soltar(self); quit(1 if erros else 0)

func andar() -> void:
	await entrar("vila", "a:b")
	var eu := pr.palco.eu
	e(not pr.m.v("sabeAndar"), "ninguém andou ainda"); await q(200)
	e(pr.palco.ensino._tecla != null and pr.palco.ensino._tecla.acao == "andar", "quem fica parado vê as setas"); await foto("andar")
	var x := eu.position.x; aperta("direita", true); await q(3)
	var cedo := pr.palco._v.x; await q(8); e(cedo > 40 and pr.palco._v.x > Palco.VEL * 0.98, "arranca rápido e chega à velocidade cheia (%.0f, %.0f)" % [cedo, pr.palco._v.x])
	aperta("direita", false); await q(1); var solto := eu.position.x; await q(12)
	e(eu.position.x - solto < 16 and pr.palco._v == Vector2.ZERO and eu.position.x > x, "para quase na hora (%.1f)" % (eu.position.x - solto))
	aperta("direita", true); aperta("correr", true); await q(20); e(pr.palco._v.x > Palco.VEL * 1.5, "corre"); await foto("corre"); aperta("direita", false); aperta("correr", false); await q(20)
	e(pr.m.v("sabeCorrer") == 1, "aprendeu a correr sozinho")

func conversa() -> void:
	await entrar("vila", "a:b"); var m := pr.m; var c = m.coisa("Três")
	# de lado, sem encarar: ainda dá para falar
	m.e.x = c.x + 1; m.e.y = c.y; m.e.dir = "c"; pr.palco.eu.position = Palco.pe(m.e.x, m.e.y); await q(45); await foto("falar")
	e(pr.palco.na_mao == c, "alcança quem está ao lado"); await toca("confirmar"); e(m.ocupado and m.e.dir == "e", "fala e vira para a pessoa")
	aperta("voltar", true); var n := 0
	while pr.fala_.visible and pr.fala_.ops.get_child_count() == 0 and n < 400: n += 1; await q(1)
	aperta("voltar", false); e(n < 200, "segurar X passa depressa (%d quadros)" % n); await q(20)
	pr.fala_.ops.get_child(1).pressed.emit(); await q(30)
	while m.ocupado: await toca("confirmar")
	await toca("confirmar"); e(not m.ocupado, "quem ainda está apertando não puxa a conversa de novo"); await q(30)
	# Z guardado: aperta antes, chega depois
	m.e.x = c.x + 2; m.e.dir = "e"; pr.palco.eu.position = Palco.pe(m.e.x, m.e.y) - Vector2(28, 0); aperta("esquerda", true); await q(2)
	if pr.palco.ao_alcance() == null: aperta("confirmar", true); await q(1); aperta("confirmar", false)
	await q(12); aperta("esquerda", false); e(m.ocupado, "o Z apertado cedo ainda vale")
	n = 0
	while m.ocupado and n < 100:
		n += 1
		if pr.fala_.ops.get_child_count(): pr.fala_.ops.get_child(1).pressed.emit(); await q(10)
		else: await toca("confirmar")

## Atravessar uma porta não tira o passo de ninguém: a mão volta logo, e quem segura a seta continua andando.
func porta() -> void:
	await entrar("vila", "a:b", { "bandeiras": { "acordou": 1, "falouVo": 1, "somou": 1 } }); var m := pr.m
	var d = m.coisas.filter(func(c): return c.tipo == "porta" and c.para[0] == "padaria")[0]
	m.e.x = d.x; m.e.y = d.y + 1; m.e.dir = "c"; pr.palco.eu.position = Palco.pe(m.e.x, m.e.y); await q(20); var de: String = m.e.mapa
	aperta("cima", true); var n := 0; var preso := 0.0
	while not m.ocupado and n < 200: n += 1; await q(1)
	while m.ocupado and n < 900: n += 1; preso += pr.get_process_delta_time(); await q(1)
	var y := pr.palco.eu.position.y; await seg(0.15)
	e(m.e.mapa != de, "passou para %s" % m.e.mapa); e(preso < 0.5, "a mão volta logo (%.2f s)" % preso); e(pr.palco.eu.position.y < y - 8, "e segue andando"); await foto("porta")
	aperta("cima", false); await seg(0.5); e(pr.iris.material.get_shader_parameter("raio") > 1000.0, "a tela termina de abrir")

## Quem vem apertando depressa passa as falas, mas não escolhe sem querer.
func escolha() -> void:
	await entrar("vila", "a:b"); var r := [-2]
	(func(): r[0] = await pr.fala_.escolher(null, "Uma pergunta curta.", ["Primeira", "Segunda"])).call()
	for i in 20: await toca("confirmar"); await q(5)
	e(r[0] == -2 and pr.fala_.ops.get_child_count() == 2, "apertar sem parar não escolhe"); await seg(0.4)
	await toca("baixo"); await toca("confirmar"); await q(4); e(r[0] == 1, "com a mão parada, escolhe o que quer (%d)" % r[0])
	r[0] = -2; (func(): r[0] = await pr.fala_.escolher(null, "Outra.", ["Primeira", "Segunda"])).call(); await toca("confirmar"); await seg(0.45)
	await toca("confirmar"); await q(4); e(r[0] == 0, "e não espera quase nada"); await q(5)

func na_caixa(op := {}) -> Caixa:
	var n := 0
	while pr.luta == null and n < 200: n += 1; await q(1)
	await q(60)
	if op.has("caiu"): pr.luta.op.caiu = op.caiu
	for h in pr.luta.b.herois: h.agiu = true
	for i in pr.luta.b.inimigos: i.perde_vez = false; i.intencao = { "t": "atacar", "alvo": "voce" }
	pr.luta.escolheu.emit({ "t": "passar" }); n = 0
	while n < 300:
		n += 1; await q(1)
		for f in pr.luta.get_children(): if f is Caixa: f.g.dado.seed = 5; return f
	return null

const LUTA := { "valor": "2", "sinais": ["+", "−"], "pode_igualar": true }
func aula() -> void:
	await entrar("vila", "a:b", LUTA); pr.m.batalhar(["resto@3"], {}); var c := await na_caixa()
	e(c != null and c.dela.ensina, "a primeira esquiva é uma aula"); var n := 0
	while c.dela.pede != "andar" and n < 400: n += 1; await q(1)
	e(c.dela.pede == "andar" and c.g.ileso(), "o tempo para antes do primeiro golpe"); var t := c.g.tempo; await q(60); await foto("aula1"); e(c.g.tempo == t, "e espera")
	var sai: String = { Vector2.LEFT: "esquerda", Vector2.RIGHT: "direita", Vector2.UP: "cima", Vector2.DOWN: "baixo" }[c.dela.saida]
	aperta(sai, true); await q(12); aperta(sai, false); e(c.g.tempo > t, "andar solta o tempo"); e(c.g.ileso(), "e a seta que afunda é a que escapa (%s)" % sai); n = 0
	while c.dela.pede != "confirmar" and n < 600: n += 1; await q(1)
	e(c.dela.pede == "confirmar", "a parede sem vão pede o pulo"); await q(20); await foto("aula2"); var antes: int = c.g.acertos.values()[0]
	await toca("confirmar"); await q(20); e(c.g.acertos.values()[0] == antes and c.dela.acabou(), "e o pulo atravessa")
	while is_instance_valid(c): await q(1)
	e(pr.m.v("sabeDesviar") == 1, "não ensina de novo")
	# quem já caiu: a Una segura o tempo
	pr.m.e.bandeiras.somou = 1; c = await na_caixa({ "caiu": 2 }); e(not c.dela.ensina and c.dela.ajudas == 2, "ela promete duas"); n = 0
	while is_instance_valid(c) and c.dela.segurando <= 0 and n < 500: n += 1; await q(1)
	await q(6); await foto("una"); e(n < 500, "e segura na hora do golpe")
	while is_instance_valid(c): await q(1)

## Apertar sem parar enquanto a mesa sobe não gasta a rodada.
func pressa() -> void:
	await entrar("vila", "a:b", LUTA); pr.m.batalhar(["resto@9"], {})
	while pr.luta == null: await q(1)
	while pr.luta.modo == "": await q(1)
	for i in 6: await toca("confirmar")
	e(pr.luta.modo == "acao", "apertar enquanto a mesa sobe não escolhe"); await seg(0.35); await toca("confirmar"); await seg(0.3)
	e(pr.luta.b.herois.any(func(h): return h.agiu), "com a mesa de pé, vale na hora"); await q(140); await toca("confirmar"); await q(60)

func mira() -> void:
	await entrar("vila", "a:b", LUTA); pr.m.batalhar(["resto@9"], {})
	while pr.luta == null or pr.luta.modo == "": await q(1)
	var antes := pr.luta.b.tinta; pr.luta.escolheu.emit({ "t": "operar", "sinal": "−" }); await q(140)
	e(pr.luta.b.conta.moscas == 0 and pr.luta.modo == "", "o anel espera fechado"); await foto("mira"); await toca("confirmar"); await q(5)
	e(pr.luta.b.conta.moscas == 1 and pr.luta.b.tinta == antes, "a primeira é sempre na mosca"); await q(60)

func pausar() -> void:
	while pr.luta.modo == "": await q(1)
	var c := await na_caixa(); await q(40); var t := c.g.tempo; await toca("esc")
	e(paused and pr.pausa != null, "Esc para tudo"); await q(30); await foto("pausa"); e(c.g.tempo - t < 0.12, "nada anda na pausa")
	await toca("esc"); await q(90); e(not paused and pr.pausa == null, "e volta depois da contagem")
	while is_instance_valid(c): await q(1)

func refazer() -> void:
	await entrar("vila", "a:b", LUTA.merged({ "virgulas": 40, "vestigios": { "3": 1 } })); pr.m.batalhar(["resto@3"], {}); var c := await na_caixa()
	pr.luta.b.herois[0].vida = 1; pr.luta.b.vestigios = {}; c.dela.ensina = false; c.dela.pede = ""; c.g.acertos[c.g.fontes[0].uid] = 1; c.g.tempo = 90.0
	var b1 := pr.luta.b; var n := 0
	while pr.luta != null and pr.luta.b == b1 and n < 400: n += 1; await q(1)
	await q(60); await foto("refazer"); await toca("confirmar"); await q(120)
	e(pr.luta != null and pr.luta.b != b1, "refaz a luta na hora")
	if pr.luta == null: return
	e(pr.luta.op.caiu == 1 and pr.luta.b.herois[0].vida > 1 and pr.luta.b.vestigios.get("3", 0) == 1 and pr.m.e.virgulas == 40, "do jeito que entrou, sem perder nada")
	e(pr.iris.material.get_shader_parameter("raio") > 1000.0, "e a tela está aberta")

## A perseguição mexe com o coração e com a câmera, e tudo se acalma quando ninguém vê você.
func rastro() -> void:
	await entrar("fundos", "b:c", { "vencidos": { "fundos:1": 1, "fundos:2": 1, "fundos:3": 1, "fundos:4": 1, "fundos:5": 1, "fundos:6": 1 }, "bandeiras": { "entrouFundos": 1, "acordou": 1, "somou": 1 }, "valor": "3" }); var r := pr.palco.rastro_
	for x in pr.m.coisas: if x.tipo == "bicho": x.pausa = 9999; x.viu = false
	await q(120); e(r.medo < 0.05, "ninguém viu, ninguém corre"); var c = null
	for x in pr.m.coisas: if x.id == "7": c = x
	c.x = pr.m.e.x - 3; c.y = pr.m.e.y; c.viu = true; c.pausa = 0; pr.palco.nos[pr.m.coisas.find(c)].position = Palco.pe(c.x, c.y)
	var z := pr.palco.camera.zoom.x; await q(14); e(r.medo > 0.2 or pr.luta != null, "o coração dispara (%.2f)" % r.medo); await foto("rastro")
	e(pr.palco.camera.zoom.x < z or pr.luta != null, "a câmera se afasta"); c.pausa = 9999
	if pr.luta == null: await q(120); e(r.medo < 0.1, "e se acalma")

## Na fuga, soltar a tecla no meio do caminho termina de entrar na faixa.
func cama() -> void:
	var c := Corrida.new(Bichos.FUGA, 3); c.y = 1.0
	for i in 5: c.passo(1 / 60.0, Vector2(0, 1))
	var meio := c.y
	for i in 20: c.passo(1 / 60.0, Vector2.ZERO)
	e(meio < 1.6 and c.y == 2.0, "um toque troca de faixa inteira (%.2f, %.2f)" % [meio, c.y])
	c.y = 2.1; c._rumo = 1.0
	for i in 20: c.passo(1 / 60.0, Vector2.ZERO)
	e(c.y == 2.0, "esbarrar na tecla não troca")

## O cartão do sinal novo mostra uma conta certa, sem frase nenhuma.
func sinais() -> void:
	await entrar("vila", "a:b", { "valor": "2" })
	for s in ["−", "+", "×", "÷", "=", "conluio", "^", "√"]:
		var mo := Mostra.criar(s, N.de(2)); e(mo._fica.x > 0 and N.inteiro(mo._fica) and (mo._fica != mo._era or s == "="), "%s mostra uma conta que fecha (%s, %s)" % [s, N.texto(mo._era), N.texto(mo._fica)]); mo.free()
	for s in ["−", "conluio", "="]:
		Cartoes.aprendeu(pr, s); await q(62 if s != "=" else 75); await foto("sinal_" + ["menos", "conluio", "igual"][["−", "conluio", "="].find(s)]); await toca("confirmar"); await q(20)

func conluio() -> void:
	await entrar("vila", "a:b", LUTA.merged({ "grupo": ["voce", "cinco"], "pode_conluio": true, "pode_igualar": false })); pr.m.batalhar(["resto@9"], {})
	while pr.luta == null or pr.luta.modo == "": await q(1)
	await q(20); e(pr.luta.conta.has("parceiro"), "a mesa abre em cima de um conluio"); await foto("conluio"); e(pr.luta.arena.get_children().any(func(x): return x is Elo and x.visible), "e uma linha liga os dois")
	await toca("confirmar"); await q(5); await toca("confirmar"); await q(150); await toca("confirmar"); await q(60); e(pr.m.v("sabeConluio") == 1, "fez, aprendeu")
	var n := 0
	while pr.luta != null and pr.luta.modo == "" and n < 900: n += 1; await q(1)

func mesa() -> void:
	await entrar("vila", "a:b", { "valor": "2", "sinais": ["+", "−"], "vestigios": { "3": 2 } }); pr.mesa(); await q(20)
	for x in pr.aberto.corpo.get_children(): if x is Button and x.text == "Fazer a conta": x.grab_focus()
	await foto("mesa0"); aperta("confirmar", true); await q(24); aperta("confirmar", false); await q(40); e(pr.m.e.valor == "2" and pr.m.e.contas == 0, "encostar a mão não faz a conta")
	aperta("confirmar", true); await q(48); await foto("mesa1"); await q(24); aperta("confirmar", false); await q(20); e(pr.m.e.contas == 1 and pr.m.e.valor == "5", "segurar faz (%s)" % pr.m.e.valor)
	for i in 8: await q(30); await toca("confirmar")
	if pr.aberto != null: await toca("voltar"); await q(20)

func vidro() -> void:
	await entrar("vila", "a:b", LUTA.merged({ "bandeiras": { "acordou": 1, "falouVo": 1, "sabeDesviar": 1, "somou": 1 } })); pr.m.batalhar(["reflexo"], {}); var c := await na_caixa(); var n := 0
	e(c != null and c.g.espelhada and c.dela.vidro, "a caixa com espelho ainda é novidade"); c.g.eu.x = 90
	while is_instance_valid(c) and c.dela.pede == "" and n < 500: n += 1; await q(1)
	if not is_instance_valid(c) or c.dela.pede == "": e(pr.m.v("sabeVidro") == 0, "ninguém mirou no reflexo: fica para a próxima"); return
	e(c.dela.onde == c.g.reflexo() and c.g.ileso(), "o mundo para com a luz no reflexo"); await q(40); await foto("vidro")
	var sai: String = { Vector2.LEFT: "esquerda", Vector2.RIGHT: "direita", Vector2.UP: "cima", Vector2.DOWN: "baixo" }[c.dela.saida]
	aperta(sai, true); await q(12); aperta(sai, false); e(c.dela.aprendeu.has("vidro"), "e anda quando você anda")
	while is_instance_valid(c): await q(1)
	e(pr.m.v("sabeVidro") == 1, "não para de novo")

## Dois ponteiros fecham em você: o mundo para com a tecla de atravessar, e quem aperta sai inteiro.
func ponteiros() -> void:
	await entrar("vila", "a:b", LUTA.merged({ "bandeiras": { "acordou": 1, "falouVo": 1, "sabeDesviar": 1, "somou": 1 } })); pr.m.batalhar(["relogio@9", "relogio@8"], {}); var c := await na_caixa(); var n := 0
	e(c != null and c.dela.fecha, "os ponteiros ainda são novidade")
	while is_instance_valid(c) and c.dela.pede == "" and n < 500: n += 1; await q(1)
	e(is_instance_valid(c) and c.dela.pede == "confirmar" and c.g.ileso(), "o mundo para antes de pegar")
	if not is_instance_valid(c): return
	await q(40); await foto("ponteiros"); await toca("confirmar"); await q(30); e(c.dela.aprendeu.get("fecha", false) and c.g.ileso(), "atravessou inteiro")
	while is_instance_valid(c): await q(1)
	e(pr.m.v("sabeFecha") == 1, "e não para de novo")

## Golpe nunca visto vem mais devagar; depois que a pessoa passa por ele, vem inteiro.
func estreia() -> void:
	await entrar("vila", "a:b", LUTA.merged({ "bandeiras": { "acordou": 1, "falouVo": 1, "sabeDesviar": 1, "sabeMirar": 2, "somou": 1 } })); pr.m.batalhar(["resto@9"], {}); var c := await na_caixa()
	e(c.estreia and is_equal_approx(c.passo_da_caixa(), Novidade.CALMA), "o golpe novo vem com calma"); var k: String = "golpe:" + c.g.fontes[0].jeito
	pr.ajustes.ritmo = 0; e(c.passo_da_caixa() < Novidade.CALMA, "o ajuste de ritmo vale junto"); pr.ajustes.ritmo = 1
	while is_instance_valid(c): await q(1)
	e(pr.m.v(k) > 0, "e fica anotado"); var b := { k: Novidade.SABE }; var g := Golpes.new([{ "uid": 1, "tipo": "resto", "valor": N.de("9") }], 1, {})
	e(not Novidade.tem(g, b), "quem já sabe recebe inteiro"); b = {}; g.acertos[1] = 2
	for i in Novidade.CHEGA: e(Novidade.tem(g, b), "quem apanhou de tudo ganha outra rodada calma"); Novidade.anotar(g, b)
	e(not Novidade.tem(g, b), "mas não para sempre")

func patio() -> void:
	await entrar("patio1", "a:b", { "bandeiras": { "acordou": 1, "falouVo": 1, "somou": 1 } }); var m := pr.m; var n := 0
	while m.patio.fase != "avisa" and n < 600: n += 1; await q(1); if m.ocupado: await toca("confirmar")
	for k in range(4, 90): if Patio.derruba(k, m.patio.ks()) and m.livre(m.patio.casa(k)) and k % 10 > 3: m.e.x = m.patio.casa(k).x; m.e.y = m.patio.casa(k).y; pr.palco.eu.position = Palco.pe(m.e.x, m.e.y); break
	while m.patio.quedas == 0 and n < 900: n += 1; await q(1)
	e(m.patio.quedas == 1, "o chão cai"); await q(34); await foto("patio"); n = 0
	while m.ocupado and n < 300: n += 1; await q(1); if n > 120: await toca("confirmar")
	e(not m.ocupado, "e você volta logo")

## As dicas falam a língua da mão: a tecla que a pessoa usa, as letras, o mouse ou o controle.
func dicas() -> void:
	Controle.esquecer(); e(Controle.nome("confirmar") == "Z" and Controle.nome("voltar") == "X", "sem saber, mostra Z e X")
	for k in [KEY_SPACE, KEY_D]: var ev := InputEventKey.new(); ev.physical_keycode = k; ev.pressed = true; Controle.ouvir(ev)
	e(Controle.nome("confirmar") == "Espaço" and Controle.letras, "quem usa WASD e Espaço vê WASD e Espaço")
	var fundo := ColorRect.new(); fundo.color = Color("#bfe9fb"); fundo.size = Vector2(1280, 720); pr.frente.add_child(fundo); var x := 150.0
	for a in ["andar", "confirmar", "voltar"]: fundo.add_child(Tecla.criar(a, Vector2(x, 120))); x += 160
	await q(50); await foto("dicas1"); var mo := InputEventMouseButton.new(); mo.button_index = MOUSE_BUTTON_LEFT; mo.pressed = true; Controle.ouvir(mo); e(Controle.no_mouse, "quem clica vê o mouse"); await q(8); await foto("dicas2")
	var j := InputEventJoypadButton.new(); j.pressed = true; Controle.ouvir(j); e(Controle.nome("confirmar") == "A" and not Controle.no_mouse, "quem pega o controle vê os botões"); await q(8); await foto("dicas3")
	Controle.esquecer(); fundo.queue_free(); await q(2)

func tecla(k: int) -> void:
	for sim in [true, false]: var ev := InputEventKey.new(); ev.physical_keycode = k; ev.keycode = k; ev.pressed = sim; Input.parse_input_event(ev); await q(3)
## Trocar uma tecla pelo caderno: vale na hora, as dicas acompanham e nenhuma ação fica sem tecla.
func teclas() -> void:
	await entrar("vila", "a:b"); Controle.esquecer(); await tecla(KEY_C); await q(10); e(pr.aberto is Caderno, "C abre o caderno")
	var c: Caderno = pr.aberto; c._abrir(5); await q(5); await foto("ajustes"); c._teclas(); await q(5); await foto("teclas1")
	c._pedir_tecla("confirmar"); await q(4); await foto("teclas2"); await tecla(KEY_F)
	e(Teclas.principal("confirmar") == KEY_F and Controle.nome("confirmar") == "F" and InputMap.action_get_events("ui_accept").any(func(x): return x is InputEventKey and x.physical_keycode == KEY_F), "F passa a confirmar, nos menus também")
	c._pedir_tecla("voltar"); await q(4); await tecla(KEY_SHIFT); e(Teclas.principal("voltar") == KEY_SHIFT and Teclas.principal("correr") == KEY_X, "quem perde a única tecla fica com a da troca"); await foto("teclas3")
	c._pedir_tecla("voltar"); await q(4); await tecla(KEY_Q); e(Teclas.principal("voltar") == KEY_SHIFT and c._aviso_tecla.text.begins_with("Essa"), "tecla fixa não troca")
	c._pedir_tecla("voltar"); await q(4); await tecla(KEY_ESCAPE); e(pr.aberto == c and c._pede == "", "Esc desiste sem fechar o caderno")
	for a in Teclas.FABRICA: e(Teclas.principal(a) >= 0, "%s tem tecla" % a)
	var guardado: Dictionary = pr.ajustes.teclas.duplicate(true); pr.ajustes.teclas = {}; pr.aplicar_ajustes(false); e(Teclas.trocas().is_empty() and Teclas.principal("correr") == KEY_SHIFT, "volta ao de fábrica")
	pr.ajustes.teclas = guardado; pr.aplicar_ajustes(false); e(Teclas.trocas() == guardado, "e o que foi guardado volta igual"); await tecla(KEY_ESCAPE); await q(10); e(pr.aberto == null, "Esc sempre fecha")
	pr.ajustes.teclas = {}; pr.aplicar_ajustes(); Controle.esquecer()

## A mão de quem joga dentro da cena: abraço que se segura, passo que é seu, valsa que leva quem não aperta.
func gesto() -> void:
	await entrar("vila", "a:b"); var fim := [0]; var faz := func(a: Array): await Gesto.fazer(pr, a); fim[0] += 1
	aperta("confirmar", true); await q(2); faz.call(["segura", "0.8"]); await seg(1.2); var g: Gesto = pr.frente.get_child(-1)
	e(fim[0] == 0 and g.forca == 0, "a tecla que já vinha apertada não abraça sozinha"); aperta("confirmar", false); await seg(0.1)
	aperta("confirmar", true); await seg(0.5); await foto("gesto1"); var meio := g.forca; aperta("confirmar", false); await seg(0.15); e(meio > 0.4 and g.forca < meio and fim[0] == 0, "largou antes, volta devagar")
	aperta("confirmar", true); await seg(1.5); aperta("confirmar", false); e(fim[0] == 1, "segurou, abraçou"); await q(3)
	faz.call(["passo", "d"]); await seg(1.0); await foto("gesto2"); e(fim[0] == 1, "o passo espera"); aperta("esquerda", true); await seg(0.1); aperta("esquerda", false); await seg(0.5); e(fim[0] == 2, "qualquer lado é um passo")
	var x := pr.palco.eu.position; faz.call(["danca", "4"]); await seg(0.5); await toca("cima"); await seg(0.4); await foto("gesto3"); e(pr.palco.eu.position != x, "dança"); await seg(Gesto.LEVA * 4 + 0.6)
	e(fim[0] == 3 and pr.palco.eu.position.distance_to(x) < 2, "quem não aperta é levado, e a volta termina onde começou")

func pegadas() -> void:
	await entrar("vila", "a:b", { "missoes": { "una": "procurar" }, "ordem_missoes": ["una"] }); var g := pr.palco.pegadas
	await q(20); e(g._pes.is_empty(), "quem acabou de chegar não vê nada"); g.perdido = Pegadas.PERDIDO; await q(75); e(g._pes.size() > 6, "quem se perdeu vê as pegadas"); await foto("pegadas")
	pr.m.e.bandeiras.novidade = 1; await q(3); e(g._pes.is_empty() and g.perdido < 1, "e elas somem quando algo novo acontece")

## O jogo novo começa na cama, e a primeira coisa que a mão faz é levantar.
func cama_() -> void:
	pr.mostrar_titulo(); pr.jogar(3); await q(90); e(pr.palco.deitado != null and pr.palco.eu.humor == "dorme", "começa dormindo"); await foto("cama1"); var n := 0
	while pr.m.ocupado and n < 900: n += 1; await q(1); if n % 12 == 0: await toca("confirmar")
	await q(200); e(pr.palco.deitado != null, "e dorme até alguém mexer"); await foto("cama2")
	aperta("direita", true); await q(16); await foto("cama3"); await q(50); e(pr.palco.deitado == null and pr.palco.eu.scale == Vector2.ONE and pr.palco.eu.sombra, "o primeiro toque levanta"); aperta("direita", false)
	await q(20); e(pr.m.e.passos > 0, "e já sai andando")

extends SceneTree
## Quanto de uma luta é você jogando e quanto é esperar. Alguém que decide em 0,8 s joga a luta inteira pela tela.
## godot --headless --fixed-fps 60 --path . -s testes/ritmo.gd -- "resto@3 resto@2" [grupo,separado,por,vírgula] [segura]     (segura: com o X apertado)
var pr: Principal
func _init() -> void: _ir.call_deferred()
func q(n: int) -> void: for i in n: await process_frame
func aperta(k: int, sim: bool) -> void: var ev := InputEventKey.new(); ev.physical_keycode = k; ev.pressed = sim; Input.parse_input_event(ev)
func _ir() -> void:
	var a := OS.get_cmdline_user_args(); var lista := Array((a[0] if a.size() else "resto@3 resto@2").split(" "))
	SomSeguro.ligar(self)
	pr = load("res://cena/principal.tscn").instantiate(); root.add_child(pr); await q(5)
	pr.ajustes = { "musica": 0.0, "efeitos": 0.0, "texto": 1.0, "cheia": false, "esquiva": true, "una": 0, "corre": false, "vibra": false, "painel": false, "treme": true, "ritmo": 1, "teclas": {} }
	var s := Estado.new(); s.mapa = "vila"; s.valor = "3"; s.nivel = 6; s.sinais = ["+", "−", "×"]; s.pode_igualar = true; s.pode_conluio = true; s.grupo = Array(a[1].split(",")) if a.size() > 1 else ["voce", "cinco"]
	s.bandeiras = { "acordou": 1, "falouVo": 1, "sabeDesviar": 1, "sabeMirar": 2, "sabeConluio": 1, "somou": 1, "conheceIgual": 1 }
	for id in s.grupo: s.vida[id] = s.vida_max(id)
	Mundo.new(null, s).por("a:b"); pr.mostrar_titulo(); await pr.jogar(3, s); await q(40)
	pr.m.batalhar(lista, {}); var conta := { "escolhe": 0, "mira": 0, "desvia": 0, "espera": 0 }; var pensa := 0; var maior := 0; var seguida := 0; var n := 0; var rod := 1
	while pr.luta == null: await q(1)
	if "segura" in a: aperta(KEY_X, true)
	while pr.luta != null and n < 60 * 240:
		n += 1; await q(1)
		var l := pr.luta
		if l == null: break
		rod = l.b.rodada
		if l.modo != "":
			conta.escolhe += 1; pensa += 1
			if pensa < 48: continue
			pensa = 0; l.b.apego = 60.0; var j := l.b.melhor_jogada()
			if l.modo == "alvo": l.escolheu.emit({ "t": "alvo", "uid": _uid }); continue
			_uid = j.get("alvo", j.get("acao", {}).get("alvo", 0))
			if j.t == "operar":
				l.atual = j.acao.heroi; l.conta = { "heroi": j.acao.heroi }
				for k in ["vestigio", "parceiro", "interno", "una"]: if j.acao.has(k): l.conta[k] = j.acao[k]
				l.escolheu.emit({ "t": "operar", "sinal": j.acao.sinal })
			else:
				if j.t in ["respirar", "levantar"]: l.atual = j.heroi
				l.escolheu.emit(j)
		elif l.em_caixa: conta.desvia += 1; seguida = 0
		elif l.mirando: conta.mira += 1; seguida = 0
		else: conta.espera += 1; seguida += 1; maior = maxi(maior, seguida)
		if l.modo != "": seguida = 0
	print("ritmo %-26s %2d rodadas %5.1f s | escolhe %4.1f mira %4.1f desvia %4.1f espera %4.1f (%2d%%) | maior espera %.1f s" % [" ".join(lista), rod, n / 60.0, conta.escolhe / 60.0, conta.mira / 60.0, conta.desvia / 60.0, conta.espera / 60.0, 100 * conta.espera / n, maior / 60.0])
	SomSeguro.soltar(self); quit()
var _uid := 0

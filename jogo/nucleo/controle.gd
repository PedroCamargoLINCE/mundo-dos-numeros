class_name Controle
## O que a mão da pessoa está usando agora (teclado, mouse ou controle), os nomes das teclas e a vibração.

static var no_controle := false
static var no_mouse := false
static var letras := false ## anda com letras (WASD ou as que escolheu), e não com as setas
## Quem confirma com Espaço vê "Espaço" nas dicas, e não Z: vale a última tecla que a pessoa usou para aquilo.
static var _usa := {} ## ação → a tecla que a pessoa prefere
static var vibra := true

## Chamar com tudo que chega: decide que desenho de tecla mostrar.
static func ouvir(ev: InputEvent) -> void:
	if ev is InputEventJoypadButton and ev.pressed or ev is InputEventJoypadMotion and absf(ev.axis_value) > 0.5: no_controle = true; no_mouse = false
	elif ev is InputEventMouseButton: no_controle = false; no_mouse = true
	elif ev is InputEventKey and ev.pressed:
		no_controle = false; no_mouse = false
		var k := Teclas.codigo(ev); var a := Teclas.acao_de(k)
		if a in Teclas.DIRECOES: letras = not k in SETAS
		elif a != "" and not k in Teclas.FIXAS: _usa[a] = k

static func nome(acao: String) -> String:
	if no_controle: return "alavanca" if acao == "andar" else Teclas.nome(Teclas.principal(acao, true))
	if acao == "andar": return "setas"
	return Teclas.nome(_usa[acao] if _usa.get(acao, -1) in Teclas.mapa[acao] else Teclas.principal(acao))
## Para onde só cabe uma letra: a que a pessoa usa, ou outra que faça o mesmo.
static func curto(acao: String) -> String:
	var t := nome(acao)
	if t.length() == 1 or no_controle: return t
	for k in Teclas.mapa[acao]: if not Teclas.do_controle(k) and Teclas.nome(k).length() == 1: return Teclas.nome(k)
	return t.left(1)
## A letra de cada lado, na ordem cima, direita, baixo, esquerda; vazio onde a pessoa anda com a seta.
static func letra(i: int) -> String:
	for k in Teclas.mapa[Teclas.DIRECOES[i]]: if not Teclas.do_controle(k) and not k in SETAS: return Teclas.nome(k)
	return ""
const SETAS := [KEY_UP, KEY_RIGHT, KEY_DOWN, KEY_LEFT]
static func esquecer() -> void: no_controle = false; no_mouse = false; letras = false; _usa = {}

## fraco e forte vão de 0 a 1. Sem controle na mão, não faz nada.
static func vibrar(fraco: float, forte: float, tempo: float) -> void:
	if not vibra or not no_controle: return
	for q in Input.get_connected_joypads(): Input.start_joy_vibration(q, fraco, forte, tempo)

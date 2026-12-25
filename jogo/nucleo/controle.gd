class_name Controle
## O que a mão da pessoa está usando agora (teclado, mouse ou controle), os nomes das teclas e a vibração.

const TECLAS := { "confirmar": "Z", "voltar": "X", "correr": "Shift", "caderno": "C", "andar": "setas" }
const BOTOES := { "confirmar": "A", "voltar": "B", "correr": "X", "caderno": "Y", "andar": "alavanca" }

## Quem confirma com Espaço vê "Espaço" nas dicas, e não Z: vale a última tecla que a pessoa usou para aquilo.
const NOMES := { KEY_Z: "Z", KEY_ENTER: "Enter", KEY_KP_ENTER: "Enter", KEY_SPACE: "Espaço", KEY_E: "E", KEY_X: "X", KEY_BACKSPACE: "Apaga", KEY_C: "C", KEY_SHIFT: "Shift" }
const PARA := { KEY_Z: "confirmar", KEY_ENTER: "confirmar", KEY_SPACE: "confirmar", KEY_E: "confirmar", KEY_X: "voltar", KEY_BACKSPACE: "voltar" }
const LETRAS := [KEY_W, KEY_D, KEY_S, KEY_A] ## na ordem em que a Tecla desenha: cima, direita, baixo, esquerda

static var no_controle := false
static var no_mouse := false
static var letras := false ## anda com WASD, e não com as setas
static var _usa := {} ## ação → a tecla que a pessoa prefere
static var vibra := true

## Chamar com tudo que chega: decide que desenho de tecla mostrar.
static func ouvir(ev: InputEvent) -> void:
	if ev is InputEventJoypadButton and ev.pressed or ev is InputEventJoypadMotion and absf(ev.axis_value) > 0.5: no_controle = true; no_mouse = false
	elif ev is InputEventMouseButton: no_controle = false; no_mouse = true
	elif ev is InputEventKey and ev.pressed:
		no_controle = false; no_mouse = false
		var k: int = ev.physical_keycode
		if k in LETRAS: letras = true
		elif k in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]: letras = false
		elif PARA.has(k): _usa[PARA[k]] = k

static func nome(acao: String) -> String:
	if no_controle: return BOTOES.get(acao, acao)
	return NOMES[_usa[acao]] if _usa.has(acao) else TECLAS.get(acao, acao)
## Para onde só cabe uma letra.
static func curto(acao: String) -> String: var t := nome(acao); return t if t.length() == 1 else TECLAS[acao]
static func esquecer() -> void: no_controle = false; no_mouse = false; letras = false; _usa = {}

## fraco e forte vão de 0 a 1. Sem controle na mão, não faz nada.
static func vibrar(fraco: float, forte: float, tempo: float) -> void:
	if not vibra or not no_controle: return
	for q in Input.get_connected_joypads(): Input.start_joy_vibration(q, fraco, forte, tempo)

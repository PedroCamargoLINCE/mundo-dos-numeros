class_name Controle
## O que a mão da pessoa está usando agora (teclado ou controle), os nomes das teclas e a vibração.

const TECLAS := { "confirmar": "Z", "voltar": "X", "correr": "Shift", "caderno": "C", "andar": "setas" }
const BOTOES := { "confirmar": "A", "voltar": "B", "correr": "X", "caderno": "Y", "andar": "alavanca" }

static var no_controle := false
static var vibra := true

## Chamar com tudo que chega: decide que desenho de tecla mostrar.
static func ouvir(ev: InputEvent) -> void:
	if ev is InputEventJoypadButton and ev.pressed or ev is InputEventJoypadMotion and absf(ev.axis_value) > 0.5: no_controle = true
	elif ev is InputEventKey or ev is InputEventMouseButton: no_controle = false

static func nome(acao: String) -> String: return (BOTOES if no_controle else TECLAS).get(acao, acao)

## fraco e forte vão de 0 a 1. Sem controle na mão, não faz nada.
static func vibrar(fraco: float, forte: float, tempo: float) -> void:
	if not vibra or not no_controle: return
	for q in Input.get_connected_joypads(): Input.start_joy_vibration(q, fraco, forte, tempo)

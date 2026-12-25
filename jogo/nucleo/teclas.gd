class_name Teclas
## Que tecla faz o quê, e a troca feita por quem joga. Código abaixo de 32 é botão de controle; o resto é a posição da tecla no teclado.

const FABRICA := {
	"cima": [KEY_UP, KEY_W, JOY_BUTTON_DPAD_UP], "baixo": [KEY_DOWN, KEY_S, JOY_BUTTON_DPAD_DOWN], "esquerda": [KEY_LEFT, KEY_A, JOY_BUTTON_DPAD_LEFT], "direita": [KEY_RIGHT, KEY_D, JOY_BUTTON_DPAD_RIGHT],
	"confirmar": [KEY_Z, KEY_ENTER, KEY_SPACE, KEY_E, JOY_BUTTON_A], "voltar": [KEY_X, KEY_ESCAPE, KEY_BACKSPACE, JOY_BUTTON_B], "caderno": [KEY_C, KEY_TAB, KEY_ESCAPE, JOY_BUTTON_START, JOY_BUTTON_Y], "correr": [KEY_SHIFT, JOY_BUTTON_X],
}
const DIRECOES := ["cima", "direita", "baixo", "esquerda"] ## na ordem em que a Tecla desenha
## Estas não trocam: são a saída de emergência, a tela cheia e os atalhos da mesa da luta.
const FIXAS := [KEY_ESCAPE, KEY_F11, KEY_Q, KEY_TAB, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, JOY_BUTTON_START, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]
const EIXOS := { "cima": [JOY_AXIS_LEFT_Y, -1.0], "baixo": [JOY_AXIS_LEFT_Y, 1.0], "esquerda": [JOY_AXIS_LEFT_X, -1.0], "direita": [JOY_AXIS_LEFT_X, 1.0] }
const MENUS := { "cima": "ui_up", "baixo": "ui_down", "esquerda": "ui_left", "direita": "ui_right", "confirmar": "ui_accept" }
const NOMES := { KEY_ENTER: "Enter", KEY_KP_ENTER: "Enter", KEY_SPACE: "Espaço", KEY_BACKSPACE: "Apaga", KEY_ESCAPE: "Esc", KEY_TAB: "Tab", KEY_SHIFT: "Shift", KEY_CTRL: "Ctrl", KEY_ALT: "Alt", KEY_DELETE: "Del", KEY_UP: "↑", KEY_DOWN: "↓", KEY_LEFT: "←", KEY_RIGHT: "→" }
const BOTOES := { JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_START: "Start", JOY_BUTTON_BACK: "Back", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3" }

static var mapa := FABRICA.duplicate(true)

static func do_controle(k: int) -> bool: return k < 32
## O código do que foi apertado, ou -1 se não é tecla nem botão.
static func codigo(ev: InputEvent) -> int:
	if ev is InputEventJoypadButton: return ev.button_index
	if ev is InputEventKey: return ev.physical_keycode if ev.physical_keycode else ev.keycode
	return -1

## A tecla passa a fazer isto, e na frente das outras. Quem perdeu a última que tinha fica com a que sobrou da troca: nenhuma ação fica sem tecla.
static func trocar(acao: String, k: int) -> bool:
	if k < 0 or k in FIXAS or do_controle(k) and not BOTOES.has(k): return false
	var antes := principal(acao, do_controle(k))
	if antes == k: return true
	for a in mapa:
		if a == acao or not k in mapa[a]: continue
		mapa[a].erase(k)
		if principal(a, do_controle(k)) < 0 and antes >= 0: mapa[acao].erase(antes); mapa[a].push_front(antes)
	mapa[acao].erase(k); mapa[acao].push_front(k)
	return true

## A primeira tecla (ou botão) da ação; as fixas não contam, porque não são de ninguém. -1 se não há.
static func principal(acao: String, controle := false) -> int:
	for k in mapa[acao]: if do_controle(k) == controle and not k in [KEY_ESCAPE, KEY_TAB, JOY_BUTTON_START]: return k
	return -1
static func acao_de(k: int) -> String:
	for a in mapa: if k in mapa[a]: return a
	return ""

static func nome(k: int) -> String:
	if do_controle(k): return BOTOES.get(k, "?")
	if NOMES.has(k): return NOMES[k]
	var aqui := DisplayServer.keyboard_get_keycode_from_physical(k) if DisplayServer.get_name() != "headless" else k
	return OS.get_keycode_string(aqui if aqui else k)

## Só o que mudou vai para o arquivo de ajustes, para tecla nova de fábrica chegar a quem nunca trocou nada.
static func trocas() -> Dictionary:
	var r := {}
	for a in mapa: if mapa[a] != FABRICA[a]: r[a] = mapa[a].duplicate()
	return r
static func aplicar(q: Dictionary) -> void:
	mapa = FABRICA.duplicate(true)
	for a in q: if mapa.has(a) and q[a] is Array and q[a].size(): mapa[a] = q[a].duplicate()
	for a in mapa:
		if not InputMap.has_action(a): InputMap.add_action(a, 0.4)
		InputMap.action_erase_events(a)
		var evs: Array[InputEvent] = []
		for k in mapa[a]:
			if do_controle(k): var b := InputEventJoypadButton.new(); b.button_index = k; evs.append(b)
			else: var t := InputEventKey.new(); t.physical_keycode = k; evs.append(t)
		if EIXOS.has(a): var x := InputEventJoypadMotion.new(); x.axis = EIXOS[a][0]; x.axis_value = EIXOS[a][1]; evs.append(x)
		for ev in evs: InputMap.action_add_event(a, ev)
		if not MENUS.has(a): continue
		InputMap.action_erase_events(MENUS[a])
		if a == "confirmar": var n := InputEventKey.new(); n.physical_keycode = KEY_KP_ENTER; evs.append(n)
		for ev in evs: InputMap.action_add_event(MENUS[a], ev)

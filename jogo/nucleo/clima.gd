class_name Clima
## O lugar também briga. Um mapa com `clima tique` põe o relógio da torre dentro da caixa; a primeira luta ali vem com uma fala, de quem estiver no grupo.
## tique: os golpes andam aos trancos, no passo do relógio · vento: rajadas empurram você e tudo que voa · lampada: a luz falha e volta

const TODOS := {
	"tique": [["cinco", "Está ouvindo? O relógio manda em tudo aqui dentro. Até no soco dos outros."], ["voce", "Tique. Eles só andam no tique."]],
	"vento": [["una", "Segura no chão! Eu não peso nada e você pesa menos do que acha!"], ["voce", "Que vento é esse?"]],
	"lampada": [["cinco", "Essa lâmpada é do tempo da minha avó. Quando ela piscar, lembra onde eles estavam."], ["voce", "A luz está falhando."]],
}
const TIQUE := 0.56
## Em que velocidade os golpes andam neste instante. Na média dá um.
static func passo(clima: String, t: float) -> float: return (1.75 if fposmod(t, TIQUE) < TIQUE / 2 else 0.25) if clima == "tique" else 1.0
## Para onde a rajada empurra, em pontos por segundo. Uma para cada lado, com calmaria no meio.
static func rajada(clima: String, t: float) -> float:
	if clima != "vento" or t < 1.0: return 0.0
	var v := sin((t - 1.0) * 1.9); return 125.0 * signf(v) * smoothstep(0.25, 0.8, absf(v))
## De 0 (acesa) a 1 (apagada). Pisca de leve antes de apagar.
static func escuro(clima: String, t: float) -> float:
	if clima != "lampada" or t < 1.2: return 0.0
	var f := fposmod(t - 1.2, 2.1)
	return 0.55 if f < 0.07 or f > 0.13 and f < 0.18 else 0.0 if f < 0.3 else 1.0 if f < 1.05 else 0.0

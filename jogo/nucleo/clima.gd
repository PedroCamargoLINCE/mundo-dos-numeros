class_name Clima
## O lugar também briga. Um mapa com `clima tique` põe o relógio da torre dentro da caixa; a primeira luta ali vem com uma fala, de quem estiver no grupo.
## tique: os golpes andam aos trancos, no passo do relógio · vento: rajadas empurram você e tudo que voa · lampada: a luz falha e volta
## holofote: um facho varre a caixa; iluminado, tudo vem mais depressa, e no escuro eles atiram de memória · gelo: você demora a sair e demora a parar · fio: o crochê no chão prende o pé; pulando, não

const TODOS := {
	"tique": [["cinco", "Está ouvindo? O relógio manda em tudo aqui dentro. Até no soco dos outros."], ["voce", "Tique. Eles só andam no tique."]],
	"vento": [["una", "Segura no chão! Eu não peso nada e você pesa menos do que acha!"], ["voce", "Que vento é esse?"]],
	"lampada": [["cinco", "Essa lâmpada é do tempo da minha avó. Quando ela piscar, lembra onde eles estavam."], ["voce", "A luz está falhando."]],
	"holofote": [["treze", "Fica fora da luz. No escuro eles atiram de *memória*, e a memória aqui é péssima."], ["voce", "A luz está me procurando."]],
	"gelo": [["menosQuatro", "O chão daqui não tem freio. *Pensa antes de ir.*"], ["cinco", "Eu danço em qualquer chão. Neste aqui eu caio."], ["voce", "Meu pé foi e eu fiquei."]],
	"fio": [["treze", "É tudo crochê. O chão também. Levanta o pé, senão ela te *termina*."], ["cinco", "Cuidado com o barbante. Pula, que ele não pega."], ["voce", "O chão está agarrando."]],
}
const TIQUE := 0.56
const FACHO := 82.0 ## meia largura do holofote
const FIOS := [[Vector2(70, -10), Vector2(270, 246)], [Vector2(330, 246), Vector2(560, -10)], [Vector2(-10, 60), Vector2(650, 190)]]
static func facho(t: float) -> float: return 320.0 + 285.0 * sin(t * 1.15 - 1.3)
static func na_luz(clima: String, o: Vector2, t: float) -> bool: return clima == "holofote" and absf(o.x - facho(t)) < FACHO
## O quanto o lugar deixa você andar.
static func pisa(clima: String, o: Vector2) -> float:
	return 0.45 if clima == "fio" and FIOS.any(func(f): return Geometry2D.get_closest_point_to_segment(o, f[0], f[1]).distance_to(o) < 13) else 1.0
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

class_name Quadros
## As ilustrações de tela cheia. Uma por linha. Como desenhar e como usar: docs/ARTE.md.
##   camadas: [arquivo em arte/quadros/ sem .png, quanto acompanha a câmera (0 = céu parado, 1 = primeiro plano)]
##   gente:   q (nome de quem fala nas cenas, "eu", ou um dicionário de Pessoa), x, y (pé, numa tela de 1280×720), alt, olhar, humor, vira, gira, camada, tom
##   clima:   po, cinza, chuva, folhas, brasa, neve (climaCor: cor da paleta)
##   camera:  de onde [x, y, aproximação] até onde [x, y, aproximação], em quantos segundos
const TODOS := {
	"vilaManha": { "paleta": "vila", "camadas": [["vilaManha_0", 0.1], ["vilaManha_1", 0.3], ["vilaManha_2", 0.7], ["vilaManha_3", 1.0]], "clima": "po", "camera": [46, 6, 1.12, -30, 0, 1.0, 22] },
	"mesaSoma": { "paleta": "pomar_dentro", "camadas": [["mesaSoma_0", 0.25], ["mesaSoma_1", 0.6], ["mesaSoma_2", 0.8], ["mesaSoma_3", 1.0]], "gente": [{ "q": "eu", "x": 432, "y": 452, "alt": 236, "olhar": [1, 0.1], "humor": "triste", "camada": 1 }], "clima": "po", "camera": [-40, 0, 1.16, 50, 0, 1.04, 18] },
	"abracoVo": { "paleta": "vila_dentro", "camadas": [["abracoVo_0", 0.25], ["abracoVo_1", 0.6], ["abracoVo_2", 0.7], ["abracoVo_3", 1.0]], "gente": [{ "q": "Vó Nove", "x": 606, "y": 470, "alt": 250, "olhar": [1, 0.2], "gira": 7, "camada": 1 }, { "q": "eu", "x": 700, "y": 472, "alt": 232, "olhar": [-1, 0], "humor": "dorme", "gira": -8, "camada": 1 }], "clima": "po", "camera": [0, 0, 1.0, 20, -14, 1.14, 20] },
	# Abaixo de Zero: os cinco que a história pediu (a pintura vem em seguida; por ora, a gente e o clima)
	"lagoZero": { "paleta": "abaixo", "fundo": "cor3", "camadas": [["lagoZero_0", 0.08], ["lagoZero_1", 0.25], ["lagoZero_2", 0.6], ["lagoZero_3", 0.6], ["lagoZero_4", 1.0]], "gente": [{ "q": "Sobrante zerado", "x": 372, "y": 474, "alt": 200, "humor": "dorme", "sombra": false, "tom": "#d4e6f4", "camada": 2 }, { "q": "Dividido zerado", "x": 646, "y": 462, "alt": 200, "humor": "dorme", "sombra": false, "tom": "#d4e6f4", "camada": 2 }, { "q": "Madrinha zerada", "x": 926, "y": 478, "alt": 200, "humor": "dorme", "sombra": false, "tom": "#d4e6f4", "camada": 2 }], "clima": "cinza", "climaCor": "chao", "camera": [0, 26, 1.32, 0, 0, 1.0, 24] },
	"cartaLeilao": { "paleta": "penhor_dentro", "fundo": "parede" },
	"tresBatidas": { "paleta": "avesso_dentro", "fundo": "parede" },
	"abracoOito": { "paleta": "abaixo", "fundo": "cor3", "clima": "cinza" },
	"dezoito": { "paleta": "avesso_dentro", "fundo": "tinta" },
}

class_name Paletas
## Cada região é uma impressão em poucas cores: papel, contorno (tinta) e três tintas da vez.

const FIXAS := { "regua": "#7d89a8", "claro": "#ffffff", "lenco": "#e8213a", "ouro": "#ffd23f" }
const TODAS := {
	"vila": { "chao": "#e6f0ff", "grade": "#bed5f8", "caminho": "#ffd2c4", "tinta": "#17246b", "cor1": "#ff5a47", "cor2": "#ffc21f", "cor3": "#2fb4e4", "arvores": ["#2fb4e4", "#1f9fd6", "#62cdf0"], "agua": "#3b86ea", "mato": "#7cbcf0", "parede": "#ff8f7d", "fora": "#e6f0ff" },
	"vila_dentro": { "chao": "#ffdf8c", "grade": "#f5cd66", "caminho": "#ffcfc2", "tinta": "#17246b", "cor1": "#ff5a47", "cor2": "#ff9d1f", "cor3": "#2fb4e4", "arvores": ["#2fb4e4"], "agua": "#3b86ea", "mato": "#e5b93f", "parede": "#ff8674", "fora": "#17246b" },
	"pomar": { "chao": "#ffc92b", "grade": "#f4b70e", "caminho": "#ffe7a0", "tinta": "#40165c", "cor1": "#ff4f6d", "cor2": "#ff7a1a", "cor3": "#23a7a0", "arvores": ["#ff5a3c", "#ff7f22", "#ee3a6c"], "agua": "#23a7a0", "mato": "#e48d00", "parede": "#ff7a1a", "fora": "#ffc92b" },
	"pomar_dentro": { "chao": "#9cc4bd", "grade": "#87b3ac", "caminho": "#ffe79a", "tinta": "#2a1546", "cor1": "#ff4f6d", "cor2": "#ffcb2e", "cor3": "#e4f3ee", "arvores": ["#ff5a3c"], "agua": "#23a7a0", "mato": "#5f918b", "parede": "#4a7f86", "fora": "#2a1546" },
}
static func de(mapa: Dictionary) -> Dictionary:
	var k: String = mapa.regiao + ("_dentro" if mapa.dentro and TODAS.has(mapa.regiao + "_dentro") else "")
	return TODAS[k]
## Aceita nome da paleta ("cor1", "tinta", "regua") ou cor em hexadecimal.
static func cor(nome: String, p: Dictionary) -> String:
	return p.get(nome, FIXAS.get(nome, nome if nome.begins_with("#") else "#ff00ff"))

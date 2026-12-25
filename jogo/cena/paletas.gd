class_name Paletas
## Cada região é uma impressão em poucas cores: papel, contorno (tinta) e três tintas da vez.

const FIXAS := { "regua": "#7d89a8", "claro": "#ffffff", "lenco": "#e8213a", "ouro": "#ffd23f" }
const TODAS := {
	"vila": { "chao": "#e6f0ff", "grade": "#bed5f8", "caminho": "#ffd2c4", "tinta": "#17246b", "cor1": "#ff5a47", "cor2": "#ffc21f", "cor3": "#2fb4e4", "arvores": ["#2fb4e4", "#1f9fd6", "#62cdf0"], "agua": "#3b86ea", "mato": "#7cbcf0", "parede": "#ff8f7d", "fora": "#e6f0ff" },
	"vila_dentro": { "chao": "#ffdf8c", "grade": "#f5cd66", "caminho": "#ffcfc2", "tinta": "#17246b", "cor1": "#ff5a47", "cor2": "#ff9d1f", "cor3": "#2fb4e4", "arvores": ["#2fb4e4"], "agua": "#3b86ea", "mato": "#e5b93f", "parede": "#ff8674", "fora": "#17246b" },
	"pomar": { "chao": "#ffc92b", "grade": "#f4b70e", "caminho": "#ffe7a0", "tinta": "#40165c", "cor1": "#ff4f6d", "cor2": "#ff7a1a", "cor3": "#23a7a0", "arvores": ["#ff5a3c", "#ff7f22", "#ee3a6c"], "agua": "#23a7a0", "mato": "#e48d00", "parede": "#ff7a1a", "fora": "#ffc92b" },
	"estrada": { "chao": "#fde6c2", "grade": "#f5d29a", "caminho": "#fff8e6", "tinta": "#43204f", "cor1": "#f4552f", "cor2": "#f7b500", "cor3": "#3f9f92", "arvores": ["#3f9f92", "#75bfa4", "#f7b500"], "agua": "#4aa3df", "mato": "#d8a256", "parede": "#f4a06b", "fora": "#fde6c2" },
	"estrada_dentro": { "chao": "#c98f5e", "grade": "#b57b4b", "caminho": "#fff8e6", "tinta": "#43204f", "cor1": "#f4552f", "cor2": "#f7b500", "cor3": "#75d0c2", "arvores": ["#3f9f92"], "agua": "#4aa3df", "mato": "#a36a3c", "parede": "#fde6c2", "fora": "#43204f" },
	"desparelha": { "chao": "#cdf3dc", "grade": "#a4e2c0", "caminho": "#f6d7ec", "tinta": "#511238", "cor1": "#ff4b8b", "cor2": "#ff9d1c", "cor3": "#12a5a0", "arvores": ["#ff9d1c", "#ff4b8b", "#ffc75f"], "agua": "#12a5a0", "mato": "#6fcf9c", "parede": "#ff8fb6", "fora": "#cdf3dc" },
	"desparelha_dentro": { "chao": "#ffd3a1", "grade": "#f8bd7e", "caminho": "#f6d7ec", "tinta": "#511238", "cor1": "#ff4b8b", "cor2": "#ff9d1c", "cor3": "#12a5a0", "arvores": ["#12a5a0"], "agua": "#12a5a0", "mato": "#6fcf9c", "parede": "#7fdcbc", "fora": "#511238" },
	"porao_dentro": { "chao": "#7d6a9c", "grade": "#6f5c8e", "caminho": "#9a86ba", "tinta": "#241238", "cor1": "#ff4b8b", "cor2": "#ffc21f", "cor3": "#3fd6c4", "arvores": ["#3fd6c4"], "agua": "#2f8f9e", "mato": "#5d4a7c", "parede": "#5b4680", "fora": "#241238" },
	"torre_dentro": { "chao": "#ffe3ec", "grade": "#f8c6d6", "caminho": "#ffffff", "tinta": "#511238", "cor1": "#ff4b8b", "cor2": "#e6a13a", "cor3": "#12a5a0", "arvores": ["#12a5a0"], "agua": "#12a5a0", "mato": "#6fcf9c", "parede": "#e6a13a", "fora": "#511238" },
	"pomar_dentro": { "chao": "#9cc4bd", "grade": "#87b3ac", "caminho": "#ffe79a", "tinta": "#2a1546", "cor1": "#ff4f6d", "cor2": "#ffcb2e", "cor3": "#e4f3ee", "arvores": ["#ff5a3c"], "agua": "#23a7a0", "mato": "#5f918b", "parede": "#4a7f86", "fora": "#2a1546" },
}
static func de(mapa: Dictionary) -> Dictionary:
	var k: String = mapa.regiao + ("_dentro" if mapa.dentro and TODAS.has(mapa.regiao + "_dentro") or not TODAS.has(mapa.regiao) else "")
	return TODAS[k]
## Aceita nome da paleta ("cor1", "tinta", "regua") ou cor em hexadecimal.
static func cor(nome: String, p: Dictionary) -> String:
	return p.get(nome, FIXAS.get(nome, nome if nome.begins_with("#") else "#ff00ff"))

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
	"parelha": { "chao": "#e9e2ff", "grade": "#cfc3f7", "caminho": "#fff3d6", "tinta": "#2b1a5e", "cor1": "#e8427c", "cor2": "#ffb92e", "cor3": "#3f8ef0", "arvores": ["#8f7cf0", "#b3a4ff", "#e8427c"], "agua": "#3f8ef0", "mato": "#a993f2", "parede": "#c9b8ff", "fora": "#e9e2ff" },
	"parelha_noite": { "chao": "#453f8c", "grade": "#3e3880", "caminho": "#6f66b8", "tinta": "#14103c", "cor1": "#ff5f93", "cor2": "#ffc64a", "cor3": "#58a2ff", "arvores": ["#4f49a8", "#5f57c0", "#8b3f7c"], "agua": "#2c62b4", "mato": "#5c54a4", "parede": "#5a52b0", "fora": "#453f8c" },
	"parelha_dentro": { "chao": "#f7dcc4", "grade": "#edc7a6", "caminho": "#fff3d6", "tinta": "#2b1a5e", "cor1": "#e8427c", "cor2": "#ffb92e", "cor3": "#3f8ef0", "arvores": ["#8f7cf0"], "agua": "#3f8ef0", "mato": "#a993f2", "parede": "#b8a6ff", "fora": "#2b1a5e" },
	"motel_dentro": { "chao": "#b83a5e", "grade": "#a82e52", "caminho": "#ffd2c4", "tinta": "#2a0d30", "cor1": "#ff5c8a", "cor2": "#ffc94a", "cor3": "#4fd0d8", "arvores": ["#4fd0d8"], "agua": "#4fd0d8", "mato": "#8d2348", "parede": "#ff9db2", "fora": "#2a0d30" },
	"avulsos_dentro": { "chao": "#8fa3b8", "grade": "#7f94aa", "caminho": "#b8c6d6", "tinta": "#1b2440", "cor1": "#e8427c", "cor2": "#e3b341", "cor3": "#5cc3d6", "arvores": ["#5cc3d6"], "agua": "#4a7fa5", "mato": "#6e849c", "parede": "#5f748c", "fora": "#1b2440" },
	"palacio_dentro": { "chao": "#dff3fb", "grade": "#bfe2f2", "caminho": "#ffffff", "tinta": "#1d1f5c", "cor1": "#e8427c", "cor2": "#e0a838", "cor3": "#6f7df2", "arvores": ["#6f7df2"], "agua": "#6fb9f2", "mato": "#a9cfe6", "parede": "#a9b4ff", "fora": "#1d1f5c" },
	"noite": { "chao": "#4a4f96", "grade": "#434786", "caminho": "#6a6fc0", "tinta": "#171a47", "cor1": "#ff7a6b", "cor2": "#ffcf57", "cor3": "#6fc3f2", "arvores": ["#3d8f9c", "#357aa0", "#5a5fc4"], "agua": "#2f6fb8", "mato": "#383c78", "parede": "#5a5fc4", "fora": "#4a4f96" },
	"pomar_dentro": { "chao": "#9cc4bd", "grade": "#87b3ac", "caminho": "#ffe79a", "tinta": "#2a1546", "cor1": "#ff4f6d", "cor2": "#ffcb2e", "cor3": "#e4f3ee", "arvores": ["#ff5a3c"], "agua": "#23a7a0", "mato": "#5f918b", "parede": "#4a7f86", "fora": "#2a1546" },
}
static func de(mapa: Dictionary) -> Dictionary:
	var k: String = mapa.regiao + ("_dentro" if mapa.dentro and TODAS.has(mapa.regiao + "_dentro") or not TODAS.has(mapa.regiao) else "")
	return TODAS[k]
## Aceita nome da paleta ("cor1", "tinta", "regua") ou cor em hexadecimal.
static func cor(nome: String, p: Dictionary) -> String:
	return p.get(nome, FIXAS.get(nome, nome if nome.begins_with("#") else "#ff00ff"))

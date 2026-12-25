class_name Bichos
## Quem se enfrenta. Nas cenas e mapas, "tipo@valor" troca só o valor.
## padrao = a sequência de intenções; LOGICA = comportamento especial de chefes.

static var TODOS := {
	"resto": { "nome": "Resto", "valor": "1", "visual": "resto", "resto": true, "xp": 2, "virgulas": 2, "padrao": ["atacar"],
		"sobre": "O que sobra quando uma conta não fecha. Não tem facção nem nome, só fome." },
	"restao": { "nome": "Restão", "valor": "7", "visual": "resto", "resto": true, "xp": 6, "virgulas": 6, "padrao": ["atacar", { "t": "operar", "sinal": "+", "com": "1" }],
		"sobre": "Vários Restos que se juntaram. Continuam com fome." },
	"fiscalSeis": { "nome": "Fiscal Seis", "valor": "6", "veste": "quepe", "cor": "regua", "xp": 7, "padrao": ["atacar", { "t": "fechar", "sinal": "−" }],
		"sobre": "Agente da Régua. Mede tudo, até o silêncio." },
	"oito": { "nome": "Fiscal Oito", "valor": "8", "veste": "quepe", "cor": "regua", "forca": 1.15, "xp": 16, "virgulas": 8, "regras": { "nao_zera": true },
		"padrao": [
			{ "t": "atacar", "fala": "Cada número no seu lugar!" },
			{ "t": "operar", "sinal": "+", "com": "1", "fala": "Isto não é uma operação. É um… reforço regulamentar." },
			"atacar",
			{ "t": "fechar", "sinal": "−", "fala": "Artigo primeiro: ninguém tira nada de ninguém." },
		],
		"sobre": "Correto, orgulhoso e com medo de altura. Dorme de lado e sonha que é outra coisa." },
}

static var LOGICA := {
	"oito": { "ao_mudar": _oito },
}

static func _oito(_b: Batalha, i: Dictionary, _antes: Vector3i, ev: Array) -> void:
	if not N.zero(i.valor): return
	i.valor = N.de(8)
	ev.append({ "t": "disse", "uid": i.uid, "texto": "Zerar um fiscal? O regulamento não prevê. Então não aconteceu." })
	ev.append({ "t": "cresceu", "uid": i.uid, "sinal": "+", "com": N.de(8), "antes": N.de(0), "depois": N.de(8) })

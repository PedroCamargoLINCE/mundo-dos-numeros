class_name Itens
## Coisas de bolso. cura e tinta funcionam na luta; cura também funciona no caderno.
const TODOS := {
	"pao": { "nome": "Pão na chapa", "cura": 12, "preco": 6, "sobre": "Recupera 12 de integridade. Tem um fio de cabelo. Não é seu." },
	"cafe": { "nome": "Café coado", "tinta": 4, "preco": 8, "sobre": "Na luta, devolve 4 de tinta. Tem gosto de meia e de esperança." },
	"rapadura": { "nome": "Rapadura", "cura": 28, "preco": 15, "sobre": "Recupera 28 de integridade. Dura feito cobrador. Já foi usada como arma, com sucesso." },
	"documento": { "nome": "Documento falso", "preco": 18, "guarda": true, "sobre": "Mostre numa blitz. Está escrito “falso” atrás. Você se chama Osvaldo." },
	"gorro": { "nome": "Gorro de uma orelha só", "preco": 32, "guarda": true, "passivo": { "vida": 4 }, "sobre": "Esquenta metade e irrita a outra. Cada um do grupo ganha 4 de integridade máxima." },
	"cachecol": { "nome": "Cachecol sem fim", "preco": 40, "guarda": true, "passivo": { "inicio": 1 }, "sobre": "Alguém começou e não soube parar. Já aconteceu com todo mundo. As lutas começam com 1 de tinta a mais." },
	"meia": { "nome": "Par de meias iguais", "chave": true, "sobre": "Em Desparelha isto dá conversa, boato e, para algumas pessoas, calor." },
	"cracha": { "nome": "Crachá da Conselheira Quinze", "chave": true, "sobre": "A foto está riscada por cima. O nome ainda vale." },
	"esse": { "nome": "S comprido", "chave": true, "sobre": "Primeira peça da Integral. É um S de soma, esticado para caber todo mundo." },
	"caderno": { "nome": "Caderno da Una", "chave": true, "sobre": "Metade desenhos, metade crimes. Alguns desenhos também são crimes." },
	"tracinho": { "nome": "Tracinho do Seu Sete", "chave": true, "sobre": "Sem ele, um Sete é só um Um de porre." },
}

class_name Empreitadas
## Lutas que não acabam quando todo mundo cai. Na cena: `luta capanga@17 empreitada=salao`.
## segura: chega gente nova sempre que cai alguém, e vocês só precisam estar de pé depois de tantas rodadas.
## puxa: a cada rodada um dos inimigos, em vez de bater, arrasta alguém para fora. Conta nele, e ele larga e volta a bater.
## Quem é arrastado é gente (`preso`, um nome de dados/gente.gd) ou uma coisa que um de vocês veste (`coisa`), e aí quem reclama é a lista `quem`.
## O jogo não mostra contador: quem está na cena é que diz a quantas anda. `falas` é uma por rodada, na boca de um herói presente (o primeiro da lista que estiver de pé).
const TODAS := {
	"salao": {
		"t": "segura", "rodadas": 4, "reforco": ["capanga@19", "capanga@13", "gemeo@29", "capanga@23"], "quem": ["meia", "cinco", "voce"],
		"falas": ["A cozinha tem uma porta só, e o salão está cheio. Segurem *esta* que eu cuido da outra.", "Saíram doze. A cozinheira não vai sem as panelas.", "Metade. As panelas foram na frente.", "Falta a mesa do fundo. Eles querem *pagar a conta*."],
		"fim": "Saiu todo mundo! Quer dizer. Menos nós.",
	},
	"penhora": {
		"t": "puxa", "passos": 3, "marca": "levou_viola", "coisa": "violao", "alvo": "a viola", "quem": ["cinco", "voce"],
		"falas": ["Ei. *Ei!* Tira a mão! Essa viola não está em contrato nenhum!", "Pelo braço não! Segura pelo CORPO dela, animal!", "Ela desafina no sol! ELA DESAFINA NO SOL!"],
		"larga": "O bem fica *retido*. Primeiro a gente resolve a pessoa física.", "levou": "Levaram. Eles levaram a minha viola.",
	},
	"velho": {
		"t": "puxa", "passos": 3, "marca": "levou_velho", "preso": "Noventa e Nove", "alvo": "o velho",
		"falas": ["Eu não estou na lista! Eu *decorei* a lista!", "O meu sapato ficou! Ô, moço! O *sapato*!", "Diz para a minha irmã que a chave está no vaso!"],
		"larga": "Está bem, está bem! Fica aí, vô. Eu já volto.", "levou": "Faltava *um*…",
	},
}

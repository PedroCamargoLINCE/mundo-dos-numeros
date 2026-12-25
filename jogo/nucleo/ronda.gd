class_name Ronda
## Briga faz barulho. Se o seu número está no cartaz, alguém ouve: no começo da terceira rodada vem um apito longe,
## na quarta ele está na esquina, e na quinta quem apitou entra na luta. Quem acaba antes não vê ninguém.
## Só em luta de rua: chefe, aula, empreitada e luta de que não se foge têm o seu próprio tempo.
const LONGE := 3
const ESQUINA := 4
const CHEGA := 5
const ALIVIO := 25 ## quem atendeu ao apito não está mais procurando

## Quem ouve, em cada região: [a partir de que nível, quem].
const QUEM := {
	"estrada": [[1, "fiscalTres"], [6, "fiscalNove"]], "desparelha": [[1, "fiscalTres"], [5, "fiscalNove"]], "torre": [[1, "fiscalNove"]],
	"parelha": [[1, "duplaB@14"]], "motel": [[1, "duplaB@14"]], "avulsos": [[1, "duplaB"]], "palacio": [[1, "duplaB@22"]],
	"noite": [[1, "capanga@13"]], "baixa": [[1, "capanga@13"]], "crivo": [[1, "capanga@19"]],
}
const CHEGOU := {
	"fiscal": ["Que barulheira de conta é essa?", "Eu ouvi um *vezes*. Eu sei o que eu ouvi.", "Ninguém sai! …Ai, meu joelho. Ninguém sai."],
	"familia": ["Falaram que tinha festa.", "A Madrinha não dorme com esse barulho."],
}
## Na primeira vez no jogo, alguém repara no apito.
const OUVIU := { "una": "Apito. Lá longe. *Por enquanto* lá longe.", "cinco": "Isso é apito. A gente devia estar acabando.", "voce": "Apito. Ainda está longe." }

static func de(m: Mundo, op: Dictionary) -> String:
	if not Procurado.sou(m) or ["chefe", "tutorial", "empreitada", "crivo", "juros"].any(func(k): return op.has(k)) or op.get("fuga", "") == "nao": return ""
	var r := ""
	for q in QUEM.get(m.mapa().regiao.trim_suffix("_dentro"), []): if m.e.nivel >= q[0]: r = q[1]
	return r

## Chamado quando uma rodada nova começa.
static func passar(b: Batalha, ev: Array) -> void:
	if b.ronda.is_empty(): return
	if b.rodada in [LONGE, ESQUINA]: ev.append({ "t": "apito", "perto": b.rodada == ESQUINA })
	elif b.rodada >= CHEGA and b.vivos().size() < Batalha.MAX_INIMIGOS:
		var n := b.entrar(b.ronda); b.ronda = {}; b.conta.ronda = 1; b.planejar(n)
		var falas: Array = CHEGOU["familia" if Testemunhas.bando(n) == "familia" else "fiscal"]
		ev.append({ "t": "chamou", "uid": n.uid, "novo": n.uid, "texto": falas[b.dado.randi() % falas.size()] })

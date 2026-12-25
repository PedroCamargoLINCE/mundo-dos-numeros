class_name Batente
## Riscos no batente: cada nível dá um risco, e quem se mede ao dormir fica com ele. É o jeito de crescer do jogo.
## Os textos moram em dados/cenas/x_progressao_batente.txt: `medir_<quem>` fala a cada risco, `dom_<quem>` no terceiro.

const VIDA := 5 ## integridade máxima por risco
const DOM := 3 ## com quantos riscos a pessoa mostra a que veio
## O que muda quando alguém chega ao terceiro risco: título e uma linha.
const DONS := {
	"voce": ["Tinta na mão", "As lutas começam com 1 de tinta a mais."],
	"cinco": ["Violeiro de estrada", "Depois de cada vitória, a viola dele devolve um pouco de integridade ao grupo."],
	"meia": ["Hora extra", "Cada vitória rende mais vírgulas."],
	"treze": ["Gato de estimação", "O azar dos outros ficou mais frequente."],
	"menosQuatro": ["Vista grossa", "Dívida de até seis ele também não viu: dá baixa e manda para casa."],
}
static var em_fila := false
const CANTA := 0.1 ## quanto da integridade a viola devolve
const COBRA := 0.2 ## quanto a Meia cobra a mais
const AZAR := 0.07 ## quanto o gato soma ao azar
const VISTA := 2 ## quanto a mais o Menos Quatro deixa passar

## Depois de dormir. Sozinho, um risco por noite e só na primeira vez; com mais gente, cada um escolhe a sua hora.
static func noite(m: Mundo, onde := "") -> void:
	var e := m.e
	if not m.v("somou") or e.riscos_livres() <= 0: return
	e.bandeiras.batenteOnde = onde if onde != "" else "no batente da porta"
	if not m.v("mediu"):
		e.bandeiras.mediu = 1
		await Roteiro.rodar("medirPrimeira", m)
		await riscar(m, "voce", false)
	if e.grupo.size() < 2: return
	if e.riscos_livres() > 0 and "cinco" in e.grupo and not m.v("mediuJunto"):
		e.bandeiras.mediuJunto = 1
		await Roteiro.rodar("medirJunto", m)
	while e.riscos_livres() > 0:
		var quem: Array = e.grupo.duplicate()
		var ops := quem.map(func(id): return _opcao(e, id, m))
		if e.riscos_livres() >= quem.size(): ops.append("Todo mundo, em fila")
		ops.append("Dormir")
		var r: int = await m.escolher("", "Sobrou lugar %s. Quem encosta?" % e.bandeiras.batenteOnde, ops)
		if r < quem.size(): await riscar(m, quem[r])
		elif r < ops.size() - 1:
			await Roteiro.rodar("medirFila", m); em_fila = true
			while e.riscos_livres() > 0:
				var menor: String = quem[0]
				for id in quem: if e.riscos.get(id, 0) < e.riscos.get(menor, 0): menor = id
				await riscar(m, menor, false)
			em_fila = false; await m.ui.efeito("risco", { "id": "", "quantos": 0 })
		else: return

static func _opcao(e: Estado, id: String, m: Mundo) -> String:
	var n: int = e.riscos.get(id, 0)
	return "%s%s" % ["Você" if id == "voce" else Gente.HEROIS[id].nome, "" if n == 0 else ", %d %s" % [n, "risco" if n == 1 else "riscos"]]

## Para o caderno: "3 riscos · Hora extra".
static func resumo(e: Estado, id: String) -> String:
	var n: int = e.riscos.get(id, 0)
	return ("" if n == 0 else "1 risco" if n == 1 else "%d riscos" % n) + (" · " + DONS[id][0] if n >= DOM and DONS.has(id) else "")

static func riscar(m: Mundo, id: String, conversa := true, adiantado := false) -> void:
	var e := m.e
	if e.riscos_livres() <= 0 and not adiantado: return
	e.riscos[id] = e.riscos.get(id, 0) + 1
	if e.bandeiras.erase("deAntes"): for q in e.vida: if Gente.HEROIS.has(q): e.vida[q] = mini(e.vida[q], e.vida_max(q))
	e.vida[id] = e.vida_max(id)
	if conversa and e.riscos[id] != DOM and Roteiro.cenas.has("medir_" + id): await Roteiro.rodar("medir_" + id, m)
	if not em_fila: await m.ui.efeito("risco", { "id": id, "quantos": e.riscos[id], "vida": e.vida_max(id) })
	if e.riscos[id] == DOM and DONS.has(id):
		if Roteiro.cenas.has("dom_" + id): await Roteiro.rodar("dom_" + id, m)
		await m.ui.efeito("dom", { "nome": DONS[id][0], "sobre": DONS[id][1] })

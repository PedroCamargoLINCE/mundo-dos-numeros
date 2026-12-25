class_name Robo
extends RefCounted
## Joga sem tela: serve de interface falsa para o Mundo e anda, conversa e luta sozinho.

var m: Mundo
var diario: Array[String] = []
var lutas: Array[Dictionary] = []
var falhas: Array[String] = []
var respostas := {} ## trecho da pergunta -> índice
var prefere_igual := true
var pedidos: Array = [] ## o que fazer na próxima mesa ou loja que abrir
const SINAL := { "+": "+", "-": "−", "*": "×", "/": "÷", "^": "^", "r": "√" }

func _init(semente := 1, estado: Estado = null) -> void: m = Mundo.new(self, estado, semente)

# ---------- interface falsa ----------
func fala(q, t: String) -> void:
	if t == "": falhas.append("fala vazia")
	if q != null and not q.has("valor"): falhas.append("quem é “%s”? (%s)" % [q.nome, t])
	diario.append("%s: %s" % [q.nome if q != null else "*", t])
func escolha(q, t: String, ops: Array) -> int:
	if q != null and not q.has("valor"): falhas.append("quem é “%s”? (%s)" % [q.nome, t])
	var r := 0
	for k in respostas: if t.contains(k): r = respostas[k]
	diario.append("? %s -> %s" % [t, ops[r]])
	return r
func batalha(b: Batalha, _op: Dictionary) -> void:
	var n := 0; b.apego = 60.0
	if b.largar(): b.chegada()
	while b.fim == "":
		n += 1
		if n > 500:
			falhas.append("luta sem fim: %s" % [b.inimigos.map(func(i): return i.nome)]); b.fim = "vitoria"; break
		var j := b.melhor_jogada(prefere_igual)
		var r := { "ok": true }
		match j.t:
			"igualar": r = b.igualar(j.alvo)
			"operar": r = b.agir(j.acao)
			"respirar": r = b.respirar(j.heroi)
			"levantar": r = b.levantar(j.heroi, j.quem)
			"passar": b.passar()
		if not r.ok: falhas.append("jogada recusada: " + r.motivo); b.passar()
	var l := { "nome": "+".join(b.inimigos.map(func(i): return "%s@%s" % [i.get("tipo", i.nome), N.chave(i.original)])), "rodadas": b.rodada, "fim": b.fim, "vida": b.herois.map(func(h): return "%d/%d" % [h.vida, h.vida_max]) }
	lutas.append(l); diario.append("LUTA %s" % [l])
func efeito(nome: String, dados: Dictionary) -> void:
	if nome in ["sair", "entrar", "olha"]: return
	var d := dados.duplicate(); d.erase("coisa")
	diario.append("[%s] %s" % [nome, str(d).left(110)])
func corrida(c: Corrida) -> void:
	while c.fim == "" and c.tempo < 300: c.passo(1 / 60.0, c.piloto())
	if c.fim == "": falhas.append("fuga sem fim")
	diario.append("FUGA %.0fs %s" % [c.tempo, c.conta])
func mesa() -> void:
	for x in pedidos:
		if x == "base": await m.voltar_a_base(); continue
		var r: Dictionary = await m.usar_mesa(SINAL[x[0]], x.substr(1))
		if not r.ok: falhas.append("mesa em %s: %s com %s, sendo %s, bolso %s" % [m.e.mapa, x, r.motivo, m.e.valor, m.e.vestigios])
	pedidos = []
func loja(c) -> void:
	for x in pedidos: if not m.comprar(c, x): falhas.append("não deu para comprar %s em %s com %d vírgulas" % [x, c.nome, m.e.virgulas])
	pedidos = []
func mudou_mapa() -> void: diario.append("— %s —" % m.mapa().nome)
func salvar() -> void: pass

func comecar() -> void:
	m.por("i"); m.montar()
	await m.rodar(func(): await Roteiro.rodar(m.mapa().entrar, m))

# ---------- pernas ----------
## Vai até a coisa de símbolo id no mapa atual e interage (ou entra, se for porta).
func ate(id: String) -> void:
	var mapa0 := m.e.mapa
	for tentativa in 40:
		var melhor = null; var alvo = null
		for c in m.coisas:
			if c.id != id or not m.ativa(c): continue
			var k = m.caminho(Vector2i(c.x, c.y))
			if k != null and (melhor == null or k.size() < melhor.size()): melhor = k; alvo = c
		if melhor == null: falhas.append("sem caminho até %s em %s saindo de %s" % [id, m.e.mapa, m.aqui()]); return
		var cortou := false
		for p in melhor:
			m.e.dir = _lado(p - m.aqui())
			if not m.livre(p):
				var c = m.coisa_em(p)
				if c != null and c.tipo == "porta": await m.entrar_porta(c)
				return
			await m.pisar(p)
			if m.e.mapa != mapa0: return
			if m.aqui() != p: cortou = true; break
		if cortou: continue
		if alvo.tipo in ["porta", "gatilho"]: return
		m.e.dir = _lado(Vector2i(alvo.x, alvo.y) - m.aqui())
		await m.interagir(alvo)
		return
	falhas.append("não cheguei em %s" % id)

## A mão esquerda em quem tem o símbolo id: acha um lado de onde ninguém vê, anda até lá e aperta X.
func mao(id: String) -> void:
	var q = lugar_da_mao(m, id)
	if q == null: falhas.append("a mão não alcança %s em %s sem ser vista" % [id, m.e.mapa]); return
	for p in m.caminho(q[0]): m.e.dir = _lado(p - m.aqui()); await m.pisar(p)
	m.e.dir = q[1]
	if not await m.mao_esquerda(): falhas.append("a mão não quis %s em %s" % [id, m.e.mapa])
## O estalo: o Cinco toca, e a música vai até o fim (aqui o mundo não tem relógio: o aplauso vem na hora).
func viola() -> void:
	m.viola.parar(m); m.viola.folego = 0
	if not await m.mao_esquerda() or not m.viola.tocando(): falhas.append("o estalo não chamou a viola em %s (ao lado: %s)" % [m.e.mapa, m.ao_lado()]); return
	await m.viola.aplauso(m, m.viola.parar(m))
## Passos contados, um por letra (c b e d). Com um caixote na frente, empurra antes de pisar (nucleo/caixote.gd).
func passos(letras: String) -> void:
	for l in letras:
		var p: Vector2i = m.aqui() + Mundo.DIRS[l]; m.e.dir = l
		var cx = Caixote.em(m, p)
		if cx != null and not await m.empurrar(cx): falhas.append("o caixote de %s não foi para %s em %s %s" % [cx.caixote, l, m.e.mapa, p]); return
		var casas := Gelo.passo(m, m.aqui(), Mundo.DIRS[l]) # no gelo um passo vai até onde o gelo deixar
		if casas.is_empty(): falhas.append("passo %s em %s bateu em %s" % [l, m.e.mapa, p]); return
		for q in casas: await m.pisar(q)
## [casa onde ficar, lado para olhar], ou null se de todo lado alguém vê.
static func lugar_da_mao(m: Mundo, id: String):
	for c in m.coisas:
		if c.id != id or not m.ativa(c): continue
		var antes := m.aqui()
		for d in Mundo.DIRS:
			var p: Vector2i = Vector2i(c.x, c.y) - Mundo.DIRS[d]
			if p != antes and (not m.livre(p) or m.coisa_em(p) != null): continue
			m.e.x = p.x; m.e.y = p.y; var da: bool = Mao.olhar(m, c).t in ["afanar", "devolver", "deixar"]
			m.e.x = antes.x; m.e.y = antes.y
			if da and m.caminho(p) != null: return [p, d]
	return null

## Resolve a sala do espelho: você e o reflexo nas chapas ao mesmo tempo.
func espelho() -> void:
	var passos = m.resolver_espelho()
	if passos == null: falhas.append("espelho sem solução em " + m.e.mapa); return
	for d in passos: m.e.dir = _lado(d); await m.pisar(m.aqui() + d)
	if not m.v("chapas:" + m.e.mapa): falhas.append("as chapas não acenderam em " + m.e.mapa)

## A última noite do Pátio: fica em cima de um primo até a lista acabar.
func esperar_patio() -> void:
	var c := m.patio.casa(19); m.e.x = c.x; m.e.y = c.y; var mapa0 := m.e.mapa
	for i in 4000:
		if m.e.mapa != mapa0: return
		m.passar_patio(0.05)
	falhas.append("o Pátio não acabou")

## "=" resolve o espelho da sala, "~" espera a última noite do Pátio, "9!" usa a mão esquerda em quem tem o símbolo 9, "#" estala os dedos para a viola do Cinco, "/ccd" dá passos contados (cima, cima, direita) empurrando o caixote que estiver na frente. "a b M[+3,-1] L[pao,v3]": vai até cada símbolo; entre colchetes, as contas da mesa ou as compras. "x*3" vai três vezes.
func ir(ids: String) -> void:
	for id in ids.split(" ", false):
		if falhas.size() > 5: return
		if id == "=": await espelho(); continue
		if id == "~": esperar_patio(); continue
		if id == "#": await viola(); continue
		if id.begins_with("/"): await passos(id.substr(1)); continue
		if id.ends_with("!"): await mao(id[0]); continue
		if id.contains("["): pedidos = Array(id.get_slice("[", 1).trim_suffix("]").split(","))
		if id.begins_with("+"): await ate(id.get_slice("[", 0)) # coisa posta por um bloco “em mapa”: o nome inteiro
		else: for i in (int(id.substr(2)) if id.length() > 2 and id[1] == "*" else 1): await ate(id[0])
		if pedidos.size(): falhas.append("em %s, %s não abriu mesa nem loja" % [m.e.mapa, id]); pedidos = []

func _lado(d: Vector2i) -> String:
	if absi(d.x) > absi(d.y): return "d" if d.x > 0 else "e"
	return "c" if d.y < 0 else "b"

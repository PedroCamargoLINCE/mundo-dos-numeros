class_name Mundo
extends RefCounted
## O mundo em movimento, sem tela. A interface (a de verdade ou a de teste) entra em `ui` e responde a:
##   fala(quem, texto) · escolha(quem, texto, opcoes) -> int · batalha(b, def) · efeito(nome, dados)
##   corrida(c) · mesa() · loja(coisa) · mudou_mapa() · salvar()

const DIRS := { "c": Vector2i(0, -1), "b": Vector2i(0, 1), "e": Vector2i(-1, 0), "d": Vector2i(1, 0) }
const OPOSTA := { "c": "b", "b": "c", "e": "d", "d": "e" }
const SOLIDOS := "#^~%| !&@/)(>$"
const RESISTE := ["npc", "placa", "item", "mesa", "cama", "cartaz", "portao", "objeto", "loja", "goteira"]

var ui
var e: Estado
var coisas: Array[Dictionary] = []
var reflexo = null ## no Palácio, quem está do outro lado do vidro: Vector2i, ou null onde não há espelho
var patio: Patio ## o chão numerado do Crivo, nos mapas que têm um
var fixo := {}
var ocupado := false
var abortou := false ## uma derrota no meio de uma cena interrompe a cena
var quadro := "" ## ilustração de tela cheia aberta agora (arte/quadros.gd)
var ultima: Batalha
var viola := Viola.new() ## a música do Cinco neste mapa (nucleo/viola.gd)
var dado := RandomNumberGenerator.new()

func _init(interface, estado: Estado = null, semente := 0) -> void:
	ui = interface
	e = estado if estado != null else Estado.new()
	if semente: dado.seed = semente
	else: dado.seed = randi()

## Um jogo salvo em versão antiga pode estar num lugar que não existe mais. Põe a pessoa no mais perto.
func acertar() -> void:
	var perdido := not Mapas.todos.has(e.mapa)
	if perdido:
		e.mapa = "estrada" if v("venceuOito") else "vila"; por("N:b")
	if not Mapas.todos.has(e.descanso.get("mapa", "")): montar(); marcar_descanso()
	if v("caderno") and not v("maoSolta"): e.bandeiras.maoSolta = 1 # jogo salvo antes de a mão esquerda existir
	if v("cincoEntrou") and not v("violaSolta"): e.bandeiras.violaSolta = 1 # e antes de a viola tocar fora da luta

# ---------- mapa ----------
func mapa() -> Dictionary: return Mapas.todos[e.mapa]
func valor() -> Vector3i: return N.de(e.valor)
func aqui() -> Vector2i: return Vector2i(e.x, e.y)

## Prepara as coisas do mapa atual.
func montar() -> void:
	var m := mapa()
	coisas = []; fixo = {}; reflexo = null; viola = Viola.new()
	patio = Patio.new(m) if m.patio != "" else null
	for y in m.grade.size():
		var l: String = m.grade[y]
		for x in l.length():
			var s := l[x]
			if m.coisas.has(s):
				var c: Dictionary = m.coisas[s].duplicate(true)
				c.merge({ "id": s, "x": x, "y": y, "x0": x, "y0": y, "sumiu": false, "pausa": 0 }, true)
				c.merge({ "dir": "b" })
				coisas.append(c)
				if c.tipo == "reflexo": reflexo = Vector2i(x, y)
				if c.get("visual", "") == "lote" and m.lotes != "": # a cidade em grade: o lote sabe o próprio número
					var q := Array(m.lotes.split(" ", false)).map(func(k): return int(k))
					c.numero = (y - q[1]) / q[3] * 10 + (x - q[0]) / q[2] + 1
				if c.tipo == "casa":
					for j in int(c.h):
						for i in int(c.w): fixo[Vector2i(x + i, y + j)] = c
	for x in m.extras: # o que os blocos “em mapa” puseram aqui
		var c: Dictionary = x.duplicate(true)
		c.merge({ "x0": c.x, "y0": c.y, "sumiu": false, "pausa": 0 }, true)
		c.merge({ "dir": "b" })
		coisas.append(c)
	Viola.fixa(self)

## Põe o reflexo (e você) de volta no começo da sala.
func montar_reflexo() -> void:
	for c in coisas: if c.tipo == "reflexo": reflexo = Vector2i(c.x0, c.y0)

func ativa(c: Dictionary) -> bool:
	if c.sumiu: return false
	if c.tipo == "bicho" and e.vencidos.has("%s:%s" % [e.mapa, c.id]): return false
	if c.tipo == "item" and v("pegou:%s:%s" % [e.mapa, c.id]): return false
	if c.has("jeito") and c.has("some") and Jeito.feito(self, c): return false # o que o Treze derrubou saiu do caminho
	return Roteiro.vale(c.get("se", ""), self)

var _indice = null ## casa → coisa, só enquanto se procura um caminho: perguntar coisa por coisa travava o clique em mapa cheio
func coisa_em(p: Vector2i):
	if _indice != null: return _indice.get(p)
	for c in coisas:
		if c.x == p.x and c.y == p.y and c.tipo != "casa" and ativa(c): return c
	return null

func coisa(id: String):
	# se há dois com o mesmo nome, vale quem está em cena
	var achadas := coisas.filter(func(c): return c.id == id or c.get("nome", "") == id)
	for c in achadas: if ativa(c): return c
	return achadas[0] if achadas.size() else null

func chao(p: Vector2i) -> String:
	var m := mapa()
	if p.y < 0 or p.y >= m.grade.size() or p.x < 0 or p.x >= m.grade[p.y].length(): return " "
	var s: String = m.grade[p.y][p.x]
	return m.coisas[s].get("chao", m.base) if m.coisas.has(s) else s

func livre(p: Vector2i, bicho := false) -> bool:
	if SOLIDOS.contains(chao(p)) or fixo.has(p): return false
	if patio != null and patio.lista.is_empty() and Patio.derruba(patio.numero(p), Patio.TODOS): return false # o que caiu na última noite não voltou
	var c = coisa_em(p)
	if bicho and chao(p) == Gelo.CHAO: return false # bicho não entra no gelo
	if Caixote.em(self, p) != null: return false # nem em cima de balança se passa por um caixote
	if c == null: return true
	if c.tipo in ["chapa", "marca", "reflexo"]: return true
	if bicho: return false
	if c.tipo == "portao": return portao_aberto(c)
	return not c.tipo in RESISTE or c.has("atravessa")

func portao_aberto(c: Dictionary) -> bool:
	if v("portao:%s:%s" % [e.mapa, c.id]) or c.has("solto") and Roteiro.vale(c.solto, self): return true
	if c.has("fechado") and Roteiro.vale(c.fechado, self): return false
	return regra(c.regra)[1].call(valor())

## Regras de portão: texto da placa e teste do valor.
static func regra(r: String) -> Array:
	match r:
		"par": return ["só pares", N.par]
		"impar": return ["só ímpares", N.impar]
		"primo": return ["só primos", N.primo]
		"quadrado": return ["só quadrados", N.quadrado]
		"inteiro": return ["só inteiros", N.inteiro]
		"negativo": return ["só negativos", N.negativo]
		"partido": return ["só partidos", func(x): return N.racional(x) and not N.inteiro(x)]
	var k := r.substr(1)
	match r[0]:
		"m": return ["só múltiplos de " + k, func(x): return N.inteiro(x) and N.de(x).x % int(k) == 0]
		"=": return ["só o " + k, func(x): return N.de(x) == N.de(k)]
		">": return ["só acima de " + k, func(x): return N.real(x) > float(k)]
		"<": return ["só abaixo de " + k, func(x): return N.real(x) < float(k)]
	push_error("regra desconhecida: " + r)
	return ["?", func(_x): return false]

func por(marca: String) -> void:
	var id := marca.get_slice(":", 0)
	var lado := marca.get_slice(":", 1) if marca.contains(":") else ""
	var g: Array = mapa().grade
	for y in g.size():
		var x: int = g[y].find(id)
		if x >= 0:
			var d: Vector2i = DIRS.get(lado, Vector2i.ZERO)
			e.x = x + d.x; e.y = y + d.y
			if lado != "": e.dir = lado
			return
	push_error("marca %s não existe em %s" % [marca, e.mapa])

## Chamado quando você entra numa casa nova do mapa.
func pisar(p: Vector2i) -> void:
	var foi := p - aqui()
	e.x = p.x; e.y = p.y; e.passos += 1
	if ocupado: return
	if reflexo != null and await refletir(foi): return
	var c = coisa_em(p)
	if c == null: return
	match c.tipo:
		"porta": await entrar_porta(c)
		"gatilho": await rodar(func(): await Roteiro.rodar(c.cena, self))
		"bicho": if not c.has("ouve"): await encontrar(c) # quem está ouvindo a viola nem vira o rosto

## O espelho: quem está do outro lado anda ao contrário de você na horizontal. Parede dela só segura ela.
func refletir(foi: Vector2i) -> bool:
	reflexo = passo_refletido(reflexo, foi)
	var marca := "chapas:" + e.mapa
	if v(marca) or mapa().chapas == "": return false
	var cs := coisas.filter(func(c): return c.tipo == "chapa")
	if not cs.all(func(c): return Vector2i(c.x, c.y) in [aqui(), reflexo]): return false
	e.bandeiras[marca] = 1
	await rodar(func(): await Roteiro.rodar(mapa().chapas, self))
	return true
func passo_refletido(r: Vector2i, foi: Vector2i) -> Vector2i:
	for d in [Vector2i(-foi.x, 0), Vector2i(0, foi.y)]:
		if d != Vector2i.ZERO and livre(r + d, true) and r + d != aqui(): r += d
	return r
func no_vidro(p: Vector2i) -> bool: return chao(p) == "$"
## O menor caminho que pisa em todas as chapas ao mesmo tempo (só para os testes e para o robô). null se não existe.
func resolver_espelho():
	var alvos := coisas.filter(func(c): return c.tipo == "chapa").map(func(c): return Vector2i(c.x, c.y))
	var ini := [aqui(), reflexo]; var veio := { ini: null }; var fila := [ini]; var k := 0
	while k < fila.size():
		var s: Array = fila[k]; k += 1
		if alvos.all(func(a): return a in s):
			var r := []
			while veio[s] != null: r.push_front(veio[s][1]); s = veio[s][0]
			return r
		for d in DIRS.values():
			var p: Vector2i = s[0] + d; var c = coisa_em(p)
			if not livre(p) or c != null and c.tipo in ["porta", "gatilho", "bicho"]: continue
			var q: Vector2i = s[1]
			var f := Vector2i(-d.x, d.y)
			if livre(q + f, true) and q + f != p: q += f
			if not veio.has([p, q]): veio[[p, q]] = [s, d]; fila.append([p, q])
	return null

## Tenta passar por uma porta que fica dentro de uma casa ou parede.
func entrar_porta(c: Dictionary) -> void:
	if c.has("trancada") and not v("aberta:%s:%s" % [e.mapa, c.id]):
		await rodar(func(): await Roteiro.rodar(c.trancada, self))
		return
	await rodar(func(): await ir(c.para[0], c.para[1]))

## O que está na sua frente (ou do outro lado de um balcão).
func na_frente():
	var d: Vector2i = DIRS[e.dir]
	var c = coisa_em(aqui() + d)
	if c == null and chao(aqui() + d) == "&": c = coisa_em(aqui() + d * 2)
	if c != null and c.tipo in ["marca", "gatilho", "reflexo", "chapa"]: return null
	return c

func interagir(c = null) -> bool:
	if ocupado: return false
	if c == null: c = na_frente()
	if c == null: return false
	if c.tipo == "bicho":
		await encontrar(c); return true
	if c.tipo == "porta":
		await entrar_porta(c); return true
	if c.has("caixote") or c.has("balanca") or c.has("arruma"): # caixotes de empurrar (nucleo/caixote.gd)
		await rodar(func(): await Caixote.olhar(self, c)); return true
	if c.has("procurado"): # o cartaz com o número que a Régua procura (nucleo/procurado.gd)
		await rodar(func(): await Procurado.ler(self)); return true
	if c.has("jeito"): # fresta para a Meia, coisa bamba para o Treze (nucleo/jeito.gd)
		await rodar(func(): await Jeito.usar(self, c)); return true
	if c.tipo in ["npc", "loja"] and not c.has("parado"): c.dir = OPOSTA[e.dir]
	await rodar(func():
		match c.tipo:
			"item": await pegar(c)
			"portao": await ler_portao(c)
			"mesa":
				if c.has("cena") and not v("visto." + c.cena): await Roteiro.rodar(c.cena, self)
				await ui.mesa()
			"cama": await descansar(c)
			"loja":
				if c.has("cena"): await Roteiro.rodar(c.cena, self)
				await Fiado.fechar_conta(self, c)
				await ui.loja(c)
			"cartaz": await arrancar(c)
			"goteira": await pingar(c)
			_: if c.has("cena"): await Roteiro.rodar(c.cena, self)
	)
	return true

## Encostou num caixote e continuou andando: empurra (nucleo/caixote.gd).
func empurrar(c: Dictionary) -> bool: return await Caixote.empurrao(self, c)

## A mão esquerda (nucleo/mao.gd): o que ela faria com o que está encostado em você, e fazer.
func ao_lado():
	var c = coisa_em(aqui() + DIRS[e.dir])
	return c if c != null and c.tipo in ["npc", "loja"] else null
func mao_esquerda(c = null) -> bool:
	if ocupado: return false
	if c == null: c = ao_lado()
	if c == null and viola.estalar(self): return true # ninguém ao alcance: a mão estala os dedos para o Cinco
	return await Mao.usar(self, c)

## Trava o mundo enquanto uma cena acontece.
func rodar(f: Callable) -> void:
	if ocupado:
		await f.call(); return
	ocupado = true; abortou = false
	await f.call()
	if quadro != "": quadro = ""; await ui.efeito("quadro", { "a": ["fim"] }) # ilustração aberta não sobrevive à cena
	Quadros.soltar()
	ocupado = false; abortou = false

func ir(id: String, marca: String) -> void:
	await ui.efeito("sair", {})
	e.mapa = id; por(marca); montar()
	ui.mudou_mapa()
	await ui.efeito("entrar", { "calma": mapa().entrar != "" or e.vigilancia >= 50 and not mapa().dentro }) # sem cena na chegada, a mão volta antes de a tela abrir toda
	if mapa().abrigo: marcar_descanso()
	if mapa().entrar != "": await Roteiro.rodar(mapa().entrar, self)
	elif Procurado.blitz(self) and not mapa().dentro and not v("noAbaixo") and Roteiro.cenas.has("blitz"): await Roteiro.rodar("blitz", self) # abaixo de zero a Régua não faz ronda
	ui.salvar()

func encontrar(c: Dictionary) -> void:
	await rodar(func():
		if c.has("corre"): e.bandeiras["pego"] = 1
		if c.has("cena"): await Roteiro.rodar(c.cena, self)
		var r: String = await batalhar(c.luta, c)
		if r == "vitoria": e.vencidos["%s:%s" % [e.mapa, c.id]] = 1
		elif r == "fuga":
			c.x = c.x0; c.y = c.y0; c.pausa = 8
		# quem estava por perto espera você se levantar
		for o in coisas: if o.tipo == "bicho": o.pausa = maxi(o.pausa, 6 if o.has("corre") else 3)
	)

## De tempos em tempos os bichos passeiam e, se virem você, perseguem.
func tique() -> void:
	if ocupado: return
	if Procurado.conferir(self) and not v("visto.procuradoEstreia") and not mapa().dentro and Roteiro.cenas.has("procuradoEstreia"): await rodar(func(): await Roteiro.rodar("procuradoEstreia", self)); return
	await viola.passar(self)
	for c in coisas:
		if c.tipo != "bicho" or c.has("corre") or not ativa(c): continue
		if c.pausa > 0:
			c.pausa -= 1; continue
		var d := aqui() - Vector2i(c.x, c.y)
		var bravo := Procurado.alcance(self, c) # fiscal vê de longe quem está no cartaz, e não vê quem virou outro número (nucleo/procurado.gd)
		if Procurado.duvida(self, c, absi(d.x) + absi(d.y)): 
			await ui.efeito("duvida", { "coisa": c, "numero": Procurado.lista(self)[-1] })
			if not v("visto.procuradoPassou") and Roteiro.cenas.has("procuradoPassou"): await rodar(func(): await Roteiro.rodar("procuradoPassou", self)); return
			continue
		var lado := viola.isca(self, c)
		var ouve := lado != ""
		c.viu = not ouve and absi(d.x) + absi(d.y) <= bravo
		if c.viu: lado = ("d" if d.x > 0 else "e") if absi(d.x) > absi(d.y) else ("b" if d.y > 0 else "c")
		elif not ouve:
			lado = Viola.volta(self, c)
			if lado == "" and dado.randf() < 0.4: lado = "cbed"[dado.randi() % 4]
		if lado == "" or lado == ".": continue
		c.dir = lado
		var p: Vector2i = Vector2i(c.x, c.y) + DIRS[lado]
		if p == aqui():
			if ouve or Jeito.azar(self, c): continue # ouvindo a viola, ou tropeçou no azar do Treze
			await encontrar(c); return
		var casa := absi(p.x - c.x0) + absi(p.y - c.y0)
		if livre(p, true) and (ouve or casa <= int(c.get("raio", 5)) or casa < absi(c.x - c.x0) + absi(c.y - c.y0)):
			c.x = p.x; c.y = p.y

## Perseguição: quem tem corre=1 acha o caminho até você, passo a passo, até perder o rastro.
const FAREJA := 13
const RASTRO := 20
func corrida() -> void:
	if ocupado: return
	var gs := coisas.filter(func(c): return c.tipo == "bicho" and c.has("corre") and ativa(c))
	if gs.is_empty(): return
	var campo := _campo(RASTRO)
	for c in gs:
		if c.pausa > 0:
			c.pausa -= 1; continue
		var p := Vector2i(c.x, c.y)
		c.viu = campo.get(p, 99) <= (RASTRO if c.get("viu", false) else FAREJA)
		var vai := p
		if c.viu:
			for d in DIRS.values():
				if p + d == aqui(): await encontrar(c); return
				if campo.get(p + d, 99) < campo.get(vai, 99) and livre(p + d, true): vai = p + d
		elif dado.randf() < 0.22:
			var q: Vector2i = p + DIRS.values()[dado.randi() % 4]
			if livre(q, true) and absi(q.x - c.x0) + absi(q.y - c.y0) <= int(c.get("raio", 5)): vai = q
		if vai != p:
			c.dir = DIRS.find_key(vai - p); c.x = vai.x; c.y = vai.y
## Quantos passos cada casa está de você.
func _campo(ate: int) -> Dictionary:
	var r := { aqui(): 0 }; var fila: Array[Vector2i] = [aqui()]
	while fila.size():
		var a: Vector2i = fila.pop_front()
		if r[a] >= ate: continue
		for d in DIRS.values():
			var b: Vector2i = a + d
			if r.has(b): continue
			var c = coisa_em(b)
			if livre(b, true) or c != null and c.tipo == "bicho": r[b] = r[a] + 1; fila.append(b)
	return r

## Caminho mais curto até p, casa por casa. Se não dá para pisar lá, para ao lado. Devolve null se não há.
## No gelo (nucleo/gelo.gd) um passo leva junto o escorregão inteiro, e só se para onde o gelo deixa.
func caminho(p: Vector2i):
	var i := {}
	for c in coisas: if c.tipo != "casa" and not i.has(Vector2i(c.x, c.y)) and ativa(c): i[Vector2i(c.x, c.y)] = c
	_indice = i; var r = _caminho(p); _indice = null
	return r
func _caminho(p: Vector2i):
	var alvo = coisa_em(p)
	var pisa: bool = livre(p) and (alvo == null or alvo.tipo != "bicho")
	var porta: bool = alvo != null and alvo.tipo == "porta"
	var veio := { aqui(): null }; var via := {}
	var fila: Array[Vector2i] = [aqui()]
	while fila.size():
		var a: Vector2i = fila.pop_front()
		var chegou := a == p if (pisa or porta) else (absi(a.x - p.x) + absi(a.y - p.y) == 1)
		if not chegou and not pisa and not porta:
			for d in DIRS.values(): if a + d * 2 == p and chao(a + d) == "&": chegou = true
		if chegou:
			var r: Array[Vector2i] = []
			while veio[a] != null:
				var t: Array = via.get(a, [a])
				for i in range(t.size() - 1, -1, -1): r.push_front(t[i])
				a = veio[a]
			return r
		for d in DIRS.values():
			var b: Vector2i = a + d
			var c = coisa_em(b)
			var ok: bool = livre(b) and (b == p or c == null or not c.tipo in ["porta", "bicho"])
			if not (ok or (porta and b == p)): continue
			if chao(b) == Gelo.CHAO:
				var t: Array[Vector2i] = [b]; t.append_array(Gelo.deslize(self, b, d)); b = t[-1]
				c = coisa_em(b)
				if b != p and c != null and c.tipo == "porta": continue
				if not veio.has(b): via[b] = t
			if veio.has(b): continue
			veio[b] = a; fila.append(b)
	return null
## Os passos para parar em p num mapa de gelo, ou null. Para os testes provarem cada sala, como o resolver_espelho.
func resolver_gelo(p: Vector2i): return Gelo.resolver(self, p)

# ---------- o Pátio ----------
## Um pedacinho de tempo do crivo. Devolve o que aconteceu, para a tela tocar e tremer.
func passar_patio(d: float) -> String:
	if patio == null or patio.lista.is_empty() or ocupado or v("patioParado"): return ""
	for c in coisas:
		if c.has("volta_em"):
			c.volta_em -= d
			if c.volta_em <= 0: c.erase("volta_em"); c.sumiu = false; c.x = c.x0; c.y = c.y0; c.pausa = 3
	var ev := patio.anda(d)
	if patio.fase == "caido":
		for c in coisas: if c.tipo == "bicho" and ativa(c) and patio.caiu(Vector2i(c.x, c.y)): c.sumiu = true; c.volta_em = 5.0
		if patio.caiu(aqui()): cair_no_patio()
	elif ev == "fim": rodar(func(): await Roteiro.rodar(mapa().patioFim, self))
	return ev
func cair_no_patio() -> void:
	await rodar(func():
		patio.quedas += 1; e.bandeiras.quedasPatio = v("quedasPatio") + 1
		await ui.efeito("buraco", { "n": patio.numero(aqui()) })
		for id in e.grupo: e.vida[id] = maxi(1, e.vida.get(id, 1) - ceili(e.vida_max(id) * 0.1))
		por(mapa().refugio)
		if patio.acaba: patio.recomecar()
		await ui.efeito("volta", {})
		if patio.quedas in [1, 4, 9] and Roteiro.cenas.has("queda%d" % patio.quedas): await Roteiro.rodar("queda%d" % patio.quedas, self))

# ---------- palavras das condições (se …) ----------
func v(nome: String):
	match nome:
		"valor": return N.real(e.valor)
		"par": return N.par(e.valor)
		"impar": return N.impar(e.valor)
		"primo": return N.primo(e.valor)
		"quadrado": return N.quadrado(e.valor)
		"negativo": return N.negativo(e.valor)
		"partido": return not N.inteiro(e.valor)
		"virgulas", "vigilancia", "nivel", "zerados", "igualados", "contas": return e.get(nome)
		"lanceTudo": return e.virgulas + 300 # o lance do leilão: tudo o que você tem e mais trezentas
		"aConta": return -4 * clampi(6 + e.zerados / 2, 6, 30) # quanto vale a Conta que vem cobrar você no ato 4: tudo que você zerou
		"unaMente": return e.bandeiras.get("unaMente", 0) != 0 or (N.negativo(e.valor) and e.bandeiras.get("noAbaixo", 0) != 0) # abaixo de zero, com você negativo, a Una fala tudo ao contrário
		"devendo": return maxi(0, -e.virgulas)
		"maiorDivida": return e.maior_divida
		"memorias": return e.memorias.size()
		"venceu": return ultima != null and ultima.fim == "vitoria"
		"igualou": return ultima != null and ultima.conta.igualados > 0
	var k := nome.substr(nome.find(".") + 1)
	if nome.begins_with("missao."): return str(e.missoes.get(k, ""))
	if nome.begins_with("item."): return e.itens.get(k, 0)
	if nome.begins_with("vestigio."): return e.vestigios.get(k, 0)
	if nome.begins_with("tem."): return k in e.grupo or k in e.reserva
	if nome.begins_with("nogrupo."): return k in e.grupo
	if nome.begins_with("sinal."): return { "mais": "+", "menos": "−", "vezes": "×", "dividir": "÷", "potencia": "^", "raiz": "√" }[k] in e.sinais
	if nome.begins_with("memoria."): return k in e.memorias
	return e.bandeiras.get(nome, 0)

# ---------- o que as cenas mandam fazer ----------
## O nome que aparece quando você fala ou luta. Se alguém do grupo já tem esse nome, fica “Você”.
func meu_nome() -> String:
	var n := N.nome(e.valor)
	return "Você" if e.grupo.any(func(id): return id != "voce" and Gente.HEROIS[id].nome == n) else n
func quem(q: String):
	if q == "": return null
	if q == "eu": return { "nome": meu_nome(), "valor": valor(), "visual": "voce" }.merged(Vestir.heroi(e, "voce"))
	for id in Gente.HEROIS: if Gente.HEROIS[id].nome == q: return Vestir.heroi(e, id).merged({ "visual": id })
	if Gente.PESSOAS.has(q): return Gente.PESSOAS[q].merged({ "nome": Gente.PESSOAS[q].get("chama", q) })
	return { "nome": q }

func falar(q: String, texto: String) -> void:
	var p = quem(q)
	if q == "Una" and v("somou"): p = p.merged({ "dentro": true })
	await ui.fala(p, preencher(texto))
func escolher(q: String, texto: String, ops: Array) -> int: return await ui.escolha(quem(q), preencher(texto), ops.map(preencher))
func narrar(texto: String) -> void: await ui.fala(null, texto)

## Troca {valor}, {virgulas}… pelo que valem agora.
func preencher(t: String) -> String:
	if not t.contains("{"): return t
	t = t.replace("{valor}", N.nome(e.valor))
	t = t.replace("{procurado}", Procurado.nomes(self))
	for m in RegEx.create_from_string("\\{([^}]+)\\}").search_all(t): t = t.replace(m.get_string(), str(v(m.get_string(1))))
	return t

func comando(c: String, a: Array, op: Dictionary) -> void:
	if quadro != "" and c in ["luta", "vai", "corrida", "mesa"]: quadro = ""; await ui.efeito("quadro", { "a": ["fim"] })
	match c:
		"quadro":
			quadro = "" if a[0] == "fim" else a[0]
			await ui.efeito("quadro", { "a": a })
		"marca": e.bandeiras[a[0]] = int(a[1]) if a.size() > 1 else 1
		"missao": await missao(a[0], a[1])
		"vestigio":
			e.guardar_vestigio(a[0], int(a[1]) if a.size() > 1 else 1)
			await ui.efeito("vestigio", { "valor": N.de(a[0]), "quantos": int(a[1]) if a.size() > 1 else 1 })
		"item":
			var q := int(a[1]) if a.size() > 1 else 1
			e.guardar_item(a[0], q)
			if q > 0:
				await ui.efeito("item", { "id": a[0], "quantos": q })
				await Vestir.oferecer(self, a[0])
		"virgulas":
			e.virgulas += int(a[0])
			await ui.efeito("virgulas", { "quantas": int(a[0]) })
		"aprende":
			if not a[0] in e.sinais:
				e.sinais.append(a[0])
				await ui.efeito("aprendeu", { "sinal": a[0] })
		"podeigualar":
			e.pode_igualar = true
			await ui.efeito("aprendeu", { "sinal": "=" })
		"podeconluio":
			e.pode_conluio = true
			await ui.efeito("aprendeu", { "sinal": "conluio" })
		"entra": await entrar_no_grupo(a[0])
		"sai":
			e.grupo.erase(a[0]); e.reserva.erase(a[0])
			await ui.efeito("grupo", {})
		"descansa": # manda alguém do grupo para a reserva
			if a[0] in e.grupo: e.grupo.erase(a[0]); e.reserva.append(a[0]); await ui.efeito("grupo", {})
		"frente": # traz alguém da reserva; se o grupo está cheio, o último vai descansar
			if a[0] in e.reserva:
				e.reserva.erase(a[0])
				if e.grupo.size() >= Estado.GRUPO: e.reserva.append(e.grupo.pop_back())
				e.grupo.append(a[0]); await ui.efeito("grupo", {})
		"valor": await mudar_valor(N.de(a[0]), a.size() > 1)
		"luta": await batalhar(a, op)
		"efeito": await ui.efeito(a[0], op)
		"memoria": await lembrar(a[0])
		"vai": await ir(a[0], a[1])
		"cena": await Roteiro.rodar(a[0], self)
		"corrida": await ui.corrida(Corrida.new({ "fuga": Bichos.FUGA, "queda": [], "lago": Bichos.LAGO }[a[0]], dado.randi(), a[0]))
		"espelho": montar_reflexo(); await ui.efeito("espelho", {})
		"abre": e.bandeiras["aberta:" + a[0]] = 1; e.bandeiras["portao:" + a[0]] = 1
		"vigia": e.vigiar(int(a[0]))
		"cura": e.curar()
		"xp": e.ganhar_xp(int(a[0]))
		"salva": ui.salvar()
		"risca": e.bandeiras.mediu = 1; await Batente.riscar(self, a[0], false, true)
		"batente": await Batente.noite(self, a[0] if a.size() else "")
		"vale": await Receitas.caixa(self)
		"mesa": await ui.mesa()
		"jeito": # jeito <id>: quem sabe mexe na coisa agora, no meio da cena
			var n = coisa(a[0])
			if n != null and n.has("jeito"): await Jeito.usar(self, n)
		"viola": viola.comecar(self, Viola.lugar(self, true), float(a[0]) if a.size() else Viola.OUVE, int(a[1]) if a.size() > 1 else Viola.DURA) # viola [raio] [tiques]
		"olha":
			var n = coisa(a[0])
			if n != null: n.dir = a[1]
			elif a[0] == "eu": e.dir = a[1]
		"anda":
			# anda Nome dx dy  (em casas, a partir de onde está) · anda Nome some
			if a[0] == "eu": e.x += int(a[1]); e.y += int(a[2]); await ui.efeito("andaeu", {}); return
			var n = coisa(a[0])
			if n == null: return
			if a[1] == "some":
				await ui.efeito("some", { "coisa": n }); n.sumiu = true
			else:
				n.x += int(a[1]); n.y += int(a[2]) if a.size() > 2 else 0
				await ui.efeito("anda", { "coisa": n })
		_: await ui.efeito(c, { "a": a }.merged(op))

func mudar_valor(novo: Vector3i, base := false) -> void:
	var antes := valor()
	e.valor = N.chave(novo)
	if base: e.valor_base = e.valor
	if not e.valor in e.valores: e.valores.append(e.valor)
	var fa := N.faccoes(antes)
	var fb := N.faccoes(novo)
	await ui.efeito("mudou", { "antes": antes, "depois": novo, "entrou": fb.filter(func(f): return not f in fa), "saiu": fa.filter(func(f): return not f in fb) })

## Conta na mesa clandestina: seu valor, um sinal, um vestígio.
func prever_mesa(sinal: String, vest: String) -> Dictionary:
	if not sinal in e.sinais: return { "ok": false, "motivo": "Você não conhece esse sinal." }
	if e.vestigios.get(vest, 0) <= 0: return { "ok": false, "motivo": "Você não tem esse vestígio." }
	var r := N.operar(valor(), sinal, vest, true)
	if not r.ok: return r
	var nao := ""
	if N.zero(r.valor): nao = "Isso zeraria você. A mesa se recusa."
	elif r.valor == valor(): nao = "Não muda nada."
	elif r.valor.z != 1 and not v("sabeIrracional"): nao = "Você não terminaria nunca. Ainda não sabe viver assim."
	elif r.valor.y != 1 and not v("sabePartido"): nao = "Não fecha. Você ficaria em pedaços, e ainda não sabe viver assim."
	elif r.valor.x < 0 and not v("sabeNegativo"): nao = "Abaixo de zero? Você ainda não sabe viver lá embaixo."
	return r if nao == "" else { "ok": false, "motivo": nao }

func usar_mesa(sinal: String, vest: String) -> Dictionary:
	var r := prever_mesa(sinal, vest)
	if not r.ok: return r
	e.guardar_vestigio(vest, -1)
	e.contas += 1; e.vigiar(6)
	await mudar_valor(r.valor)
	return r

## Desfaz as contas e volta a ser quem você era quando esta parte da história começou. De graça, para ninguém ficar preso.
func voltar_a_base() -> void:
	if e.valor == e.valor_base: return
	e.vigiar(3)
	await mudar_valor(N.de(e.valor_base))

## Goteira de tinta: dá o vestígio dela sempre que você estiver sem nenhum igual.
func pingar(c: Dictionary) -> void:
	if c.has("cena") and not v("visto." + c.cena): await Roteiro.rodar(c.cena, self)
	if e.vestigios.get(N.chave(c.valor), 0) > 0: await narrar("Você já leva um vestígio de *%s* no bolso. A goteira espera." % N.texto(c.valor)); return
	await comando("vestigio", [c.valor], {})

## Preço para você: dobra onde não gostam do seu tipo e sobe com a vigilância.
func preco(c: Dictionary, base: int) -> int:
	var p := base
	if c.has("dobro") and Roteiro.vale(c.dobro, self): p *= 2
	return Receitas.preco(e, p + (p / 2 if Procurado.caro(self) else 0))
## O que se vende: id de item ou "v7" para um vestígio de 7. Devolve { nome, sobre, preco, tem }.
func mercadoria(c: Dictionary, id: String) -> Dictionary:
	if Itens.TODOS.has(id):
		var d: Dictionary = Itens.TODOS[id]
		return { "nome": d.nome, "sobre": d.sobre, "preco": preco(c, d.preco), "tem": e.itens.get(id, 0) }
	var k := N.chave(id.substr(1))
	return { "nome": "Vestígio de %s" % N.texto(k), "sobre": "Embrulhado em jornal. O vendedor nunca viu.", "preco": preco(c, 4 + int(absf(N.real(k)))), "tem": e.vestigios.get(k, 0) }
func comprar(c: Dictionary, id: String) -> bool:
	var d := mercadoria(c, id)
	if d.tem and Vestir.e_adereco(id): return false # de cada adereço só existe um
	match Fiado.como(self, c, d.preco):
		"compra": pass
		"fiado": Fiado.anotar(self)
		_: return false
	e.virgulas -= d.preco
	if Itens.TODOS.has(id): e.guardar_item(id)
	else: e.guardar_vestigio(id.substr(1))
	return true

## "capanga@17": a ficha de dados/bichos.gd com aquele valor, já anotada no caderno.
func _bicho(i: String) -> Dictionary:
	var t: String = i.get_slice("@", 0)
	var d: Dictionary = Bichos.TODOS[t].duplicate(true)
	d.tipo = t
	if i.contains("@"): d.valor = i.get_slice("@", 1)
	if Bichos.LOGICA.has(t): d.merge(Bichos.LOGICA[t], true)
	e.codice[t] = e.codice.get(t, 0) + 1
	return d

## lista: ["resto@2", "oito", …]; op: fuga=nao, chefe=1, musica=…, tutorial=…, perder=pode
func batalhar(lista: Array, op := {}) -> String:
	viola.parar(self) # o Cinco larga a viola para lutar
	var ins := lista.map(func(i): return _bicho(i))
	if op.has("empreitada"):
		op = op.merged({ "empreitada": Empreitadas.TODAS[op.empreitada].duplicate(true) }, true)
		if op.empreitada.has("reforco"): op.empreitada.reforco = op.empreitada.reforco.map(func(i): return _bicho(i))
	var hs := []
	for id in e.grupo:
		var g: Dictionary = Gente.HEROIS[id]
		hs.append({ "id": id, "nome": meu_nome() if id == "voce" else g.nome, "valor": e.valor_de(id), "vida": maxi(1, e.vida.get(id, e.vida_max(id))), "vida_max": e.vida_max(id), "vocacao": g.get("vocacao", ""), "guarda": g.has("guarda"), "gratis": Vestir.soma(e, id, "gratis") > 0, "disfarce": Vestir.soma(e, id, "disfarce") > 0, "abafa": Vestir.soma(e, id, "abafa") > 0, "firme": Vestir.soma(e, id, "firme") > 0 })
	var b: Batalha; var caiu := "caiu:" + ",".join(lista)
	while true:
		b = _nova_batalha(hs, ins, op); b.fartura = Receitas.cura(e, 100) / 100.0
		if not op.has("chefe") and not op.has("tutorial") and not op.has("empreitada"): Boato.levar(e, b)
		ultima = b
		await ui.batalha(b, op.merged({ "caiu": v(caiu) }))
		if b.fim == "vitoria": e.bandeiras.erase(caiu)
		if b.fim != "derrota" or op.get("perder", "") == "pode": break
		# caiu: dá para refazer a conta na hora, do jeito que você entrou
		e.bandeiras[caiu] = v(caiu) + 1
		if not ui.has_method("de_novo") or not await ui.de_novo(v(caiu)): break
	for h in b.herois: e.vida[h.id] = maxi(1, h.vida)
	e.vestigios = _positivos(b.vestigios); e.itens = _positivos(b.itens)
	e.contas += b.conta.operacoes
	e.habitos = b.habitos; e.manias = b.manias; e.bandeiras.erase("cafe")
	if b.fim == "vitoria": Colcha.anotar(e, b)
	if b.fim == "vitoria":
		if b.empreitada.has("marca"): e.bandeiras[b.empreitada.marca] = b.conta.get("levou", 0)
		if b.conta.has("abriu"): e.bandeiras.abriu91 = 1
		if b.conta.fugiram: e.bandeiras.fugiram = e.bandeiras.get("fugiram", 0) + b.conta.fugiram # gente que vocês deixaram ir
		Boato.anotar(e, b); e.zerados += b.conta.zerados; e.igualados += b.conta.igualados
		e.vigiar(b.conta.operacoes / 2 + 4 * b.conta.zerados - 5 * b.conta.igualados)
		Procurado.viram(self, b.inimigos.any(func(i): return str(i.nome).begins_with("Fiscal")))
		b.conta.estilo = b.estilo()
		b.conta.virgulas += int(b.conta.virgulas * [0.0, 0.1, 0.25, 0.5][b.conta.estilo])
		if e.dom("meia"): b.conta.virgulas += ceili(b.conta.virgulas * Batente.COBRA)
		e.virgulas += b.conta.virgulas
		if e.dom("cinco"): for id in e.grupo: e.vida[id] = mini(e.vida_max(id), e.vida[id] + ceili(e.vida_max(id) * Batente.CANTA))
		for x in b.conta.vestigios: e.guardar_vestigio(x)
		var subiu := e.ganhar_xp(b.conta.xp)
		await ui.efeito("premio", b.conta.merged({ "subiu": subiu, "nivel": e.nivel }))
	if b.mania_nova != "" and b.fim != "derrota": await ui.efeito("dom", { "nome": Manias.TODAS[b.mania_nova].nome, "sobre": Manias.TODAS[b.mania_nova].sobre })
	if b.fim == "derrota" and op.get("perder", "") != "pode": await cair()
	return b.fim

## Tudo que o seu estado e o lugar põem numa luta.
func _nova_batalha(hs: Array, ins: Array, op: Dictionary) -> Batalha:
	return Batalha.new(hs, ins, {
		"sinais": e.sinais, "pode_igualar": e.pode_igualar, "pode_conluio": e.pode_conluio, "pode_una": v("somou") and "voce" in e.grupo, "tinta_max": e.tinta_max(), "ganho": e.ganho_tinta(), "inicio": (99 if v("cafe") else 0) + e.passivo("inicio") + (1 if e.dom("voce") else 0), "azar": Batalha.AZAR + (Batente.AZAR if e.dom("treze") else 0.0), "baixa": Batalha.BAIXA + (Batente.VISTA if e.dom("menosQuatro") else 0),
		"duplas": Duplas.de(e), "habitos": e.habitos, "manias": e.manias, "pode_mania": bool(v("somou")), "una_fala": v("unaVoz") and not v("unaCalada") and not v("unaMente"),
		"vestigios": e.vestigios, "itens": e.itens, "semente": dado.randi(), "crivo": Array(str(op.crivo).split(" ", false)) if op.has("crivo") else [], "juros": int(op.get("juros", mapa().juros if mapa().juros != "" else 0)), "pode_fugir": op.get("fuga", "") != "nao" and not op.has("chefe"),
		"empreitada": op.get("empreitada", {}),
	})

func _positivos(d: Dictionary) -> Dictionary:
	var r := {}
	for k in d: if d[k] > 0: r[k] = d[k]
	return r

func cair() -> void:
	var perde := 0 if Receitas.tem(e, "pao") else maxi(0, e.virgulas) / 4
	e.virgulas -= perde; e.curar(); e.vigiar(-30)
	await ui.efeito("caiu", { "perde": perde })
	if e.descanso.has("mapa"):
		for k in e.descanso: e.set(k, e.descanso[k])
	montar(); ui.mudou_mapa()
	await ui.efeito("entrar", {})
	abortou = true

func descansar(c: Dictionary) -> void:
	var preco := int(c.get("preco", 0))
	if c.has("cena"): await Roteiro.rodar(c.cena, self)
	if v("naoDorme"): e.bandeiras.erase("naoDorme"); return # a cena da cama resolveu: ou já dormiram nela, ou não quiseram
	if preco:
		var fiado: bool = e.virgulas < preco and v("caderneta") and Fiado.cabe(self, preco)
		if e.virgulas < preco and not fiado: await narrar("A diária custa %d vírgulas e você tem %d." % [preco, maxi(0, e.virgulas)]); return
		if await escolher("", "Dormir aqui custa %d vírgulas." % preco, ["Dormir fiado" if fiado else "Dormir", "Agora não"]) != 0: return
		if fiado: Fiado.anotar(self)
		e.virgulas -= preco
	await ui.efeito("dormir", {})
	e.curar(); e.vigiar(-25); e.vencidos = {}
	marcar_descanso()
	ui.salvar()
	await narrar("%s. A vigilância baixou, e os Restos voltaram a circular." % ("Vocês descansaram" if e.grupo.size() > 1 else "Você descansou"))
	await Noite.passar(self, c.get("batente", ""))
	ui.salvar()
func marcar_descanso() -> void: e.descanso = { "mapa": e.mapa, "x": e.x, "y": e.y, "dir": e.dir }

func pegar(c: Dictionary) -> void:
	e.bandeiras["pegou:%s:%s" % [e.mapa, c.id]] = 1
	await ui.efeito("pegou", {})
	if c.has("vestigio"):
		await narrar(c.get("texto", "Um vestígio. Ainda morno."))
		await comando("vestigio", [c.vestigio], {})
	if c.has("virgulas"):
		await narrar(c.get("texto", "Vírgulas no chão. Alguém errou a casa decimal."))
		await comando("virgulas", [c.virgulas], {})
	if c.has("item"):
		if c.has("texto"): await narrar(c.texto)
		await comando("item", [c.item], {})
	if c.has("memoria"): await lembrar(c.memoria)
	if c.has("texto") and not (c.has("vestigio") or c.has("virgulas") or c.has("item")): await narrar(c.texto)
	if c.has("cena"): await Roteiro.rodar(c.cena, self)

func lembrar(id: String) -> void:
	if id in e.memorias: return
	e.memorias.append(id)
	await ui.efeito("memoria", { "id": id })

func arrancar(c: Dictionary) -> void:
	var k := "cartaz:%s:%s" % [e.mapa, c.id]
	if v(k): await narrar("Só sobraram os quatro cantos colados."); return
	await narrar(c.texto)
	if await escolher("", "O cartaz está mal colado.", ["Arrancar", "Deixar"]) == 0:
		e.bandeiras[k] = 1; e.bandeiras.cartazes = v("cartazes") + 1; e.bandeiras["cartazes." + e.mapa] = v("cartazes." + e.mapa) + 1
		e.vigiar(-8)
		await ui.efeito("rasgou", { "coisa": c })
		await narrar("Menos um. A vigilância baixou um pouco.")

func ler_portao(c: Dictionary) -> void:
	if portao_aberto(c): return
	if c.has("cena"): await Roteiro.rodar(c.cena, self)
	else: await narrar("Na placa do portão: “%s”. Ele lê você, *%s*, e não abre." % [regra(c.regra)[0], N.nome(e.valor)])

func entrar_no_grupo(id: String) -> void:
	if id in e.grupo or id in e.reserva: return
	e.vida[id] = e.vida_max(id)
	(e.grupo if e.grupo.size() < Estado.GRUPO else e.reserva).append(id)
	await ui.efeito("entrou", { "id": id })

func missao(id: String, passo: String) -> void:
	if e.missoes.get(id, "") in [passo, "feita"]: return
	var nova: bool = not e.missoes.has(id)
	e.missoes[id] = passo
	e.ordem_missoes.erase(id); e.ordem_missoes.push_front(id)
	var m: Dictionary = Missoes.TODAS[id]
	var premio: Dictionary = m.get("premio", {}) if passo == "feita" else {}
	e.virgulas += premio.get("virgulas", 0)
	if premio.has("vestigio"): e.guardar_vestigio(premio.vestigio)
	if premio.has("xp"): e.ganhar_xp(premio.xp)
	await ui.efeito("missao", { "id": id, "passo": passo, "nova": nova, "premio": premio })

## Missão principal atual, para o alto da tela.
func objetivo() -> String:
	for id in e.ordem_missoes:
		var m: Dictionary = Missoes.TODAS[id]
		if m.get("principal", false) and e.missoes[id] != "feita": return m.passos[e.missoes[id]]
	return ""

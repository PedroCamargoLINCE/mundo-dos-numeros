class_name Batalha
extends RefCounted
## Regras do combate, sem tela. Cada ação devolve uma lista de eventos (dicionários com "t") para quem for animar.

const CUSTO := { "+": 1, "−": 1, "×": 2, "÷": 2, "^": 4, "√": 3 }
const MAX_INIMIGOS := 4
const PICADO := 9 ## denominador máximo: quem é picado mais fino do que isso arredonda para o inteiro mais perto
const INVERSO := { "+": "−", "−": "+", "×": "÷", "÷": "×" }

var herois: Array[Dictionary] = []
var inimigos: Array[Dictionary] = []
var sinais: Array = ["+", "−"]
var pode_igualar := true
var pode_conluio := true
var duplas: Array = [] ## os pares que já têm nome (nucleo/duplas.gd)
var pode_fugir := true
var pode_una := false ## você também pode operar com a Una, que vale 1 e está aí dentro
var tinta := 5
var tinta_max := 8
var ganho := 3
var vestigios := {}
var itens := {}
var rodada := 1
var fim := ""
var dado := RandomNumberGenerator.new()
var crivo: Array = [] ## na arena com crivo: que primo ele chama em cada rodada, em ciclo (0 = descansa)
var azarado := false ## o azar desta rodada já foi sorteado
var conta := { "operacoes": 0, "zerados": 0, "igualados": 0, "riscados": 0, "moscas": 0, "esquivas": 0, "ilesas": 0, "guardados": 0, "fugiram": 0, "xp": 0, "virgulas": 0, "vestigios": [], "sinais": {} }
var bolso := 0 ## quantas vírgulas há para roubar
var ronda := {} ## quem vem se a briga demorar (nucleo/ronda.gd)
var empreitada := {} ## outro jeito de a luta acabar (dados/empreitadas.gd)
var puxado := 0 ## quantos passos já arrastaram quem está preso
var _vieram := 0
var _turma := 0 ## com quantos inimigos a luta começou
var boato := {} ## o que um deles já sabia de vocês (nucleo/boato.gd)
var serie := 0
var habitos := {} ## o que se repete, luta após luta (nucleo/manias.gd)
var manias: Array = []
var pode_mania := false
var mania_nova := "" ## a que nasceu nesta luta
var una_fala := false
var ultimo = null ## o último número que alguém do grupo jogou numa conta

static func dano_de(v, forca := 1.0) -> int:
	return maxi(1, roundi(1.5 * sqrt(absf(N.real(v))) * forca))

## hs: [{ id, nome, valor, vida, vida_max, vocacao }]; ins: [{ nome, valor, padrao, forca, regras… }]
func _init(hs: Array, ins: Array, op := {}) -> void:
	if op.has("semente"): dado.seed = op.semente
	else: dado.seed = randi()
	for k in ["sinais", "pode_igualar", "pode_conluio", "pode_fugir", "pode_una", "tinta_max", "ganho", "crivo", "azar", "pode_mania", "una_fala", "juros", "baixa", "duplas", "empreitada", "bolso"]:
		if op.has(k): set(k, op[k])
	tinta = op.get("tinta", mini(tinta_max, ganho + 2 + op.get("inicio", 0)))
	vestigios = op.get("vestigios", {}).duplicate()
	itens = op.get("itens", {}).duplicate()
	habitos = op.get("habitos", {}).duplicate(); manias = op.get("manias", []).duplicate()
	for h in hs:
		var c: Dictionary = h.duplicate()
		c.valor = N.de(h.valor)
		c.merge({ "agiu": false, "respira": false, "vocacao": "", "gratis": false, "disfarce": false, "abafa": false, "firme": false })
		herois.append(c)
	for i in ins: entrar(i)
	_turma = ins.size()
	for i in vivos(): planejar(i)
	_puxar()

func vivos() -> Array: return inimigos.filter(func(i): return i.vivo)
func de_pe() -> Array: return herois.filter(func(h): return h.vida > 0)
func heroi(id):
	for h in herois: if h.id == id: return h
	return null
func inimigo(uid):
	for i in inimigos: if i.uid == uid: return i
	return null
func todos_agiram() -> bool: return de_pe().all(func(h): return h.agiu)

func entrar(def: Dictionary) -> Dictionary:
	serie += 1
	var i := { "forca": 1.0, "regras": {}, "padrao": ["atacar"], "resto": false }
	i.merge(def.duplicate(true), true)
	i.valor = N.de(def.valor)
	i.merge({ "uid": serie, "original": i.valor, "vivo": true, "passo": 0, "crise": false, "perde_vez": false, "fechado": "", "intencao": {}, "saida": "", "novato": false, "memoria": {} }, true)
	if not i.has("nome"): i.nome = N.nome(i.valor)
	inimigos.append(i)
	return i

## Escolhe e mostra o que o inimigo vai fazer na próxima vez dele.
func planejar(i: Dictionary) -> void:
	var p = i.padrao[i.passo % i.padrao.size()]
	if i.has("pensar") and i.pensar is Callable:
		var q = i.pensar.call(self, i)
		if q != null: p = q
	p = { "t": p } if p is String else p.duplicate()
	i.passo += 1
	i.fechado = ""
	if p.t == "atacar" and not p.get("todos", false):
		var alvos := de_pe()
		var h: Dictionary = alvos[dado.randi() % alvos.size()] if alvos.size() else {}
		if h.get("disfarce", false) and dado.randf() < 0.5: h = alvos[dado.randi() % alvos.size()] # viu a si mesmo e pensou melhor
		p.alvo = h.get("id", "")
		# quem tem "guarda" se mete na frente de quem está nas últimas
		if h.size() and h.vida * 3 <= h.vida_max:
			for g in alvos: if g.get("guarda", false) and g.id != h.id and g.vida * 3 > g.vida_max: p.alvo = g.id; p.guarda = h.id
	if p.t == "fechar": i.fechado = p.get("sinal", sinais[dado.randi() % maxi(1, sinais.size())] if sinais.size() else "")
	i.intencao = p

func dano(i: Dictionary) -> int: return dano_de(i.valor, i.forca * i.intencao.get("vezes", 1.0))
func custo(h: Dictionary, sinal: String) -> int: return 0 if h.gratis else maxi(1, CUSTO[sinal] - (1 if h.vocacao == sinal else 0) - (1 if sinal == "÷" and h.id == "meia" and "corte" in manias else 0))

func _nao(m: String, base := {}) -> Dictionary:
	var r := { "ok": false, "motivo": m, "eventos": [] }
	r.merge(base)
	return r

## O número com que o herói opera: o próprio valor, um vestígio do bolso ou o resultado de um conluio.
func operando(a: Dictionary) -> Dictionary:
	var h = heroi(a.heroi)
	if h == null or h.vida <= 0: return _nao("Esse herói não pode agir.")
	if h.agiu: return _nao("%s já agiu nesta rodada." % h.nome)
	if a.has("una"):
		if not pode_una or h.id != "voce": return _nao("A Una não responde.")
		return { "ok": true, "valor": N.de(1), "custo": 0 if "una" in manias else 1, "parceiro": null }
	if a.has("vestigio"):
		if vestigios.get(a.vestigio, 0) <= 0: return _nao("Você não tem esse vestígio.")
		return { "ok": true, "valor": N.de(a.vestigio), "custo": 0, "parceiro": null }
	if a.has("parceiro"):
		var p = heroi(a.parceiro)
		if not pode_conluio: return _nao("Vocês ainda não sabem fazer conluio.")
		if p == null or p.id == h.id or p.vida <= 0: return _nao("Escolha outro parceiro.")
		if p.agiu: return _nao("%s já agiu nesta rodada." % p.nome)
		if not a.interno in sinais: return _nao("Escolha o sinal do conluio.")
		var r := N.operar(h.valor, a.interno, p.valor, true)
		if not r.ok: return _nao(r.motivo)
		if N.zero(r.valor): return _nao("Esse conluio não dá em nada.")
		return { "ok": true, "valor": r.valor, "custo": 0 if Duplas.estreia(self, h.id, p.id) else custo(h, a.interno) - (1 if "dueto" in manias and "cinco" in [h.id, p.id] else 0), "parceiro": p }
	return { "ok": true, "valor": h.valor, "custo": 0, "parceiro": null }

## Diz o que aconteceria, sem fazer. É o que a tela mostra em cima de cada inimigo.
func prever(a: Dictionary) -> Dictionary:
	var op := operando(a)
	if not op.ok: return op
	var h = heroi(a.heroi)
	var i = inimigo(a.alvo)
	if i == null or not i.vivo: return _nao("Esse inimigo já saiu.")
	if not a.sinal in sinais: return _nao("Você não conhece esse sinal.")
	var c: int = custo(h, a.sinal) + op.custo
	var base := { "operando": op.valor, "custo": c, "parceiro": op.parceiro }
	if c > tinta: return _nao("Falta tinta: custa %d." % c, base)
	for q in i.regras.get("recusa", {}): if h.id == q or op.parceiro != null and op.parceiro.id == q: return _nao(i.regras.recusa[q], base)
	if i.fechado == a.sinal: return _nao("%s está fechado para %s." % [i.nome, a.sinal], base)
	var quem := dentro_de()
	if quem and quem != i.uid: return _nao("Primeiro quem está dentro.", base)
	if i.regras.has("atras") and vivos().any(func(o): return o.get("tipo", "") == i.regras.atras): return _nao(i.regras.get("motivo", "Tem gente na frente."), base)
	if i.regras.get("vidro", false): base.merge({ "ok": true, "valor": i.valor, "resto": null, "vidro": true }); return base
	if a.sinal in i.regras.get("imune", []): return _nao(i.regras.get("motivo", "%s ignora %s." % [i.nome, a.sinal]), base)
	if a.sinal == "÷" and N.primo(i.valor) and N.inteiro(op.valor) and op.valor != i.valor and op.valor != N.de(1):
		return _nao("Primo não se divide.", base)
	var r := N.operar(i.valor, a.sinal, op.valor)
	if not r.ok: return _nao(r.motivo, base)
	var exata: bool = a.sinal == "÷" and r.resto == null and N.inteiro(r.valor) and N.inteiro(op.valor) and absi(op.valor.x) > 1
	if i.regras.get("jura", false) and a.sinal == "÷" and N.inteiro(op.valor) and op.valor != N.de(1) and not exata: return _nao("Ele jura que é primo.", base)
	if i.regras.get("confessa", false) and exata: base.confessa = true
	if r.valor == i.valor and r.resto == null: return _nao("Não muda nada.", base)
	# 48 ÷ 65 dá zero e sobra 48: derrubava qualquer um não primo de uma vez, e o Resto igual voltava para sempre
	if r.resto != null and N.zero(r.valor): return _nao("Não cabe nem uma vez.", base)
	base.merge(r)
	return base

## Quem está no abraço da Parênteses agora (0 = ninguém): só nele dá para mexer.
func dentro_de() -> int:
	for i in vivos():
		var o = inimigo(i.memoria.get("dentro", 0))
		if i.get("tipo", "") == "parenteses" and o != null and o.vivo: return o.uid
	return 0
## Quem cobra comissão cresce dez por cento a cada conta que vocês fazem com os outros.
func _comissao(alvo: Dictionary, ev: Array) -> void:
	for o in vivos():
		if o.uid == alvo.uid or not o.regras.get("comissao", false): continue
		var q := maxi(1, roundi(absf(N.real(o.valor)) * 0.1)); var antes: Vector3i = o.valor; var r := N.operar(o.valor, "+", N.de(q))
		if r.ok: o.valor = r.valor; ev.append({ "t": "cresceu", "uid": o.uid, "sinal": "+", "com": N.de(q), "antes": antes, "depois": r.valor })

func agir(a: Dictionary) -> Dictionary:
	if fim != "": return _nao("A luta acabou.")
	var p := prever(a)
	if not p.ok: return _nao(p.motivo)
	var h = heroi(a.heroi)
	var i = inimigo(a.alvo)
	var ev := []
	var mania := Manias.da_conta(a)
	if mania != "" and Manias.contar(self, mania, ev): p = prever(a) # a mania já vale nesta conta
	tinta -= p.custo
	h.agiu = true; h.gratis = false
	if p.parceiro != null: p.parceiro.agiu = true; Duplas.bateu(self, h.id, p.parceiro.id, ev)
	if a.has("vestigio"):
		if "gole" in manias and not conta.has("gole"): conta.gole = 1
		else: vestigios[a.vestigio] -= 1
	conta.operacoes += 1; conta.sinais[a.sinal] = conta.sinais.get(a.sinal, 0) + 1
	var antes: Vector3i = i.valor
	i.valor = p.valor; ultimo = p.operando
	ev.append({ "t": "operou", "heroi": h.id, "parceiro": p.parceiro.id if p.parceiro != null else "", "una": a.has("una"), "alvo": i.uid, "sinal": a.sinal, "operando": p.operando, "antes": antes, "depois": p.valor })
	if p.has("confessa"):
		# achou quem ele tem por dentro: não há mais o que brigar
		i.vivo = false; i.saida = "confessou"
		conta.igualados += 1; conta.xp += i.get("xp", 3); conta.virgulas += i.get("virgulas", 5); conta.vestigios.append(p.valor)
		ev.append({ "t": "confessou", "uid": i.uid, "com": p.operando, "outro": p.valor, "texto": i.falas[dado.randi() % i.falas.size()] if i.has("falas") else "" })
		_conferir_fim(ev)
		return { "ok": true, "eventos": ev }
	if p.resto != null: _soltar_resto(i, p.resto, h, ev)
	_conferir(i, antes, ev)
	_ligados(i, a.sinal, p.operando, ev); _comissao(i, ev)
	if i.vivo and i.intencao.get("t", "") == "puxar": # com as mãos ocupadas ninguém se defende: larga e vem
		i.intencao = { "t": "atacar", "alvo": h.id }
		ev.append({ "t": "largou", "uid": i.uid, "texto": "" if conta.has("largou") else empreitada.larga }); conta.largou = 1
	if i.vivo and i.memoria.has("sabe") and rodada == 1: # preparou-se para outra conta
		i.memoria.erase("sabe"); i.memoria.animo = "duvida"; i.forca *= 0.5
		ev.append({ "t": "viu", "uid": i.uid, "animo": "duvida", "texto": Testemunhas.BOATO[Testemunhas.bando(i)].engano })
	_conferir_fim(ev)
	return { "ok": true, "eventos": ev }

## Quem está ligado a este inimigo sente a mesma conta (elo) ou a conta ao contrário (espelho).
func _ligados(i: Dictionary, sinal: String, com: Vector3i, ev: Array) -> void:
	for o in vivos():
		if o.uid == i.uid: continue
		var s := ""
		if i.regras.has("elo") and o.regras.get("elo") == i.regras.elo: s = sinal
		elif i.regras.has("espelho") and o.regras.get("espelho") == i.regras.espelho: s = INVERSO.get(sinal, "")
		if s == "" or s == "÷" and N.primo(o.valor) and N.inteiro(com) and com != o.valor: continue
		var r := N.operar(o.valor, s, com)
		if not r.ok or r.valor == o.valor: continue
		var antes: Vector3i = o.valor
		o.valor = r.valor
		ev.append({ "t": "cresceu", "uid": o.uid, "sinal": s, "com": com, "antes": antes, "depois": r.valor })
		_conferir(o, antes, ev)

func _soltar_resto(i: Dictionary, resto: Vector3i, h: Dictionary, ev: Array) -> void:
	if vivos().size() < MAX_INIMIGOS and not i.regras.get("sem_resto", false):
		var r := entrar({ "tipo": "resto", "nome": "Resto %s" % N.texto(resto), "valor": resto, "visual": "resto", "xp": 1, "virgulas": 0, "resto": true })
		planejar(r)
		ev.append({ "t": "resto", "uid": r.uid, "de": i.uid })
	else:
		ferir(h, clampi(absi(resto.x), 1, 6), ev, "O resto voltou em você")

## Consequências de um inimigo mudar de valor.
func _conferir(i: Dictionary, antes: Vector3i, ev: Array) -> void:
	if i.valor.y > PICADO:
		var picado: Vector3i = i.valor
		i.valor = N.de(roundi(N.real(picado)))
		ev.append({ "t": "arredondou", "uid": i.uid, "antes": picado, "depois": i.valor })
	if N.zero(i.valor) and not i.regras.get("nao_zera", false):
		i.vivo = false; i.saida = "zerado"
		if not i.resto: conta.zerados += 1
		conta.xp += i.get("xp", 3)
		conta.virgulas += i.get("virgulas", ceili(absf(N.real(i.original))))
		ev.append({ "t": "zerou", "uid": i.uid })
		if not i.resto: Manias.contar(self, "mao", ev)
		if "mao" in manias and not i.resto: pingo()
		_saiu(i, "zerado", ev)
		_testemunhar(i, "zerou", ev)
		return
	if i.regras.get("divida", false):
		# quem nasceu devendo e de repente se vê no azul não sabe o que fazer com isso
		if not i.crise and N.negativo(antes) and N.real(i.valor) > 0:
			i.crise = true; i.perde_vez = true
			ev.append({ "t": "crise", "uid": i.uid, "para": "positivo" })
			_cobrir(i, ev)
	elif i.regras.get("pureza", false):
		if not i.crise and N.primo(antes) and not N.primo(i.valor):
			i.crise = true; i.perde_vez = true
			ev.append({ "t": "crise", "uid": i.uid, "para": "composto" })
			_cobrir(i, ev)
	elif not i.crise and not i.resto and N.inteiro(antes) and N.inteiro(i.valor) and N.par(antes) != N.par(i.valor):
		i.crise = true
		if not i.regras.get("sem_crise", false):
			i.perde_vez = true
			ev.append({ "t": "crise", "uid": i.uid, "para": "par" if N.par(i.valor) else "ímpar" })
			_cobrir(i, ev)
	if i.has("ao_mudar"): i.ao_mudar.call(self, i, antes, ev)

## Colega em crise, colega na frente: um do mesmo bando que ia fazer outra coisa larga tudo e bate no lugar dele. Uma vez por luta para cada um.
func _cobrir(quem: Dictionary, ev: Array) -> void:
	var bando := Testemunhas.bando(quem)
	if not Testemunhas.COBRE.has(bando) or de_pe().is_empty(): return
	for w in vivos():
		if w.uid == quem.uid or w.perde_vez or w.memoria.has("cobriu") or quem.regras.has("elo") and w.regras.get("elo", "") == quem.regras.elo or Testemunhas.bando(w) != bando or w.intencao.get("t", "") in ["atacar", "fugir"]: continue
		w.memoria.cobriu = true; w.fechado = ""; w.intencao = { "t": "atacar", "alvo": de_pe()[dado.randi() % de_pe().size()].id }
		ev.append({ "t": "viu", "uid": w.uid, "animo": "raiva", "texto": Testemunhas.COBRE[bando][dado.randi() % Testemunhas.COBRE[bando].size()] })
		return

## Quem é do mesmo bando vê o que vocês fizeram com o colega, e reage uma vez só (dados/testemunhas.gd).
## Zerar assusta quem é menor do que o zerado, que tenta ir embora no fim da rodada, e enfurece quem é maior ou igual. Igualar deixa quem viu na dúvida: continua batendo, sem convicção, com metade da força e metade dos golpes.
func _testemunhar(quem: Dictionary, como: String, ev: Array) -> void:
	var bando := Testemunhas.bando(quem)
	if bando == "" or quem.resto: return
	for w in vivos():
		if w.uid == quem.uid or w.resto or w.memoria.has("viu") or Testemunhas.bando(w) != bando: continue
		if como == "igualou" and w.valor == quem.valor and iguais(w.uid).size(): continue # já está na mesma situação: é a vez dele
		w.memoria.viu = true
		var animo := "duvida" if como == "igualou" else "medo" if absf(N.real(w.valor)) < absf(N.real(quem.original)) else "raiva"
		match animo:
			"duvida": w.memoria.animo = "duvida"; w.forca *= 0.5
			"medo": w.memoria.animo = "medo"; w.intencao = { "t": "fugir" }; w.fechado = ""
			"raiva":
				w.memoria.animo = "raiva"; w.forca *= 1.25
		if animo != "medo": # sem saber o que pensar, ou sabendo demais: bate
			if w.intencao.get("t", "") != "atacar" and de_pe().size(): w.intencao = { "t": "atacar", "alvo": de_pe()[dado.randi() % de_pe().size()].id }; w.fechado = ""
		var falas: Array = Testemunhas.FALAS[bando][animo]
		ev.append({ "t": "viu", "uid": w.uid, "animo": animo, "texto": falas[dado.randi() % falas.size()] })

## Heróis que podem usar o = neste inimigo agora.
func iguais(uid: int) -> Array:
	var i = inimigo(uid)
	if not pode_igualar or i == null or not i.vivo or i.resto or i.regras.get("sem_igual", false): return []
	# dois inimigos que são iguais um ao outro também podem se enxergar
	if i.regras.get("gemeo", false): return vivos().filter(func(o): return o.uid != uid and o.regras.get("gemeo", false) and o.valor == i.valor)
	return de_pe().filter(func(h): return h.valor == i.valor)

func igualar(uid: int) -> Dictionary:
	var hs := iguais(uid)
	if hs.is_empty() or fim != "": return _nao("Vocês ainda não são iguais.")
	var i = inimigo(uid)
	var ev := []
	if i.has("ao_igualar") and i.ao_igualar.call(self, i, hs[0], ev): return { "ok": true, "eventos": ev }
	i.vivo = false; i.saida = "igualado"
	conta.igualados += 1
	conta.xp += i.get("xp", 3)
	var guarda: bool = not i.regras.get("sem_vestigio", false)
	if guarda: conta.vestigios.append(i.original)
	if hs[0].has("uid"): hs[0].vivo = false; hs[0].saida = "igualado"; conta.igualados += 1
	ev.append({ "t": "igualou", "uid": uid, "heroi": hs[0].get("id", ""), "gemeo": hs[0].get("uid", 0), "vestigio": i.original if guarda else null })
	if hs[0].has("id"):
		Manias.contar(self, "olho", ev)
		if "olho" in manias: hs[0].vida = mini(hs[0].vida_max, hs[0].vida + 5); pingo()
	_saiu(i, "igualado", ev)
	_testemunhar(i, "igualou", ev)
	_conferir_fim(ev)
	return { "ok": true, "eventos": ev }

func folego() -> int: return 3 if "respiro" in manias else 2
func respirar(id: String) -> Dictionary:
	var h = heroi(id)
	if h == null or h.vida <= 0 or h.agiu or fim != "": return _nao("Agora não.")
	h.agiu = true; h.respira = true
	var ev := []; Manias.contar(self, "respiro", ev)
	var q := folego()
	tinta = mini(tinta_max, tinta + q)
	return { "ok": true, "eventos": ev + [{ "t": "respirou", "heroi": id, "tinta": q }] }

## Quem está de pé gasta a vez e 2 de tinta para levantar alguém com um terço da integridade.
func caidos() -> Array: return herois.filter(func(h): return h.vida <= 0)
## Quem ainda pode ser puxado do chão no meio de uma esquiva: cada um, uma vez por luta.
func no_chao() -> String:
	for h in caidos(): if not h.get("puxado", false): return h.id
	return ""
func erguer(id: String, por: String) -> Array:
	var q = heroi(id)
	if q == null or q.vida > 0 or fim != "": return []
	q.puxado = true; q.vida = ceili(q.vida_max / 4.0)
	return [{ "t": "levantou", "heroi": por, "quem": id, "cura": q.vida }]
func levantar(id: String, quem: String) -> Dictionary:
	var h = heroi(id); var q = heroi(quem)
	if h == null or q == null or h.vida <= 0 or h.agiu or q.vida > 0 or fim != "": return _nao("Agora não.")
	if tinta < 2: return _nao("Falta tinta: custa 2.")
	tinta -= 2; h.agiu = true; q.agiu = true
	var ev := []; Manias.contar(self, "ajuda", ev)
	q.vida = ceili(q.vida_max / (2.0 if "ajuda" in manias else 3.0))
	return { "ok": true, "eventos": ev + [{ "t": "levantou", "heroi": id, "quem": quem, "cura": q.vida }] }

## Usa um item do bolso: { cura } ou { tinta }. Gasta a vez do herói.
var fartura := 1.0 ## quanto a comida rende (nucleo/receitas.gd); quem monta a luta é que diz
func usar(id: String, item: String, def: Dictionary) -> Dictionary:
	var h = heroi(id)
	if h == null or h.vida <= 0 or h.agiu or fim != "" or itens.get(item, 0) <= 0: return _nao("Agora não.")
	itens[item] -= 1; h.agiu = true
	var cura := ceili(def.get("cura", 0) * fartura)
	h.vida = mini(h.vida_max, h.vida + cura)
	tinta = mini(tinta_max, tinta + def.get("tinta", 0))
	return { "ok": true, "eventos": [{ "t": "usou", "heroi": id, "item": item, "cura": cura, "tinta": def.get("tinta", 0) }] }

func ferir(h: Dictionary, d: int, ev: Array, motivo := "") -> void:
	if h.respira: d = ceili(d / 2.0)
	if h.abafa: d = ceili(d * 0.75)
	if h.firme and d >= h.vida and h.vida > 0: d = h.vida - 1; h.firme = false; motivo = "Firme"
	h.vida = maxi(0, h.vida - d)
	ev.append({ "t": "feriu", "heroi": h.id, "dano": d, "texto": motivo })
	if h.vida == 0: ev.append({ "t": "caiu", "heroi": h.id })

# ---------- o crivo ----------
## Que números o crivo vai chamar no fim desta rodada: o da arena e o de quem estiver com ele na mão.
func crivos() -> Array:
	var r := []
	if crivo.size() and int(crivo[(rodada - 1) % crivo.size()]) > 1: r.append(int(crivo[(rodada - 1) % crivo.size()]))
	for i in vivos():
		var k: int = int(i.intencao.get("crivo", 0))
		if k > 1 and not i.perde_vez and not k in r: r.append(k)
	return r
## O crivo do k risca os múltiplos de k. O próprio k fica de pé.
static func riscavel(v: Vector3i, k: int) -> bool: return N.inteiro(v) and v.x != 0 and v.x % k == 0 and absi(v.x) != k
## Com quanto o inimigo vai estar quando o crivo passar, já contando a conta que ele faz depois de agir.
func na_hora_do_crivo(i: Dictionary, v: Vector3i) -> Vector3i:
	var d = i.intencao.get("depois")
	if d == null and i.intencao.get("t", "") == "operar": d = [i.intencao.sinal, i.intencao.com]
	if d == null or i.perde_vez: return v
	var r := N.operar(v, d[0], d[1], true)
	return r.valor if r.ok and not N.zero(r.valor) else v
func vai_ser_riscado(i: Dictionary, v: Vector3i, ks = null) -> bool:
	var na := na_hora_do_crivo(i, v)
	for k in (ks if ks != null else crivos()): if riscavel(na, k): return true
	return false
func _passar_crivo(ks: Array, ev: Array) -> void:
	for k in ks:
		if fim != "": return
		ev.append({ "t": "crivo", "k": k })
		for i in vivos():
			if riscavel(i.valor, k): _riscar(i, k, ev)
		for h in de_pe():
			if riscavel(h.valor, k): ferir(h, ceili(h.vida_max * 0.22), ev, "Riscado")
		_conferir_fim(ev)
func _riscar(i: Dictionary, k: int, ev: Array) -> void:
	var sobra: Vector3i = N.operar(i.valor, "÷", k, true).valor
	if i.has("ao_riscar"): i.ao_riscar.call(self, i, k, ev); return
	if i.regras.get("nao_zera", false):
		var antes: Vector3i = i.valor
		i.valor = sobra
		ev.append({ "t": "cresceu", "uid": i.uid, "sinal": "÷", "com": N.de(k), "antes": antes, "depois": sobra })
		_conferir(i, antes, ev); return
	i.vivo = false; i.saida = "riscado"
	conta.xp += i.get("xp", 3); conta.virgulas += i.get("virgulas", ceili(absf(N.real(i.original))))
	if not i.resto: conta.riscados += 1
	var guarda: bool = not i.resto and not i.regras.get("sem_vestigio", false)
	if guarda: conta.vestigios.append(sobra)
	ev.append({ "t": "riscou", "uid": i.uid, "k": k, "vestigio": sobra if guarda else null })

## Alguém saiu da luta (zerado, igualado, baixa). Quem ficou e se importa com isso reage: `ao_ver_sair` em dados/bichos.gd.
func _saiu(i: Dictionary, como: String, ev: Array) -> void:
	for o in vivos(): if o.has("ao_ver_sair"): o.ao_ver_sair.call(self, o, i, como, ev)

# ---------- Abaixo de Zero: a baixa e os juros ----------
const BAIXA := 4 ## até que distância do zero o Menos Quatro perdoa
var baixa := BAIXA ## até quanto ele perdoa nesta luta
var juros := 0 ## na arena com juros: no fim de cada rodada, todo inimigo se afasta do zero este tanto
## Há alguém de pé que sabe dar baixa?
func tem_baixa() -> bool: return de_pe().any(func(h): return h.vocacao == "baixa")
## Dívida pequena não se cobra: no fim da rodada, quem estiver a quatro ou menos do zero vai embora perdoado.
func leva_baixa(i: Dictionary, v: Vector3i) -> bool:
	if not tem_baixa() or i.regras.get("sem_baixa", false) or i.regras.get("nao_zera", false) and not i.regras.get("com_baixa", false): return false
	var na := na_hora_do_crivo(i, v)
	return not N.zero(na) and absf(N.real(na)) <= baixa
func _fechar_rodada(ev: Array) -> void:
	for i in vivos():
		if not leva_baixa(i, i.valor): continue
		i.vivo = false; i.saida = "baixa"
		conta.xp += i.get("xp", 3); conta.virgulas += i.get("virgulas", ceili(absf(N.real(i.original)))) / 2
		var guarda: bool = not i.resto and not i.regras.get("sem_vestigio", false)
		if not i.resto: conta.igualados += 1
		if guarda: conta.vestigios.append(i.valor)
		ev.append({ "t": "baixa", "uid": i.uid, "heroi": de_pe().filter(func(h): return h.vocacao == "baixa")[0].id, "vestigio": i.valor if guarda else null })
		if not i.resto: Manias.contar(self, "baixa", ev)
		if "baixa" in manias: tinta = mini(tinta_max, tinta + 1)
		_saiu(i, "baixa", ev)
	_conferir_fim(ev)
	if fim != "" or juros <= 0: return
	var quem := []
	for i in vivos():
		if i.regras.get("sem_juros", false) or N.zero(i.valor): continue
		var r := N.operar(i.valor, "−" if N.negativo(i.valor) else "+", juros, true)
		if not r.ok: continue
		quem.append({ "uid": i.uid, "antes": i.valor, "depois": r.valor }); i.valor = r.valor
	if quem.size(): ev.append({ "t": "juros", "k": juros, "quem": quem })

# ---------- o azar do Treze ----------
const AZAR := 0.13
var azar := AZAR ## o gato do Treze pode aumentar
const AZARES := ["Um gato preto atravessou a luta.", "Passou debaixo de uma escada que não estava ali.", "Caiu um piano. Errou por um palmo. Ele parou para pensar na vida.", "Pisou no próprio cadarço. Está de chinelo.",
	"Quebrou um espelho. Ninguém trouxe espelho.", "A mãe ligou. Ele disse que não tem mãe. Ela ouviu.", "O sapato esquerdo desistiu.", "Espirrou. Treze vezes.", "Achou uma moeda no chão. Era o olho de alguém.", "Um pombo. Só isso. Um pombo."]
## Com o Treze de pé, qualquer um pode perder a vez por puro azar. Chamar antes da vez dos inimigos.
func sortear() -> Array:
	if azarado: return []
	azarado = true
	var ev := []
	if not de_pe().any(func(h): return h.vocacao == "azar"): return ev
	for i in vivos():
		if i.perde_vez or i.regras.get("sem_azar", false) or dado.randf() >= azar: continue
		i.perde_vez = true; i.memoria.azar = "deu azar: perde a vez"
		ev.append({ "t": "azar", "uid": i.uid, "texto": AZARES[dado.randi() % AZARES.size()] })
	return ev

## Quem vai bater nesta rodada, para a esquiva em tempo real.
func atacantes() -> Array:
	return vivos().filter(func(i): return not i.perde_vez and i.intencao.get("t", "") == "atacar" and corre(i)).map(func(i): return { "uid": i.uid, "tipo": i.get("tipo", ""), "valor": i.valor, "alvo": i.intencao.get("alvo", ""), "golpe": golpe(i), "vez": i.memoria.get("golpes", 0), "animo": i.memoria.get("animo", "") }.merged(i.intencao.keys().filter(func(k): return k in ["jeito", "moldura"]).reduce(func(d, k): d[k] = i.intencao[k]; return d, {})))
## Dois do mesmo bando que atacam na mesma rodada, e já bateram antes, podem juntar os números numa conta só: [um, outro], ou [].
func dupla() -> Array:
	var vao := vivos().filter(func(i): return not i.perde_vez and i.intencao.get("t", "") == "atacar" and i.memoria.get("golpes", 0) > 0 and i.memoria.get("animo", "") != "duvida" and N.inteiro(i.valor)) if correndo.is_empty() else []
	for i in vao:
		for o in vao: if o.uid > i.uid and Testemunhas.bando(i) != "" and Testemunhas.bando(i) == Testemunhas.bando(o): return [i, o]
	return []

# ---------- quem chega batendo ----------
## Alguns têm pressa (`pressa` em dados/bichos.gd): batem uma vez, mais fraco, antes da primeira conta. Depois a luta segue como estava combinada.
## Só com companhia: na estrada, sozinho, você ainda está aprendendo a desviar.
var correndo := {} ## uid -> o que ele ia fazer nesta rodada
func corre(i: Dictionary) -> bool: return correndo.is_empty() or correndo.has(i.uid)
func largar() -> bool:
	if rodada != 1 or herois.size() < 2 or empreitada.size() or fim != "" or not correndo.is_empty() or de_pe().is_empty(): return false
	for i in vivos():
		if correndo.size() >= 2 or i.get("pressa", "") == "" or i.perde_vez or i.memoria.has("correu") or i.uid == boato.get("uid", 0): continue # quem ouviu falar de vocês não vem correndo
		i.memoria.correu = true; correndo[i.uid] = i.intencao
		i.intencao = { "t": "atacar", "alvo": de_pe()[dado.randi() % de_pe().size()].id, "vezes": 0.5 }
	return not correndo.is_empty()
func chegada(pancadas = null, pegos := {}) -> Array:
	var ev := []
	_contar_esquiva(pancadas, ev)
	for i in vivos(): if fim == "" and correndo.has(i.uid): _bater(i, pancadas, ev); _conferir_fim(ev)
	for uid in correndo: inimigo(uid).intencao = correndo[uid]
	correndo = {}
	if fim == "": _guardar(pegos, ev)
	return ev
func _contar_esquiva(pancadas, ev: Array) -> void:
	if pancadas == null or pancadas.is_empty(): return
	conta.esquivas += 1
	if pancadas.values().all(func(n): return n == 0): conta.ilesas += 1; Manias.contar(self, "liso", ev); tinta = mini(tinta_max, tinta + (2 if "liso" in manias else 1)); ev.append({ "t": "ileso" })
func _bater(i: Dictionary, pancadas, ev: Array) -> void:
	var p: Dictionary = i.intencao; var alvos := []
	if p.get("todos", false): alvos = de_pe()
	else:
		var h = heroi(p.alvo)
		alvos = [h if h != null and h.vida > 0 else de_pe()[0]]
	i.memoria.golpes = i.memoria.get("golpes", 0) + 1
	ev.append({ "t": "atacou", "uid": i.uid, "alvos": alvos.map(func(a): return a.id) })
	var na_frente: bool = p.has("guarda") and alvos[0].id == p.alvo
	if na_frente and (pancadas == null or pancadas.get(i.uid, 1) > 0): Manias.contar(self, "escudo", ev)
	var alivio := 2 / 3.0 if na_frente and "escudo" in manias else 1.0
	var doeu := 0
	for a in alvos:
		var d := ceili(dano(i) * alivio) if pancadas == null or not pancadas.has(i.uid) else ceili(golpe(i) * pancadas[i.uid] * alivio)
		if d > 0: doeu += mini(d, a.vida); ferir(a, d, ev)
	# dívida: o que ele tira de vocês é parcela paga, e sai do valor dele
	doeu = mini(doeu, absi(i.valor.x) - 1) if i.regras.get("amortiza", false) and N.inteiro(i.valor) else 0
	if doeu > 0:
		var antes: Vector3i = i.valor; var sinal := "+" if N.negativo(antes) else "−"; i.valor = N.operar(antes, sinal, doeu, true).valor
		ev.append({ "t": "cresceu", "uid": i.uid, "sinal": sinal, "com": N.de(doeu), "antes": antes, "depois": i.valor })
		if not i.memoria.has("recebeu"): i.memoria.recebeu = true; ev.append({ "t": "disse", "uid": i.uid, "texto": i.get("ao_receber", "") })

## Quanto dói cada pancada levada na esquiva. Desviar mal sai mais caro do que o automático.
func golpe(i: Dictionary) -> int: return ceili(dano(i) * 1.2)

# ---------- o que ele joga sai dele ----------
## Um número só pode jogar um pedaço igual a você se couber um você dentro dele.
func tem_parente(i: Dictionary, h: Dictionary) -> bool:
	if not i.vivo or i.resto or i.regras.has("espelho") or i.regras.get("vidro", false) or i.regras.has("atras") or i.regras.get("recusa", {}).has(h.id): return false
	return N.inteiro(i.valor) and N.inteiro(h.valor) and N.negativo(i.valor) == N.negativo(h.valor) and absi(i.valor.x) > absi(h.valor.x)
## De quem vem o pedaço nesta rodada, entre os que atacam, ou {} se de ninguém.
func parente(h: Dictionary) -> Dictionary:
	var de := vivos().filter(func(i): return not i.perde_vez and i.intencao.get("t", "") == "atacar" and corre(i) and tem_parente(i, h))
	return {} if de.is_empty() else { "uid": de[dado.randi() % de.size()].uid, "valor": h.valor }
## O que alguém guardou não volta para quem jogou: é uma conta de menos.
func _guardar(pegos: Dictionary, ev: Array) -> void:
	for uid in pegos:
		var i = inimigo(uid)
		if i == null or not i.vivo or fim != "": continue
		var r := N.operar(i.valor, "−", pegos[uid], true)
		if not r.ok: continue
		var antes: Vector3i = i.valor
		i.valor = r.valor; conta.guardados += 1
		ev.append({ "t": "guardou", "uid": uid, "com": pegos[uid], "antes": antes, "depois": r.valor, "texto": i.get("ao_guardar", "") if not i.memoria.has("guardou") else "" }); i.memoria.guardou = true
		_conferir(i, antes, ev)
		_ligados(i, "−", pegos[uid], ev)
		_conferir_fim(ev)

## Apertar na hora em que a conta chega devolve tinta.
var metades := 0 ## acerto pela metade (a Meia) junta com outro e vira um inteiro
func meia_mosca() -> bool:
	metades += 1
	if metades < 2: return false
	metades = 0; na_mosca(); return true
func na_mosca() -> void: tinta = mini(tinta_max, tinta + 1); conta.moscas += 1
func pingo() -> void: tinta = mini(tinta_max, tinta + 1)

## De 0 a 3: o quanto a luta foi bonita. Conta golpes na mosca e rodadas sem levar nada.
func estilo() -> int:
	var chances: int = conta.operacoes + conta.esquivas
	if chances == 0 or conta.esquivas == 0 and conta.moscas == 0: return 0
	var f: float = (conta.moscas + conta.ilesas * 1.5) / float(chances)
	return 3 if f >= 0.85 else 2 if f >= 0.55 else 1 if f >= 0.25 else 0

## Fim da vez do grupo: os inimigos fazem o que mostraram e começa outra rodada.
## pancadas: uid -> quantas pegaram, quando a esquiva foi jogada; null = o ataque acerta em cheio.
## pegos: uid -> o pedaço igual a um de vocês que ele jogou e alguém guardou.
func passar(pancadas = null, pegos := {}) -> Array:
	if fim != "": return []
	var ev := sortear()
	var ks := crivos()
	_contar_esquiva(pancadas, ev)
	for i in vivos():
		if fim != "" or not i.vivo: continue
		if i.perde_vez:
			i.perde_vez = false
			ev.append({ "t": "perdeu_vez", "uid": i.uid }); i.memoria.erase("azar"); continue
		var p: Dictionary = i.intencao
		if p.get("fala", "") != "": ev.append({ "t": "disse", "uid": i.uid, "texto": p.fala, "golpe": p.t == "atacar" })
		match p.t:
			"atacar":
				_bater(i, pancadas, ev)
				if N.negativo(i.valor) and not N.negativo(i.original) and tinta > 0: # quem foi empurrado para baixo de zero bebe tinta; quem nasceu lá, não
					tinta -= 1
					ev.append({ "t": "sugou", "uid": i.uid, "tinta": 1 })
			"operar":
				var r := N.operar(i.valor, p.sinal, p.com, true)
				if r.ok and not N.zero(r.valor):
					var antes: Vector3i = i.valor
					i.valor = r.valor
					ev.append({ "t": "cresceu", "uid": i.uid, "sinal": p.sinal, "com": N.de(p.com), "antes": antes, "depois": r.valor })
			"virar":
				var antes: Vector3i = i.valor
				i.valor = N.de(p.para)
				ev.append({ "t": "virou", "uid": i.uid, "antes": antes, "depois": i.valor })
			"copiar":
				if ultimo != null and ultimo != i.valor and not N.zero(ultimo):
					var antes: Vector3i = i.valor
					i.valor = ultimo
					ev.append({ "t": "virou", "uid": i.uid, "antes": antes, "depois": i.valor })
				else: ev.append({ "t": "esperou", "uid": i.uid })
			"casar":
				var par := vivos().filter(func(o): return o.uid != i.uid)
				if par.size() >= 2:
					var r := N.operar(par[0].valor, "+", par[1].valor)
					if r.ok and not N.zero(r.valor):
						ev.append({ "t": "casou", "uid": par[0].uid, "com": par[1].uid, "antes": par[0].valor, "outro": par[1].valor, "depois": r.valor })
						par[1].vivo = false; par[1].saida = "casou"; par[0].valor = r.valor
				else: ev.append({ "t": "esperou", "uid": i.uid })
			"sugar":
				var q := mini(tinta, p.get("quanto", 2))
				tinta -= q
				ev.append({ "t": "sugou", "uid": i.uid, "tinta": q })
			"chamar":
				if vivos().size() < MAX_INIMIGOS:
					var n := entrar(p.quem)
					planejar(n); n.novato = true
					ev.append({ "t": "chamou", "uid": i.uid, "novo": n.uid })
			"puxar":
				puxado += 1; if puxado >= empreitada.passos: conta.levou = 1
				ev.append({ "t": "puxou", "uid": i.uid, "passo": puxado, "texto": empreitada.falas[puxado] if puxado < empreitada.passos else empreitada.levou })
			"fugir": i.vivo = false; i.saida = "fugiu"; conta.fugiram += 1; ev.append({ "t": "escapou", "uid": i.uid })
			"fazer": p.f.call(self, i, ev) # coisa só dele: a função mora em dados/bichos.gd
			_: ev.append({ "t": "esperou", "uid": i.uid })
		if p.has("depois") and i.vivo:
			var r := N.operar(i.valor, p.depois[0], p.depois[1], true)
			if r.ok and not N.zero(r.valor):
				var antes: Vector3i = i.valor
				i.valor = r.valor
				ev.append({ "t": "cresceu", "uid": i.uid, "sinal": p.depois[0], "com": N.de(p.depois[1]), "antes": antes, "depois": r.valor })
		_conferir_fim(ev)
	if fim == "": _guardar(pegos, ev)
	if fim == "": _passar_crivo(ks, ev)
	if fim == "": _fechar_rodada(ev)
	if fim == "" and empreitada.get("t", "") == "segura" and rodada >= empreitada.rodadas:
		_acabar(ev); ev.append({ "t": "fim", "como": fim })
	if fim != "": return ev
	rodada += 1; azarado = false
	for h in herois:
		h.agiu = false; h.respira = false
	tinta = mini(tinta_max, tinta + ganho)
	for i in vivos():
		if i.novato: i.novato = false; continue
		var era: Vector3i = i.valor
		planejar(i)
		if i.valor != era: ev.append({ "t": "virou", "uid": i.uid, "antes": era, "depois": i.valor })
	_puxar()
	if empreitada.get("t", "") == "segura":
		while vivos().filter(func(i): return not i.resto).size() < _turma and vivos().size() < MAX_INIMIGOS: _reforcar(ev)
		ev.append({ "t": "recado", "texto": empreitada.falas[rodada - 1] })
	Ronda.passar(self, ev)
	ev.append({ "t": "rodada", "n": rodada })
	return ev

func fugir() -> Dictionary:
	if not pode_fugir: return _nao("Desta não dá para fugir.")
	fim = "fuga"
	return { "ok": true, "eventos": [{ "t": "fugiu" }] }

# ---------- empreitadas ----------
func _acabar(ev: Array) -> void:
	fim = "vitoria"
	if empreitada.has("fim"): ev.append({ "t": "recado", "texto": empreitada.fim })
## Mais um entra pela porta, na ordem da lista, dando a volta.
func _reforcar(ev: Array) -> void:
	var n := entrar(empreitada.reforco[_vieram % empreitada.reforco.size()]); _vieram += 1
	planejar(n); ev.append({ "t": "chamou", "uid": n.uid, "novo": n.uid })
## Escolhe quem arrasta nesta rodada: nunca o mesmo duas vezes seguidas, se houver outro.
func _puxar() -> void:
	if empreitada.get("t", "") != "puxa" or puxado >= empreitada.passos: return
	var podem := vivos().filter(func(i): return not i.resto and not i.perde_vez)
	if podem.is_empty(): return
	var i: Dictionary = podem[rodada % podem.size()]
	i.fechado = ""; i.intencao = { "t": "puxar" }

func _conferir_fim(ev: Array) -> void:
	if fim != "": return
	if de_pe().is_empty(): fim = "derrota"
	elif vivos().is_empty():
		if empreitada.get("t", "") == "segura" and rodada < empreitada.rodadas: _reforcar(ev)
		else: _acabar(ev)
	if fim != "": ev.append({ "t": "fim", "como": fim })

## Todas as contas que um herói pode tentar agora: valor próprio, conluios e vestígios.
func operandos(id: String) -> Array:
	var h = heroi(id)
	var r := [{ "heroi": id, "rotulo": N.texto(h.valor), "valor": h.valor }]
	if pode_una and id == "voce" and h.valor != N.de(1): r.append({ "heroi": id, "una": true, "rotulo": "Una", "valor": N.de(1) })
	if pode_conluio:
		for p in de_pe():
			if p.id == id or p.agiu: continue
			for s in sinais:
				if s in ["^", "√"]: continue
				var c := N.operar(h.valor, s, p.valor, true)
				if not c.ok or N.zero(c.valor) or r.any(func(x): return x.valor == c.valor): continue
				r.append({ "heroi": id, "parceiro": p.id, "interno": s, "rotulo": "%s%s%s" % [N.texto(h.valor), s, N.texto(p.valor)], "valor": c.valor })
	for k in vestigios:
		if vestigios[k] > 0: r.append({ "heroi": id, "vestigio": k, "rotulo": "vestígio", "valor": N.de(k), "quantos": vestigios[k] })
	return r

var apego := 6.0 ## quanto quem joga sozinho evita gastar vestígio
## Jogador automático, usado nos testes de equilíbrio e na dica da tela. Devolve { t, … }.
var _ks: Array = []
func melhor_jogada(prefere_igual := true) -> Dictionary:
	_ks = crivos()
	if prefere_igual:
		for i in vivos():
			if iguais(i.uid).size(): return { "t": "igualar", "alvo": i.uid }
	var livres := de_pe().filter(func(h): return not h.agiu)
	if livres.is_empty(): return { "t": "passar" }
	if caidos().size() and tinta >= 2: return { "t": "levantar", "heroi": livres[0].id, "quem": caidos()[0].id }
	var valores := de_pe().map(func(h): return h.valor)
	var melhor := {}
	var nota := -INF
	var parado := -INF
	for h in livres:
		for op in operandos(h.id):
			for s in sinais:
				for i in vivos():
					var a: Dictionary = op.duplicate()
					a.sinal = s; a.alvo = i.uid
					var p := prever(a)
					if not p.ok: continue
					var n: float = _nota(p.valor, valores, prefere_igual, i) - p.custo
					if p.has("confessa"): n = 105.0 - p.custo
					if p.has("vidro"): n = (60.0 if p.operando in valores else -50.0) - p.custo
					if i.regras.has("espelho"): n = 45.0 + 0.1 * absf(N.real(p.valor) - N.real(i.valor)) - p.custo
					if a.has("vestigio"): n -= apego
					if a.has("parceiro"): n -= 4
					if a.has("una"): n -= 1
					if p.resto != null: n -= 8
					if i.regras.get("nao_zera", false) and N.zero(p.valor): n -= 90
					var ja := _nota(i.valor, valores, prefere_igual, i)
					if p.has("vidro") or i.regras.has("espelho"): ja = -INF
					elif ja >= 40: n -= 30
					if n > nota:
						nota = n; melhor = { "t": "operar", "acao": a, "prev": p }; parado = ja
	# mexer por mexer só piora: melhor tomar fôlego
	if melhor.is_empty() or nota < parado - (1 if tinta < tinta_max else 3): return { "t": "respirar", "heroi": livres[0].id }
	return melhor

func _nota(v: Vector3i, valores: Array, prefere: bool, i: Dictionary) -> float:
	if i.regras.get("gemeo", false):
		for o in vivos(): if o.uid != i.uid and o.regras.get("gemeo", false):
			if o.valor == v: return 110
			var falta := absf(N.real(v) - N.real(o.valor))
			return 40 if (valores + ([N.de(1)] if pode_una else [])).any(func(h): return absf(N.real(h)) == falta) else -falta
	if N.zero(v): return 100
	if _ks.size() and vai_ser_riscado(i, v, _ks): return 88
	if leva_baixa(i, v): return 86
	var igualavel: bool = pode_igualar and not i.resto and not i.regras.get("sem_igual", false)
	if igualavel and v in valores: return 110 if prefere else 95
	var m := -absf(N.real(v))
	for h in valores + ([N.de(1)] if pode_una else []):
		for s in sinais:
			var r := N.operar(v, s, h)
			if r.ok and r.resto == null and (N.zero(r.valor) or (igualavel and r.valor in valores) or _ks.size() and vai_ser_riscado(i, r.valor, _ks)): return maxf(m, 40)
	return m

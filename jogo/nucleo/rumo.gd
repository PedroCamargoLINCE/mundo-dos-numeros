class_name Rumo
## Para onde a história anda agora, para quem se perdeu. Não sabe de tela: devolve o caminho no chão do mapa atual.

## passo da missão da Una: [mapa, símbolo da coisa que faz o passo andar]. O tj confere que cada um existe e tem caminho.
const PARA := {
	"falarVo": ["casaVo", "9"], "procurar": ["pomar", "g"], "escola": ["escola", "X"], "voltar": ["casaVo", "9"], "ponte": ["ponte", "g"],
	"estrada": ["portaoDesparelha", "p"], "portao": ["portaoDesparelha", "S"], "sinais": ["desparelha", "5"], "conta": ["taverna", "M"], "quinze": ["casaQuinze", "e"],
	"porao": ["somados", "6"], "cracha": ["somados", "m"], "voto": ["assembleia", "V"], "torre": ["torre3", "O"],
	"parelha": ["portaoParelha", "p"], "disfarce": ["estradaPares", "l"], "portaoPar": ["portaoParelha", "p"], "vezes": ["motel", "V"], "cartorio": ["cartorio", "D"],
	"avulsos": ["avulsos2", "D"], "carcereiro": ["avulsos2", "K"], "reencontro": ["motel", "V"], "palacio": ["gabinete", "X"],
	"crivo": ["crivoEstrada", "S"], "baixa": ["baixa", "t"], "muro": ["baixa", "9"], "registro": ["arquivo", "a"], "cassino": ["cassino", "V"],
	"torre97": ["croche", "t"], "amanhecer": ["crivo", "г"], "dueto": ["cassino", "V"], "menos": ["patioVazio", "c"],
	"lago": ["lagoZero", "G"], "vermelhoPorta": ["lagoZero", "m"], "casaCem": ["casaPenhor", "C"], "leilao": ["casaPenhor", "C"], "lotes": ["salaoLeilao", "T"],
	"pensaoNoite": ["pensaoVermelho", "C"], "avesso": ["casaMenosNove", "9"], "escolaAvesso": ["escolaAvesso", "k"], "menosNove": ["casaMenosNove", "9"],
	"cofre": ["cofrePenhor", "z"], "geloFuga": ["vermelho", "M"],
}
## Passos sem rumo de propósito: cenas que vêm até você, o Pátio (que é o próprio desafio) e o fim do que está pronto.
## No ato 4: as três cobranças se fazem em qualquer ordem, a noite do dezoito vem sozinha, e Entremeio ainda não abriu.
const SEM := ["praca", "patio1", "patio2", "patio3", "pracaCrivo", "cobrancas", "dezoito", "entremeio"]

## O próximo mapa no caminho até lá, ou "" se não há. Portas trancadas contam: chegar até elas já é o caminho.
## Só quando as portas não bastam vale também quem leva você numa cena (a porta do cassino, por exemplo).
static func proximo(de: String, ate: String) -> String:
	for cenas in [false, true]:
		var veio := { de: "" }; var fila := [de]
		while fila.size():
			var a: String = fila.pop_front()
			if a == ate:
				if a == de: return ""
				while veio[a] != de: a = veio[a]
				return a
			for c in Mapas.todos[a].coisas.values(): for x in _leva(c, cenas): if Mapas.todos.has(x) and not veio.has(x): veio[x] = a; fila.append(x)
	return ""

## Para que mapas esta coisa leva.
static var _da_cena := {}
static func _leva(c: Dictionary, cenas: bool) -> Array:
	var r: Array = [c.para[0]] if c.tipo == "porta" else []
	if cenas: for k in ["cena", "trancada"]: if c.has(k): r = r + _vai(c[k])
	return r
static func _vai(nome: String) -> Array:
	if not _da_cena.has(nome): _da_cena[nome] = []; _da_cena[nome] = _procura(Roteiro.cenas.get(nome, []))
	return _da_cena[nome]
static func _procura(bloco: Array) -> Array:
	var r := []
	for x in bloco:
		match x.t:
			"vai": r.append(x.a[0])
			"cena": r.append_array(_vai(x.a[0]))
			"se": for q in x.ramos: r.append_array(_procura(q[1]))
			"escolha", "rodizio": for q in x.opcoes: r.append_array(_procura(q.bloco))
	return r

## As casas a pisar, daqui até o alvo ou até a porta que leva a ele. Vazio quando não há o que mostrar.
static func caminho(m: Mundo) -> Array:
	var alvo = PARA.get(m.e.missoes.get("una", ""))
	if alvo == null or m.reflexo != null or m.patio != null and not m.v("patioParado"): return []
	var serve: Callable = func(c): return c.id == alvo[1]
	if m.e.mapa != alvo[0]:
		var vai := proximo(m.e.mapa, alvo[0])
		if vai == "": return []
		serve = func(c): return vai in _leva(c, false)
		if _mais_perto(m, serve).is_empty(): serve = func(c): return vai in _leva(c, true)
	var r := _mais_perto(m, serve)
	# há um portão no meio: leva até ele, que é onde está o problema
	return r if r.size() else _mais_perto(m, func(c): return c.tipo == "portao" and not m.portao_aberto(c))

static func _mais_perto(m: Mundo, serve: Callable) -> Array:
	var melhor := []
	for c in m.coisas:
		if not serve.call(c) or not m.ativa(c): continue
		var k = m.caminho(Vector2i(c.x, c.y))
		if k != null and k.size() and (melhor.is_empty() or k.size() < melhor.size()): melhor = k
	return melhor

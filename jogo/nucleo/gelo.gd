class_name Gelo
extends RefCounted
## Gelo: o chão "-" dos mapas. Quem pisa escorrega na mesma direção até bater em algo sólido ou numa coisa, ou até sair do gelo.
## Porta e gatilho no caminho seguram quem passa. Bicho não entra no gelo. Desenho em docs/MECANICAS.md.

const CHAO := "-"

static func tem(m: Mundo, p: Vector2i) -> bool: return m.chao(p) == CHAO
static func mapa_tem(mp: Dictionary) -> bool: return mp.grade.any(func(l): return l.contains(CHAO))

## Dá para dar o passo de a para a + d? (Com as mesmas regras do caminho: não se atravessa bicho nem porta por engano.)
static func _passa(m: Mundo, b: Vector2i) -> bool:
	if not m.livre(b): return false
	var c = m.coisa_em(b)
	return c == null or c.tipo != "bicho"

## As casas por onde você passa, em ordem, se estiver em `de` (já em cima do gelo) vindo na direção `foi`. Vazio se parou ali mesmo.
static func deslize(m: Mundo, de: Vector2i, foi: Vector2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	var a := de
	if foi == Vector2i.ZERO or _segura(m, a): return r
	while tem(m, a) and r.size() < 200:
		var b := a + foi
		if not _passa(m, b): break
		r.append(b); a = b
		if _segura(m, a): break
	return r
## Porta e gatilho seguram quem passa por cima.
static func _segura(m: Mundo, p: Vector2i) -> bool:
	var c = m.coisa_em(p)
	return c != null and c.tipo in ["porta", "gatilho"]

## Um passo de `a` na direção `d`, com o escorregão junto: as casas percorridas. Vazio se não dá.
static func passo(m: Mundo, a: Vector2i, d: Vector2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	if not _passa(m, a + d): return r
	r.append(a + d); r.append_array(deslize(m, a + d, d))
	return r

## Os passos (direções, uma por tecla apertada) para ir de onde você está até `alvo`, parando lá. null se não existe jeito.
## É o que o teste usa para provar que uma sala de gelo tem solução, como o resolver_espelho.
static func resolver(m: Mundo, alvo: Vector2i, de = null):
	var ini: Vector2i = m.aqui() if de == null else de
	var veio := { ini: null }; var fila: Array[Vector2i] = [ini]; var k := 0
	while k < fila.size():
		var a := fila[k]; k += 1
		if a == alvo:
			var r := []
			while veio[a] != null: r.push_front(veio[a][1]); a = veio[a][0]
			return r
		if a != ini and _segura(m, a): continue # entrou numa porta: a sala acabou ali
		for d in Mundo.DIRS.values():
			var t := passo(m, a, d)
			if t.is_empty() or veio.has(t[-1]): continue
			veio[t[-1]] = [a, d]; fila.append(t[-1])
	return null

## Todas as casas em que dá para parar saindo de `de`.
static func paradas(m: Mundo, de: Vector2i) -> Array[Vector2i]:
	var visto := { de: true }; var fila: Array[Vector2i] = [de]; var k := 0
	while k < fila.size():
		var a := fila[k]; k += 1
		if a != de and _segura(m, a): continue
		for d in Mundo.DIRS.values():
			var t := passo(m, a, d)
			if t.size() and not visto.has(t[-1]): visto[t[-1]] = true; fila.append(t[-1])
	return fila

## Casas em que dá para parar, saindo de `de`, e de onde não se chega mais a nenhuma porta: buracos sem volta. Tem de vir vazio.
static func presos(m: Mundo, de: Vector2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	# portão também é saída (abre para quem tem o valor certo, e a mesa de conta fica do lado de cá), e gatilho também:
	# ele segura quem passa, roda a cena dele e some, e dali a pessoa segue
	var portas := m.coisas.filter(func(c): return c.tipo in ["porta", "portao", "gatilho"] and m.ativa(c)).map(func(c): return Vector2i(c.x, c.y))
	if portas.is_empty(): return r
	for a in paradas(m, de):
		var daqui := paradas(m, a)
		if not portas.any(func(p): return daqui.any(func(q): return absi(q.x - p.x) + absi(q.y - p.y) <= 1)): r.append(a)
	return r

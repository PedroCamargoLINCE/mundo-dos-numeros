class_name Procurado
## A Régua não procura gente: procura número.
## Passou de MEIO de vigilância, o número que você é vai para o cartaz. Enquanto você for um número do cartaz, vale o que
## sempre valeu com vigilância alta: fiscal vê de longe, a blitz acha, a loja cobra mais.
## Virou outro número numa mesa, é outro cidadão: fiscal nenhum vem atrás (esbarrar nele ainda dá luta), a blitz passa
## e o preço volta. Ganhou de um fiscal sendo o número novo, ele entra no cartaz também (cabem CABE; o mais velho sai).
## A vigilância baixou de MEIO, o cartaz fica em branco. Tudo mora em bandeiras `procurado:<número>`; nada novo no jogo salvo.

const MEIO := 50
const CABE := 3
const LONGE := 7 ## casas de onde um fiscal vê quem está no cartaz
const PERTO := 4 ## casas de onde qualquer bicho vê qualquer um

static func lista(m: Mundo) -> Array:
	if not m.v("procurando"): return []
	var r := m.e.bandeiras.keys().filter(func(k): return k.begins_with("procurado:"))
	r.sort_custom(func(a, b): return m.e.bandeiras[a] < m.e.bandeiras[b])
	return r.map(func(k): return k.trim_prefix("procurado:"))
static func ativo(m: Mundo) -> bool: return m.v("procurando") > 0
static func sou(m: Mundo) -> bool: return ativo(m) and m.e.bandeiras.has("procurado:" + N.chave(m.valor()))
static func disfarce(m: Mundo) -> bool: return ativo(m) and not sou(m)

## O número de agora vai para o cartaz. Devolve se entrou.
static func anotar(m: Mundo) -> bool:
	if m.e.vigilancia < MEIO or sou(m): return false
	var l := lista(m)
	if l.size() >= CABE: m.e.bandeiras.erase("procurado:" + l[0])
	m.e.bandeiras.procurados = m.v("procurados") + 1
	m.e.bandeiras["procurado:" + N.chave(m.valor())] = m.e.bandeiras.procurados
	m.e.bandeiras.procurando = mini(l.size() + 1, CABE)
	return true
static func limpar(m: Mundo) -> void:
	for k in lista(m): m.e.bandeiras.erase("procurado:" + k)
	m.e.bandeiras.erase("procurando")

## A cada tique: acerta o cartaz com a vigilância. Devolve true quando o cartaz acabou de ganhar o primeiro número.
static func conferir(m: Mundo) -> bool:
	if m.e.vigilancia < MEIO:
		if ativo(m): limpar(m)
		return false
	return not ativo(m) and anotar(m)

## De quantas casas este bicho vê você.
static func alcance(m: Mundo, c: Dictionary) -> int:
	if c.has("manso"): return 0
	if not c.has("fiscal") or not ativo(m): return PERTO
	return LONGE if sou(m) else 0
## Fiscal que ia ver você e não reconhece o número: para, olha, e não vem. Uma vez por fiscal, por visita ao mapa.
static func duvida(m: Mundo, c: Dictionary, dist: int) -> bool:
	if not c.has("fiscal") or c.has("duvidou") or dist > PERTO or not disfarce(m): return false
	c.duvidou = true; c.pausa = 4
	m.e.bandeiras.duvidas = m.v("duvidas") + 1
	return true
## Ganhou de fiscal: quem apanhou conta que número bateu.
static func viram(m: Mundo, fiscal: bool) -> void: if fiscal and ativo(m): anotar(m)

static func blitz(m: Mundo) -> bool: return m.e.vigilancia >= 80 and sou(m)
static func caro(m: Mundo) -> bool: return m.e.vigilancia >= 60 and sou(m)

## "o 5", "o 5 e o 12", "o 5, o 12 e o 7".
static func nomes(m: Mundo) -> String:
	var l := lista(m).map(func(k): return "o *%s*" % N.texto(k))
	if l.is_empty(): return "ninguém"
	return l[0] if l.size() == 1 else ", ".join(l.slice(0, -1)) + " e " + l[-1]
## O que vai escrito no cartaz, para o desenho.
static func no_cartaz(m: Mundo) -> String: return " ".join(lista(m).map(func(k): return N.texto(k)))

## Z num cartaz de procurado.
static func ler(m: Mundo) -> void:
	if not ativo(m):
		await m.narrar("“PROCURA-SE.” O lugar do número está em branco. A Régua manda imprimir antes de ter quem procurar.")
		return
	m.e.bandeiras.leuProcurado = 1
	await m.narrar("“PROCURA-SE %s. Visto fazendo conta. Quem vir, avise a Régua. Quem for, queira deixar de ser.”" % nomes(m).replace("o *", "O *").replace(" e O *", " E O *"))
	if sou(m): await m.narrar("Não tem retrato. Não precisa: o número é o retrato.")
	else: await m.narrar("Você confere o seu. Não é com você. Hoje.")

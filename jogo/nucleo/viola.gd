class_name Viola
## A viola do Cinco fora da luta. Com ninguém ao alcance da mão esquerda, ela estala os dedos: o Cinco para onde está e toca.
## Enquanto a música dura, gente por perto vira para ouvir (e para de olhar para você), e fiscal e conta largam a ronda
## e vêm escutar. Quem ouve não vê: é o par da mão esquerda (nucleo/mao.gd).
## Nada disso existe antes de a história marcar violaSolta (dados/cenas/x_mecanicas_viola.txt).

const DURA := 18 ## tiques de música: uns sete segundos e meio
const FOLEGO := 8 ## tiques até ele topar tocar de novo
const OUVE := 6.5 ## casas: gente até aqui vira para ele
const ATRAI := 8.5 ## casas: bicho até aqui vem escutar
const RODA := 2 ## bicho para a esta distância, em roda
const FIXA := 8.1 ## casas: a plateia de quem toca parado no mapa (toca=1)

var onde = null ## a casa onde ele toca; null quando não toca
var resta := 0
var folego := 0
var alcance := OUVE
var _antes := {} ## índice da coisa → para onde olhava

static func pode(m: Mundo) -> bool: return bool(m.v("violaSolta")) and "cinco" in m.e.grupo
func tocando() -> bool: return onde != null
func ouvindo(i: int) -> bool: return _antes.has(i)

static func para(de: Vector2i, a: Vector2i) -> String:
	var d := a - de
	return ("d" if d.x > 0 else "e") if absi(d.x) > absi(d.y) else ("b" if d.y > 0 else "c")
static func longe(c: Dictionary, p: Vector2i) -> float: return Vector2(c.x - p.x, c.y - p.y).length()

## Onde o Cinco para para tocar: atrás de você, que é onde ele anda. Numa cena (frente = true), na casa da frente, que é onde se conversa.
static func lugar(m: Mundo, frente := false) -> Vector2i:
	var d: Vector2i = Mundo.DIRS[m.e.dir]
	for p in [m.aqui() + d, m.aqui() - d] if frente else [m.aqui() - d]:
		if m.livre(p, true): return p
	return m.aqui()

## O estalo dos dedos. Devolve se alguma coisa aconteceu.
func estalar(m: Mundo) -> bool:
	if tocando():
		parar(m); return true
	if not pode(m) or folego > 0: return false
	comecar(m, lugar(m))
	m.e.bandeiras.violas = m.v("violas") + 1
	return true

func comecar(m: Mundo, casa: Vector2i, raio := OUVE, tiques := DURA) -> void:
	parar(m)
	onde = casa; resta = tiques; alcance = raio; folego = 0
	for i in m.coisas.size():
		var c: Dictionary = m.coisas[i]
		if not _plateia(m, c, casa, raio): continue
		_antes[i] = c.dir; c.dir = para(Vector2i(c.x, c.y), casa)

static func _plateia(m: Mundo, c: Dictionary, casa: Vector2i, raio: float) -> bool:
	return c.tipo in ["npc", "loja"] and not c.has("parado") and not c.has("toca") and m.ativa(c) and Vector2i(c.x, c.y) != casa and longe(c, casa) <= raio

## A música para: cada um volta a olhar para onde olhava. Devolve quem estava ouvindo.
func parar(m: Mundo) -> Array:
	var quem := []
	if not tocando(): return quem
	for i in _antes:
		if i >= m.coisas.size(): continue
		m.coisas[i].dir = _antes[i]; quem.append(m.coisas[i])
	for c in m.coisas:
		if c.has("ouve"): c.erase("ouve"); c.pausa = 2 # um instante até lembrar o que estava fazendo
	_antes = {}; onde = null; resta = 0; folego = FOLEGO
	return quem

## Um tique do mundo. Se a música chegou ao fim sozinha, a plateia agradece.
func passar(m: Mundo) -> void:
	if not tocando():
		folego = maxi(0, folego - 1); return
	if not "cinco" in m.e.grupo:
		parar(m); return
	resta -= 1
	if resta > 0: return
	await aplauso(m, parar(m))

## Quem ouviu uma música inteira pela primeira vez deixa uma vírgula no chapéu.
## E quem tem alguma coisa a dizer sobre a música (dados/plateia.gd) diz: um por vez.
func aplauso(m: Mundo, quem: Array) -> void:
	var novas := 0; var fala := ""
	for c in quem:
		var nome: String = c.get("nome", c.id)
		if not m.v("ouviu." + Mao.chave(nome)): m.e.bandeiras["ouviu." + Mao.chave(nome)] = 1; novas += 1
		if fala == "" and Plateia.TODOS.has(nome) and not m.v("visto." + Plateia.TODOS[nome]): fala = Plateia.TODOS[nome]
	if novas == 0 and fala == "": return
	await m.rodar(func():
		if novas > 0:
			m.e.bandeiras.chapeu = m.v("chapeu") + novas
			await m.comando("virgulas", [str(novas)], {})
		if fala != "": await Roteiro.rodar(fala, m))

## Para onde o bicho vai neste tique por causa da música: "" (não é com ele), "." (fica ouvindo) ou um lado.
func isca(m: Mundo, c: Dictionary) -> String:
	if not tocando() or longe(c, onde) > ATRAI:
		if c.has("ouve"): c.erase("ouve")
		return ""
	c.ouve = true
	var d: Vector2i = onde - Vector2i(c.x, c.y)
	var lados := []
	if d.x != 0: lados.append("d" if d.x > 0 else "e")
	if d.y != 0: lados.append("b" if d.y > 0 else "c")
	if absi(d.y) > absi(d.x): lados.reverse()
	if absi(d.x) + absi(d.y) > RODA:
		for l in lados:
			var p: Vector2i = Vector2i(c.x, c.y) + Mundo.DIRS[l]
			if p != m.aqui() and m.livre(p, true): return l
	if lados.size(): c.dir = lados[0]
	return "."

## Bicho que a música tirou da ronda volta para casa quando ela acaba. "" se já está em casa.
static func volta(m: Mundo, c: Dictionary) -> String:
	var d := Vector2i(c.x0 - c.x, c.y0 - c.y)
	if absi(d.x) + absi(d.y) <= int(c.get("raio", 5)): return ""
	var lados := []
	if d.x != 0: lados.append("d" if d.x > 0 else "e")
	if d.y != 0: lados.append("b" if d.y > 0 else "c")
	if absi(d.y) > absi(d.x): lados.reverse()
	for l in lados:
		if m.livre(Vector2i(c.x, c.y) + Mundo.DIRS[l], true): return l
	return ""

## Quem toca parado no mapa (toca=1) já tem plateia quando você chega: é assim que o mundo mostra a música antes de ela ser sua.
static func fixa(m: Mundo) -> void:
	for t in m.coisas:
		if not t.has("toca") or not m.ativa(t): continue
		for c in m.coisas:
			if _plateia(m, c, Vector2i(t.x, t.y), FIXA): c.dir = para(Vector2i(c.x, c.y), Vector2i(t.x, t.y))

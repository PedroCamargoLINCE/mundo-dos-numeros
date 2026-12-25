class_name TesteViola
## A viola do Cinco fora da luta: quem vira para ouvir, o bicho que larga a ronda, o chapéu, e que a plateia está bem escrita.
## Chamado de testes/rodar.gd com o próprio corredor de testes (t.teste, t.e, t.ig).

static func mundo(com_cinco: bool) -> Robo:
	var r := Robo.new(5); var m := r.m
	m.e.mapa = "desparelha"; m.e.bandeiras = { "somou": 1, "caderno": 1, "maoSolta": 1 }; m.e.valor = "2"
	if com_cinco: m.e.grupo.append("cinco"); m.e.bandeiras.merge({ "cincoEntrou": 1, "violaSolta": 1 })
	m.montar()
	return r
static func em(m: Mundo, p: Vector2i, dir: String) -> void: m.e.x = p.x; m.e.y = p.y; m.e.dir = dir
static func casa(c: Dictionary) -> Vector2i: return Vector2i(c.x, c.y)
static func tiques(m: Mundo, n: int) -> void:
	for i in n: await m.tique()

static func conferir(t) -> void:
	t.teste("viola: o mundo mostra antes")
	var r := mundo(false); var m := r.m
	var cinco = m.coisa("Cinco"); var un = m.coisa("Unzinho"); var dez = m.coisa("Dezessete")
	t.e(cinco.has("toca") and m.ativa(cinco), "o Cinco toca na praça antes de entrar no grupo")
	t.ig([un.dir, dez.dir], [Viola.para(casa(un), casa(cinco)), Viola.para(casa(dez), casa(cinco))], "quem está na praça já chega virado para ele")
	em(m, casa(un) + Vector2i(0, 2), "b")
	t.e(not Viola.pode(m) and not await m.mao_esquerda() and not m.viola.tocando(), "sem o Cinco no grupo o estalo não faz nada")

	t.teste("viola: o estalo")
	r = mundo(true); m = r.m; un = m.coisa("Unzinho"); dez = m.coisa("Dezessete")
	t.ig(un.dir, "b", "com o Cinco no grupo ninguém toca na praça")
	m.e.bandeiras.erase("violaSolta"); em(m, casa(un) + Vector2i(0, 2), "b")
	t.e(not await m.mao_esquerda(), "antes da estreia o estalo não faz nada"); m.e.bandeiras.violaSolta = 1
	var antes: int = m.e.virgulas
	t.e(await m.mao_esquerda(), "estalou"); t.e(m.viola.tocando(), "ele toca"); t.ig(m.viola.onde, casa(un) + Vector2i(0, 1), "atrás de você")
	t.ig([un.dir, m.v("violas")], ["b", 1], "o Unzinho vira para a viola")
	t.e(m.viola.ouvindo(m.coisas.find(un)) and not m.viola.ouvindo(m.coisas.find(dez)), "o Dezessete está longe demais para ouvir")
	var tre = m.coisa("Trezinho"); t.ig(tre.dir, Viola.para(casa(tre), m.viola.onde), "o Trezinho também")
	t.e(await m.mao_esquerda(), "estalou de novo"); t.e(not m.viola.tocando(), "parou"); t.ig([un.dir, tre.dir, m.e.virgulas - antes], ["b", "b", 0], "cada um volta a olhar para onde olhava, e música pela metade não paga")
	t.e(not await m.mao_esquerda() and not m.viola.tocando(), "ele precisa de fôlego"); await tiques(m, Viola.FOLEGO)
	t.e(await m.mao_esquerda(), "depois toca de novo")

	t.teste("viola: o chapéu e a plateia")
	await tiques(m, Viola.DURA)
	t.e(not m.viola.tocando(), "a música acaba sozinha"); t.ig(m.e.virgulas - antes, 3, "três crianças, três vírgulas")
	t.ig([m.v("ouviu.Unzinho"), m.v("visto.violaCriancas"), m.v("chapeu")], [1, 1, 3], "e elas têm o que dizer, uma vez")
	await tiques(m, Viola.FOLEGO); await m.mao_esquerda(); await tiques(m, Viola.DURA)
	t.ig([m.e.virgulas - antes, m.v("visto.violaCriancas")], [3, 1], "quem já ouviu não paga duas vezes nem repete a fala")

	t.teste("viola: quem ouve não vê")
	r = mundo(true); m = r.m; dez = m.coisa("Dezessete"); dez.dir = "b"
	var eu := casa(dez) + Vector2i(0, 2)
	em(m, eu, "c"); t.e(Mao.ve(m, dez), "o Dezessete, virado para baixo, vê você")
	m.viola.comecar(m, casa(dez) + Vector2i(0, -3))
	t.ig(dez.dir, "c", "com a viola do outro lado ele vira"); t.e(not Mao.ve(m, dez), "e não vê mais")
	m.viola.parar(m); t.ig(dez.dir, "b", "acabou a música, olha de novo")

	t.teste("viola: o bicho larga a ronda")
	r = mundo(true); m = r.m
	var w = m.coisa("W"); var toca := casa(w) + Vector2i(-4, 0)
	em(m, casa(w) + Vector2i(-3, 0), "d")
	t.e(m.livre(toca, true) and m.livre(m.aqui(), true), "o chão do teste está livre")
	t.ig(Viola.lugar(m), toca, "o Cinco fica atrás de você")
	await m.mao_esquerda()
	await m.tique()
	t.e(w.get("ouve", false) and not w.get("viu", false), "o fiscal ouve e não vê você, a três casas")
	await tiques(m, 6)
	t.e(r.lutas.is_empty(), "passou por você sem começar luta"); t.e(Viola.longe(w, toca) <= Viola.RODA + 1, "e parou em roda da viola")
	await m.pisar(casa(w)); t.e(r.lutas.is_empty(), "nem esbarrando nele")
	em(m, casa(w) + Vector2i(0, -12), "c") # sai de perto: o que vem agora é só a volta para casa
	await tiques(m, Viola.DURA); t.e(not m.viola.tocando() and not w.has("ouve"), "a música acabou e ele acordou")
	w.x = w.x0 - 12; await tiques(m, 40)
	t.e(absi(w.x - w.x0) + absi(w.y - w.y0) <= int(w.get("raio", 5)), "bicho tirado da ronda volta para ela")
	m.viola.comecar(m, casa(w) + Vector2i(-3, 0)); var b: String = await m.batalhar(w.luta, w)
	t.e(not m.viola.tocando() and b != "", "começou luta, o Cinco larga a viola")

	t.teste("viola: a cena e o jogo salvo antigo")
	r = mundo(false); m = r.m; cinco = m.coisa("Cinco"); em(m, casa(cinco) + Vector2i(0, 1), "c")
	m.e.grupo.append("cinco"); await m.rodar(func(): await Roteiro.rodar("violaEstreia", m))
	t.ig([m.v("violaSolta"), m.viola.tocando(), m.viola.onde], [1, true, casa(cinco)], "na estreia ele toca do lugar dele na praça")
	t.e(m.viola.ouvindo(m.coisas.find(m.coisa("Dezessete"))), "e a praça inteira ouve")
	m.e.bandeiras = { "cincoEntrou": 1 }; m.acertar(); t.ig(m.v("violaSolta"), 1, "jogo salvo de antes já vem com a viola solta")

	t.teste("viola: a plateia está bem escrita")
	for nome in Plateia.TODOS:
		t.e(Gente.PESSOAS.has(nome), "plateia de quem? %s" % nome)
		t.e(Roteiro.cenas.has(Plateia.TODOS[nome]), "falta a cena %s" % Plateia.TODOS[nome])

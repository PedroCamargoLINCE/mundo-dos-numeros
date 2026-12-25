class_name TesteCaixote
## Caixotes de empurrar (nucleo/caixote.gd): empurrão, soma, gelo, balança, arrumação, e as salas do jogo resolvidas passo a passo.
## Chamado de testes/rodar.gd com o próprio corredor de testes (t.teste, t.e, t.ig).

const SALA := """mapa teste_caixote
nome Teste
regiao vila
musica vila
dentro
base _
grade
!!!!!!!!g!
!i_______!
!__a_b___!
!________!
!_c---_K_!
!____r___!
!!!!!!!!!!
coisas
i marca
g porta vila a:b trancada=portaTrancada
a objeto caixote caixote=1
b objeto caixote caixote=2
c objeto caixote caixote=4
r objeto vassouras arruma=1
K objeto balanca balanca="=7" abre=g marca=pesouSete atravessa=1
"""
## Como se resolve cada sala de caixote do jogo: mapa -> passos desde a porta de entrada.
const SAIDAS := {
	"fundoFalso": ["s:c", "ddddddddcceeeeeebeecdbdcc", "g"],
	"fundoFalso2": ["s:c", "dddddcceeeeeeeebeecdbdcc", "h"],
	"deposito1": ["s:c", "ccdddddbddceeeebecc", "g"],
	"deposito2": ["s:c", "eeeeccccbbddddcceeeeecdddddddd", "h"],
	"deposito3": ["s:c", "dccceeecddddbddddbbdddcceecddd", "g"],
}

static func conferir(t) -> void:
	t.teste("caixote: empurrar e somar")
	Mapas.ler(SALA, "teste"); for x in Mapas.erros: t.e(false, x)
	var r := Robo.new(3); var m := r.m; m.e.mapa = "teste_caixote"; m.por("i"); m.montar()
	var a = m.coisa("a"); var b = m.coisa("b"); var c = m.coisa("c"); var K = m.coisa("K")
	var P := func(x): return [x.x, x.y]
	t.e(not m.livre(Vector2i(a.x, a.y)) and m.caminho(Vector2i(4, 2)) != null, "caixote fica no caminho, e o caminho dá a volta")
	await r.passos("bdd"); t.ig([P.call(a), m.aqui()], [[4, 2], Vector2i(3, 2)], "empurrou, andou uma casa, e você foi atrás")
	t.ig(m.v("somasDeCaixote"), 0, "encostar ainda não é somar: tem que empurrar")
	await r.passos("d"); t.ig([b.caixote, m.ativa(a), m.v("somasDeCaixote"), m.aqui()], ["3", false, 1, Vector2i(4, 2)], "um contra o outro: ficou um só, de 1 + 2")
	t.e(r.diario.any(func(l): return l.contains("viraram um")), "a primeira soma tem a sua cena")

	t.teste("caixote: gelo e balança")
	await r.passos("ddcdbb"); t.ig([P.call(b), m.aqui()], [P.call(K), Vector2i(7, 3)], "o 3 foi até a balança")
	t.ig([m.v("pesouSete"), m.v("aberta:teste_caixote:g")], [0, 0], "peso errado não abre nada")
	await r.passos("eeeeeeb"); m.e.dir = "d"
	t.e(await m.interagir(), "Z também empurra"); t.ig([P.call(c), m.aqui()], [[6, 4], Vector2i(1, 4)], "no gelo o caixote escorrega até o chão firme, e você fica")
	m.e.x = 5; m.e.y = 4; await m.empurrar(c)
	t.ig([b.caixote, m.ativa(c), m.v("pesouSete"), m.v("aberta:teste_caixote:g")], ["7", false, 1, 1], "o 4 encostou no 3 em cima da balança de 7: a porta abre e a bandeira marca")
	t.e(Caixote.pesar(m).is_empty(), "uma balança só acerta uma vez")
	t.ig(Caixote.ler(K), "Uma balança de chão, com um mostrador. Ela diz: *só o 7*.", "o mostrador")
	m.e.x = 6; await m.empurrar(b); t.ig(P.call(b), [8, 4], "sai da balança como entrou")
	m.e.x = 7; t.e(not await m.empurrar(b), "a parede segura"); t.ig(P.call(b), [8, 4], "ficou onde estava")
	await m.interagir(); t.e(r.diario[-1].contains("não vai"), "com Z o narrador avisa: %s" % r.diario[-1])

	t.teste("caixote: arrumar")
	m.e.x = 5; m.e.y = 4; m.e.dir = "b"; await m.interagir()
	t.ig([P.call(a), a.caixote, m.ativa(a), P.call(b), b.caixote, P.call(c), c.caixote, m.ativa(c)], [[3, 2], "1", true, [5, 2], "2", [2, 4], "4", true], "a vassoura põe cada um no lugar, com o número de antes")
	t.ig(m.v("aberta:teste_caixote:g"), 1, "o que abriu continua aberto")
	Mapas.todos.erase("teste_caixote")

	t.teste("caixote: as salas do jogo têm saída")
	for id in Mapas.todos:
		var mp = Mapas.todos[id]
		var tem := false; for k in mp.coisas: if mp.coisas[k].has("balanca"): tem = true
		if not tem: continue
		t.e(SAIDAS.has(id), "%s tem balança e ninguém escreveu como se resolve (testes/caixote.gd)" % id)
		if not SAIDAS.has(id): continue
		var q := Robo.new(3); var w := q.m; w.e.mapa = id; w.por(SAIDAS[id][0]); w.montar()
		t.e(w.coisas.any(func(x): return x.has("arruma")), "%s: tem como arrumar a sala sem sair" % id)
		var porta = w.coisa(SAIDAS[id][2])
		t.e(porta.has("trancada") and not w.v("aberta:%s:%s" % [id, porta.id]), "%s: a porta começa fechada" % id)
		await q.passos(SAIDAS[id][1])
		t.ig(q.falhas, [] as Array[String], "%s: os passos" % id)
		t.e(w.v("aberta:%s:%s" % [id, porta.id]), "%s: resolvida, a porta abre" % id)
		t.e(w.caminho(Vector2i(porta.x, porta.y) + Vector2i.DOWN) != null, "%s: e dá para chegar nela" % id)
		for x in w.coisas: if x.has("arruma"): w.e.dir = "c"; await w.rodar(func(): await Caixote.olhar(w, x)); break
		t.e(w.coisas.all(func(x): return not x.has("caixote") or (x.x == x.x0 and x.y == x.y0 and w.ativa(x))), "%s: arrumou" % id)

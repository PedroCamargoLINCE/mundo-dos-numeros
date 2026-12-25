extends SceneTree
## godot --headless --path jogo -s testes/rodar.gd [-- diario]

var ok := 0
var erros: Array[String] = []
var atual := ""

func teste(nome: String) -> void: atual = nome
func e(cond: bool, texto: String) -> void:
	if cond: ok += 1
	else: erros.append("%s: %s" % [atual, texto])
func ig(a, b, texto := "") -> void: e(a == b, "%s esperava %s, veio %s" % [texto, b, a])

func _init() -> void: _tudo.call_deferred()

func _tudo() -> void:
	Roteiro.carregar(); Mapas.carregar()
	arquivos(); janela(); numeros(); batalha(); pares(); primos(); negativos(); levantar(); roteiros(); mapas(); salvar()
	ConfereCombate.tudo(self)
	await batente(); await fiado(); await vestir(); await colcha(); await duplas(); await receitas(); await botoes(); await reserva(); await noites(); manias()
	await TesteMao.conferir(self)
	await TesteViola.conferir(self)
	await TesteJeito.conferir(self)
	await TesteCaixote.conferir(self)
	await TesteProcurado.conferir(self)
	await TesteParImpar.conferir(self)
	TesteGelo.conferir(self)
	rumo()
	if not "regras" in OS.get_cmdline_user_args(): await historia()
	for x in erros: printerr("FALHOU  ", x)
	print("%d conferências certas, %d erradas" % [ok, erros.size()])
	quit(1 if erros.size() else 0)

## Nenhum arquivo com marca de conflito do git, e todo roteiro compila, até os que esta bateria não usa (a tela de luta, por exemplo).
func arquivos(pasta := "res://") -> void:
	teste("arquivos")
	for d in DirAccess.get_directories_at(pasta): if not d.begins_with("."): arquivos(pasta.path_join(d))
	for f in DirAccess.get_files_at(pasta):
		var x := pasta.path_join(f)
		if not f.get_extension() in ["gd", "txt", "tscn", "gdshader", "godot"]: continue
		var linhas := FileAccess.get_file_as_string(x).split("\n")
		for i in linhas.size(): if linhas[i].begins_with("<<<<<<< ") or linhas[i].begins_with(">>>>>>> ") or linhas[i] == "=======": e(false, "%s:%d: sobrou marca de conflito" % [x, i + 1])
		if f.get_extension() == "gd": var s = load(x); e(s is GDScript and s.can_instantiate(), "%s não compila" % x)

## Quem se perde vê para onde ir: todo passo da história tem um alvo que existe e dá para alcançar.
func rumo() -> void:
	teste("rumo")
	for k in Missoes.TODAS.una.passos: e(Rumo.PARA.has(k) or k in Rumo.SEM, "o passo “%s” não tem rumo em nucleo/rumo.gd" % k)
	var de := "vila"
	for k in Rumo.PARA:
		var a: Array = Rumo.PARA[k]
		if not Mapas.todos.has(a[0]): e(false, "%s: não há mapa %s" % [k, a[0]]); continue
		e(Mapas.todos[a[0]].coisas.has(a[1]), "%s: não há %s em %s" % [k, a[1], a[0]])
		e(de == a[0] or Rumo.proximo(de, a[0]) != "", "%s: não há portas de %s até %s" % [k, de, a[0]]); de = a[0]
	var m := Mundo.new(Robo.new()); m.e.mapa = "vila"; m.e.missoes = { "una": "procurar" }; m.e.bandeiras.acordou = 1; m.por("a:b"); m.montar()
	var c := Rumo.caminho(m); e(c.size() > 3, "da vila há caminho até o pomar (%d casas)" % c.size())

func janela() -> void:
	teste("janela")
	var barra := Vector2i(16, 39)
	ig(Principal.caber(Vector2i(1280, 720), barra, Rect2i(0, 0, 1920, 1040)).size, Vector2i(1280, 720), "sobra tela, não mexe")
	for area in [Rect2i(0, 0, 1366, 720), Rect2i(0, 48, 1366, 720), Rect2i(60, 0, 1220, 1024), Rect2i(-1280, 0, 1280, 680)]:
		var q := Principal.caber(Vector2i(1280, 720), barra, area); var fora := Rect2i(q.position, q.size + barra)
		e(area.encloses(fora), "janela %s sai da área %s" % [fora, area]); e(absf(float(q.size.x) / q.size.y - 16.0 / 9) < 0.01, "proporção %s" % q.size)

func c(a, s, b, exata := false) -> String:
	var r := N.operar(a, s, b, exata)
	return N.chave(r.valor) if r.ok else r.motivo

func numeros() -> void:
	teste("cânone")
	for a in range(1, 40): for b in range(1, 40):
		var soma: Vector3i = N.operar(a, "+", b).valor
		var mult: Vector3i = N.operar(a, "×", b).valor
		if a % 2 and b % 2: e(N.par(soma) and N.impar(mult), "ímpares %d e %d" % [a, b])
		if a % 2 == 0 and b % 2 == 0: e(N.par(soma) and N.par(mult), "pares %d e %d" % [a, b])
	teste("contas")
	for t in [[1, "+", 1, "2"], ["1/2", "+", "1/3", "5/6"], [3, "−", 7, "-4"], [6, "×", "1/2", "3"], [2, "^", 5, "32"], [2, "^", -1, "1/2"], [-2, "^", -1, "-1/2"], [49, "√", 2, "7"],
		[8, "÷", -2, "-4"], ["√2", "×", "√2", "2"], ["√2", "+", "√2", "2√2"], ["√2", "×", "√6", "2√3"], [2, "√", 2, "√2"], ["√8", "+", 0, "2√2"], [2, "÷", "√2", "√2"], ["√2", "^", 4, "4"], ["π", "+", "π", "2π"], ["π", "÷", "π", "1"], ["1/2", "√", 2, "√2/2"]]:
		ig(c(t[0], t[1], t[2]), t[3], "%s %s %s" % [t[0], t[1], t[2]])
	ig(c(17, "÷", 5, true), "17/5")
	var d := N.operar(17, "÷", 5); ig([N.chave(d.valor), N.chave(d.resto)], ["3", "2"])
	d = N.operar(-17, "÷", 5); ig(d.valor.x * 5 + d.resto.x, -17)
	for t in [[1, "÷", 0], [9999, "+", 1], [-4, "√", 2], ["√2", "+", 1], ["π", "×", "π"], ["√2", "×", "π"]]: e(not N.operar(t[0], t[1], t[2]).ok, "%s devia ser recusada" % [t])
	teste("facções")
	ig(N.faccoes(2), ["primos", "pares", "inteiros"]); ig(N.faccoes(9), ["quadrados", "impares", "inteiros"]); ig(N.faccoes("1/2"), ["partidos"]); ig(N.faccoes("√2"), ["irracionais"])
	ig(N.faccoes(0), ["zero"]); e(not N.primo(1) and not N.primo(91) and N.primo(97), "primos"); ig(N.fatores(91), [7, 13])
	teste("nomes")
	for t in [[1, "Um"], [21, "Vinte e Um"], [100, "Cem"], [101, "Cento e Um"], [1000, "Mil"], [1200, "Mil e Duzentos"], [1984, "Mil Novecentos e Oitenta e Quatro"], [-4, "Menos Quatro"], ["3/4", "Três Quartos"], ["2/13", "Dois Treze avos"], ["√2", "Raiz de Dois"], ["-√2", "Menos Raiz de Dois"], ["2√3", "Dois Raiz de Três"], ["π", "Pi"]]: ig(N.nome(t[0]), t[1])

func h(id: String, valor, op := {}) -> Dictionary: return { "id": id, "nome": id, "valor": valor, "vida": 30, "vida_max": 30 }.merged(op)
func luta(hs: Array, ins: Array, op := {}) -> Batalha:
	return Batalha.new(hs, ins.map(func(i): return i if i is Dictionary else { "nome": "X", "valor": i }), { "sinais": ["+", "−", "×", "÷"], "semente": 5, "tinta": 20, "tinta_max": 20 }.merged(op, true))

func batalha() -> void:
	teste("zerar e igualar")
	var b := luta([h("a", 3)], [3]); var u: int = b.vivos()[0].uid
	b.agir({ "heroi": "a", "sinal": "−", "alvo": u }); ig([b.fim, b.conta.zerados, b.conta.virgulas], ["vitoria", 1, 3])
	b = luta([h("a", 3)], [6]); u = b.vivos()[0].uid; e(not b.igualar(u).ok, "não eram iguais")
	b.agir({ "heroi": "a", "sinal": "−", "alvo": u }); e(b.igualar(u).ok, "agora são iguais"); ig([b.fim, N.chave(b.conta.vestigios[0])], ["vitoria", "6"])
	teste("divisão")
	b = luta([h("a", 5), h("b", 5)], [16, 17]); u = b.vivos()[0].uid
	b.agir({ "heroi": "a", "sinal": "÷", "alvo": u }); ig(b.vivos().map(func(i): return N.chave(i.valor)), ["3", "17", "1"])
	ig(b.prever({ "heroi": "b", "sinal": "÷", "alvo": b.vivos()[1].uid }).motivo, "Primo não se divide.")
	b = luta([h("a", 65), h("b", 48)], [48]); u = b.vivos()[0].uid
	ig(b.prever({ "heroi": "a", "sinal": "÷", "alvo": u }).motivo, "Não cabe nem uma vez."); ig(N.chave(b.prever({ "heroi": "b", "sinal": "÷", "alvo": u }).valor), "1", "por ele mesmo cabe")
	teste("crise de identidade")
	b = luta([h("a", 1)], [6]); u = b.vivos()[0].uid
	b.agir({ "heroi": "a", "sinal": "−", "alvo": u }); b.passar(); ig(b.herois[0].vida, 30, "perdeu a vez")
	b.agir({ "heroi": "a", "sinal": "−", "alvo": u }); b.passar(); ig(b.herois[0].vida, 30 - Batalha.dano_de(4), "só na primeira vez")
	teste("conluio e fechado")
	b = luta([h("a", 3), h("b", 5)], [{ "nome": "E", "valor": 8, "padrao": [{ "t": "fechar", "sinal": "+" }] }], { "vestigios": { "8": 1 } }); u = b.vivos()[0].uid
	e(not b.prever({ "heroi": "a", "sinal": "+", "alvo": u }).ok, "fechado para +")
	var a := { "heroi": "a", "parceiro": "b", "interno": "+", "sinal": "−", "alvo": u }
	ig([N.chave(b.prever(a).valor), b.prever(a).custo], ["0", 2]); ig(N.chave(b.prever({ "heroi": "a", "vestigio": "8", "sinal": "÷", "alvo": u }).valor), "1")
	b.tinta = 1; e(b.prever(a).motivo.contains("tinta"), "falta tinta"); b.tinta = 9; b.agir(a); ig(b.fim, "vitoria")
	teste("do avesso")
	b = luta([h("a", 5)], [3]); b.agir({ "heroi": "a", "sinal": "−", "alvo": b.vivos()[0].uid }); ig([N.chave(b.vivos()[0].valor), b.fim], ["-2", ""])

## As regras de Parelha: ligados, espelho, reflexo, cupido, cadeado e o arredondamento.
func pares() -> void:
	teste("Parelha")
	var bicho := func(t: String, v := ""): return Bichos.TODOS[t].merged({ "tipo": t }).merged({ "valor": v if v != "" else Bichos.TODOS[t].valor }, true)
	var tudo := { "sinais": ["+", "−", "×", "÷"], "tinta": 12, "tinta_max": 12, "semente": 3 }
	var b := Batalha.new([h("a", 4), h("c", "1/2")], [bicho.call("grude", "10"), bicho.call("grude", "24")], tudo)
	b.agir({ "heroi": "a", "sinal": "−", "alvo": 1 }); ig([b.inimigo(1).valor.x, b.inimigo(2).valor.x], [6, 20], "elo repete a conta")
	b = Batalha.new([h("a", 4)], [bicho.call("prefeito"), bicho.call("prefeitoVidro")], tudo)
	b.agir({ "heroi": "a", "sinal": "÷", "alvo": 1 }); ig([b.inimigo(1).valor.x, b.inimigo(2).valor.x], [16, 256], "o espelho faz a conta ao contrário")
	b = Batalha.new([h("a", 4)], [bicho.call("reflexo", "30")], tudo)
	b.agir({ "heroi": "a", "sinal": "−", "alvo": 1 }); ig(b.inimigo(1).valor.x, 30, "o vidro devolve")
	b.passar({ 1: 0 }); ig(b.inimigo(1).valor.x, 4, "e copia o último número"); e(b.igualar(1).ok and b.fim == "vitoria", "aí dá para se enxergar")
	b = Batalha.new([h("a", 4)], [bicho.call("cupido").merged({ "pensar": Bichos.LOGICA.cupido.pensar }), bicho.call("grude", "10"), bicho.call("juros", "5")], tudo)
	b.passar(); ig([b.vivos().size(), b.inimigo(2).valor.x], [2, 15], "o cupido casa os outros dois")
	b = Batalha.new([h("a", 4), h("c", 24)], [bicho.call("carcereiro"), bicho.call("cadeado")], tudo)
	e(not b.prever({ "heroi": "a", "sinal": "−", "alvo": 1 }).ok, "atrás das grades ninguém encosta"); b.agir({ "heroi": "c", "sinal": "−", "alvo": 2 }); e(b.prever({ "heroi": "a", "sinal": "−", "alvo": 1 }).ok, "sem cadeado, sim")
	b = Batalha.new([h("a", "1/4"), h("c", "1/4")], [{ "valor": "9" }], tudo)
	b.agir({ "heroi": "a", "sinal": "×", "alvo": 1 }); ig(b.inimigo(1).valor, Vector3i(9, 4, 1), "quebrado simples fica"); b.agir({ "heroi": "c", "sinal": "×", "alvo": 1 }); ig(b.inimigo(1).valor, Vector3i(1, 1, 1), "picado demais arredonda")

## As regras do Crivo: o crivo no fim da rodada, quem jura, quem confessa, os gêmeos, o Treze e os dois chefes.
func primos() -> void:
	teste("Crivo")
	var bicho := func(t: String, v := ""): return Bichos.TODOS[t].merged({ "tipo": t }).merged(Bichos.LOGICA.get(t, {})).merged({ "valor": v if v != "" else Bichos.TODOS[t].valor }, true)
	var tudo := { "sinais": ["+", "−", "×", "÷"], "tinta": 40, "tinta_max": 40, "semente": 3 }
	var so := func(b: Batalha, uid: int, i: Dictionary): b.inimigo(uid).intencao = i
	# risca múltiplos, menos o próprio primo, de qualquer lado
	var b := Batalha.new([h("a", 2), h("c", 12)], [bicho.call("capanga", "9"), bicho.call("capanga", "3"), bicho.call("testador")], tudo)
	so.call(b, 1, { "t": "esperar" }); so.call(b, 2, { "t": "esperar" }); so.call(b, 3, { "t": "esperar", "crivo": 3 })
	ig(b.crivos(), [3]); e(b.vai_ser_riscado(b.inimigo(1), N.de(9)), "avisa antes"); b.passar()
	ig([b.inimigo(1).vivo, b.inimigo(2).vivo, b.heroi("a").vida, b.heroi("c").vida < 30, N.chave(b.conta.vestigios[0])], [false, true, 30, true, "3"], "crivo do 3")
	b = Batalha.new([h("a", 2)], [bicho.call("capanga", "7")], tudo.merged({ "crivo": [3, 0] })); so.call(b, 1, { "t": "esperar", "depois": ["+", "2"] })
	e(b.vai_ser_riscado(b.inimigo(1), N.de(7)), "conta com o que ele ainda vai fazer"); b.passar(); ig(b.fim, "vitoria", "7 + 2 = 9, riscado"); 
	# pureza, jura e confissão
	b = Batalha.new([h("a", 1)], [bicho.call("capanga")], tudo); b.agir({ "heroi": "a", "sinal": "+", "alvo": 1 }); e(b.inimigo(1).perde_vez, "deixou de ser primo")
	b = Batalha.new([h("a", 2), h("c", 7)], [bicho.call("falsoPrimo"), bicho.call("riscado", "33")], tudo)
	ig(b.prever({ "heroi": "a", "sinal": "÷", "alvo": 1 }).motivo, "Ele jura que é primo."); b.agir({ "heroi": "c", "sinal": "÷", "alvo": 1 }); ig([b.inimigo(1).saida, N.chave(b.conta.vestigios[0])], ["confessou", "7"])
	b.agir({ "heroi": "a", "sinal": "÷", "alvo": 2 }); e(b.inimigo(2).vivo, "33 por 2 sobra")
	# gêmeos
	b = Batalha.new([h("a", 5)], [bicho.call("gemeo"), bicho.call("gemeo", "31")], tudo); b.agir({ "heroi": "a", "sinal": "−", "alvo": 1 }); ig([b.inimigo(1).valor.x, b.inimigo(2).valor.x], [24, 26], "dois de diferença")
	# o Treze: azar e guarda
	var azar := 0
	for s in 400:
		b = Batalha.new([h("treze", 13, { "vocacao": "azar" })], [{ "valor": 20 }], { "semente": s + 1 })
		if b.sortear().size(): azar += 1; e(b.inimigo(1).perde_vez and b.sortear().is_empty(), "sorteia uma vez só")
	e(azar > 30 and azar < 80, "azar em %d de 400" % azar)
	b = Batalha.new([h("treze", 13, { "guarda": true }), h("a", 2, { "vida": 5 })], [{ "valor": 20 }], tudo); ig(b.inimigo(1).intencao.alvo, "treze", "entra na frente")
	# Noventa e Um: o Treze não opera nele, e dividir por sete abre
	b = Batalha.new([h("treze", 13), h("a", 2), h("c", 5)], [bicho.call("noventaUm")], tudo)
	ig([b.prever({ "heroi": "treze", "sinal": "−", "alvo": 1 }).ok, b.prever({ "heroi": "c", "parceiro": "treze", "interno": "+", "sinal": "−", "alvo": 1 }).ok, b.prever({ "heroi": "a", "sinal": "÷", "alvo": 1 }).motivo], [false, false, "Ele jura que é primo."])
	var sete := { "heroi": "a", "parceiro": "c", "interno": "+", "sinal": "÷", "alvo": 1 }
	b.agir(sete); ig([b.fim, b.inimigo(1).valor.x, b.inimigo(1).memoria.has("quase")], ["", 91, true], "cedo demais: ele segura a mão, e vocês sabem que acharam")
	b.passar({ 1: 0 }); b.passar({ 1: 0 }); b.inimigo(1).valor = N.de(91); b.agir(sete); ig([b.fim, b.conta.get("abriu", 0)], ["vitoria", 1], "2 + 5 = 7")
	# Madrinha: só o crivo dela tira ponto; o que sobra se desfaz
	b = Batalha.new([h("a", 1), h("c", 5)], [bicho.call("madrinha")], tudo); ig(b.crivos(), [2])
	b.agir({ "heroi": "a", "sinal": "−", "alvo": 1 }); b.passar({ 1: 0 }); ig([b.inimigo(1).valor.x, b.inimigo(1).memoria.pontos, b.crivos()], [89, 1, [3]], "perdeu um ponto")
	b.agir({ "heroi": "c", "sinal": "−", "alvo": 1 }); b.agir({ "heroi": "a", "sinal": "+", "alvo": 1 }); b.passar({ 1: 0 }); ig([b.inimigo(1).valor.x, b.inimigo(1).memoria.pontos], [89, 1], "85 não é múltiplo de 3, e ela refaz")

## As regras do Abaixo de Zero: a baixa, os juros, quem nasceu devendo e os dois chefes.
func negativos() -> void:
	teste("Abaixo de Zero")
	var bicho := func(t: String, v := ""): return Bichos.TODOS[t].merged({ "tipo": t }).merged(Bichos.LOGICA.get(t, {})).merged({ "valor": v if v != "" else Bichos.TODOS[t].valor }, true)
	var tudo := { "sinais": ["+", "−", "×", "÷"], "tinta": 40, "tinta_max": 40, "semente": 3, "pode_igualar": true }
	var q := h("q", -4, { "vocacao": "baixa" })
	var espera := func(b: Batalha, uid: int): b.inimigo(uid).intencao = { "t": "esperar" }
	# a baixa: no fim da rodada, quem está a quatro ou menos do zero vai para casa, se o Menos Quatro estiver de pé
	var b := Batalha.new([q, h("a", 5)], [{ "valor": "-9" }, { "valor": "9" }, { "valor": "3" }], tudo)
	e(not b.leva_baixa(b.inimigo(1), b.inimigo(1).valor) and b.leva_baixa(b.inimigo(3), b.inimigo(3).valor), "só quem está perto do zero")
	b.agir({ "heroi": "a", "sinal": "+", "alvo": 1 }); e(b.leva_baixa(b.inimigo(1), b.inimigo(1).valor), "menos quatro ainda leva")
	b.passar(); ig([b.inimigo(1).saida, b.inimigo(2).vivo, b.inimigo(3).saida, b.conta.igualados, b.conta.zerados], ["baixa", true, "baixa", 2, 0], "baixa não zera ninguém")
	b = Batalha.new([h("a", 5)], [{ "valor": "-3" }], tudo); b.passar(); e(b.inimigo(1).vivo, "sem o Menos Quatro não tem baixa")
	b = Batalha.new([q.merged({ "vida": 0 }, true), h("a", 5)], [{ "valor": "-3" }], tudo); b.passar(); e(b.inimigo(1).vivo, "com ele caído também não")
	# os juros: toda dívida se afasta do zero, depois da baixa
	b = Batalha.new([q], [{ "valor": "-10" }, { "valor": "10" }, { "valor": "-4" }], tudo.merged({ "juros": 2 })); for i in 3: espera.call(b, i + 1)
	b.passar(); ig([b.inimigo(1).valor.x, b.inimigo(2).valor.x, b.inimigo(3).saida], [-12, 12, "baixa"], "juros")
	# quem nasceu devendo: no azul perde a vez, e não bebe tinta de ninguém
	b = Batalha.new([h("a", 13)], [bicho.call("cobrador")], tudo); var t0 := b.tinta
	b.passar({}); ig(b.tinta, mini(40, t0 + b.ganho), "nativo não bebe tinta")
	b.agir({ "heroi": "a", "sinal": "+", "alvo": 1 }); e(b.inimigo(1).perde_vez and b.inimigo(1).valor.x == 1, "no azul: crise")
	b = Batalha.new([h("a", 5)], [bicho.call("boleto")], tudo); b.passar(); b.passar(); ig([b.inimigo(1).valor.x, b.herois[0].vida], [-30, 30], "o boleto avisa duas rodadas")
	b.passar(); e(b.inimigo(1).valor.x == -60 and b.herois[0].vida < 30, "na terceira vence e tira segunda via")
	b = Batalha.new([h("a", 5)], [bicho.call("bolaNeve")], tudo); b.passar(); b.passar(); ig(b.inimigo(1).valor.x, -24, "a bola de neve dobra")
	b = Batalha.new([h("a", 5)], [bicho.call("avaliador")], tudo.merged({ "vestigios": { "7": 2, "3": 1 } })); b.passar()
	ig([b.vestigios["7"], b.conta.vestigios], [1, [N.de(7)]], "o avaliador penhora a peça que você mais tem e devolve no fim")
	b = Batalha.new([h("a", 5), h("t", 13)], [bicho.call("avesso")], tudo); b.passar(); b.passar(); ig(b.inimigo(1).valor.x, -13, "o avesso vira o contrário do maior")
	b = Batalha.new([h("a", 5)], [bicho.call("fiador"), bicho.call("devedor")], tudo); e(not b.prever({ "heroi": "a", "sinal": "+", "alvo": 2 }).ok, "devedor com fiador ninguém cobra")
	# a Conta: dividir parcela, zerar não zera, crédito vira dívida, e só a baixa resolve
	b = Batalha.new([q, h("a", 4), h("c", 12), h("t", 13)], [bicho.call("conta")], tudo)
	b.agir({ "heroi": "a", "sinal": "÷", "alvo": 1 }); ig(b.vivos().map(func(i): return i.valor.x), [-12, -12, -12, -12], "quatro parcelas")
	b.agir({ "heroi": "c", "sinal": "+", "alvo": 1 }); ig([b.inimigo(1).valor.x, b.inimigo(1).vivo], [-12, true], "a Conta não zera")
	b.agir({ "heroi": "t", "sinal": "+", "alvo": 2 }); ig(b.inimigo(2).valor.x, -1, "crédito vira dívida")
	for i in b.vivos(): espera.call(b, i.uid)
	b.passar(); ig([b.inimigo(2).saida, b.vivos().size(), b.conta.igualados], ["baixa", 3, 0], "parcela perdoada não conta como gente")
	b = Batalha.new([q, h("a", 3)], [bicho.call("conta", "-12"), { "valor": "50" }, { "valor": "50" }, { "valor": "50" }], tudo)
	b.agir({ "heroi": "a", "sinal": "÷", "alvo": 1 }); ig(b.inimigo(1).valor.x, -12, "sala cheia: o que não coube fica com ela")
	# a Menos Cem: ninguém encosta nela; cada dívida perdoada sai do livro, e no azul ela para
	b = Batalha.new([q, h("a", 20)], [bicho.call("menosCem"), bicho.call("caderneta")], tudo)
	e(not b.prever({ "heroi": "a", "sinal": "+", "alvo": 1 }).ok, "nela ninguém encosta")
	b.agir({ "heroi": "a", "sinal": "+", "alvo": 2 }); espera.call(b, 1); b.passar(); ig([b.inimigo(2).saida, b.inimigo(1).valor.x], ["baixa", -76], "perdoou 24")
	ig(b.inimigo(1).intencao.t, "chamar", "ela chama a próxima página"); b.passar(); ig([b.vivos().size(), b.inimigo(3).valor.x, b.inimigo(3).nome], [2, -36, "Dívida da Viúva"])
	b.inimigo(3).valor = N.de(40); b._conferir(b.inimigo(3), N.de(-36), []); ig(b.inimigo(3).valor.x, -1, "ninguém quita: sobra uma taxa")
	espera.call(b, 1); b.passar(); ig(b.inimigo(1).valor.x, -40, "perdoou 36"); b.passar(); ig(b.inimigo(4).valor.x, -44, "onze anos")
	b.inimigo(4).valor = N.de(-3); e(not b.leva_baixa(b.inimigo(4), b.inimigo(4).valor), "na própria dívida ele não dá baixa")
	b.inimigo(4).valor = N.de(-4); e(b.igualar(4).ok, "mas se reconhece nela"); ig([b.inimigo(1).valor.x, b.fim], [4, "vitoria"], "e ela fica no azul")

func levantar() -> void:
	teste("levantar")
	var b := Batalha.new([{ "id": "a", "nome": "A", "valor": "2", "vida": 0, "vida_max": 30 }, { "id": "b", "nome": "B", "valor": "5", "vida": 9, "vida_max": 30 }], [{ "nome": "X", "valor": "9" }], { "tinta": 3, "semente": 1 })
	e(b.levantar("b", "b").ok == false, "não se levanta quem está de pé")
	e(b.levantar("b", "a").ok, "levanta"); ig([b.tinta, b.heroi("a").vida, b.todos_agiram()], [1, 10, true])

func roteiros() -> void:
	teste("cenas")
	for x in Roteiro.erros: e(false, x)
	for nome in Roteiro.cenas:
		xingos = 0; _cena(Roteiro.cenas[nome], nome); e(xingos <= 2, "%s: %d falas com palavrão, o tom pede no máximo 2 (docs/TOM.md)" % [nome, xingos])
	Roteiro.ler("cena teste_x\n  se valor > 0 e !nada e (missao.nada = \"\" ou falso)\n    marca passou 3\n")
	var m := Mundo.new(Robo.new()); Roteiro.rodar("teste_x", m); ig(m.v("passou"), 3, "condição")
	Roteiro.cenas.erase("teste_x")

var xingos := 0
var _feio := RegEx.create_from_string("(?i)porra|caralh|merda|\\bputa|fod[aei]|\\bcu\\b|cacete|bosta|\\bcag")
func _tom(x: Dictionary) -> void:
	if _feio.search(x.texto) == null: return
	xingos += 1; e(x.quem != "", "%s: o narrador não xinga (docs/TOM.md)" % x.n)
func _cena(bloco: Array, nome: String) -> void:
	for x in bloco:
		match x.t:
			"se": for r in x.ramos: _cena(r[1], nome)
			"escolha", "rodizio":
				for o in x.opcoes: _cena(o.bloco, nome)
				if x.t == "escolha" and x.quem != "": _pessoa(x.quem, x.n)
			"fala":
				_tom(x)
				if x.quem != "": _pessoa(x.quem, x.n)
			"cena": e(Roteiro.cenas.has(x.a[0]), "%s chama a cena %s, que não existe" % [x.n, x.a[0]])
			"missao": e(Missoes.TODAS.has(x.a[0]) and (x.a[1] == "feita" or Missoes.TODAS[x.a[0]].passos.has(x.a[1])), "%s: missão %s" % [x.n, x.a])
			"item": e(Itens.TODOS.has(x.a[0]), "%s: item %s" % [x.n, x.a])
			"memoria": e(Memorias.TODAS.has(x.a[0]), "%s: memória %s" % [x.n, x.a])
			"entra", "sai": e(Gente.HEROIS.has(x.a[0]), "%s: herói %s" % [x.n, x.a])
			"luta": for i in x.a: e(Bichos.TODOS.has(i.get_slice("@", 0)), "%s: bicho %s" % [x.n, i])
			"musica": e(Maestro.existe(x.a[0]), "%s: música %s" % [x.n, x.a])
			"som": e(ResourceLoader.exists("res://som/e_%s.wav" % x.a[0]), "%s: som %s" % [x.n, x.a])
			"quadro": e(x.a[0] == "fim" or Quadros.TODOS.has(x.a[0]), "%s: quadro %s não está em arte/quadros.gd" % [x.n, x.a])
			"vai": e(Mapas.todos.has(x.a[0]), "%s: mapa %s" % [x.n, x.a]); _pouso(x.a[0], x.a[1], x.n)
## Quem chega num mapa tem de cair num lugar onde dá para pisar.
func _pouso(mapa: String, marca: String, n) -> void:
	if not Mapas.todos.has(mapa): return
	var m: Mundo = Robo.new().m; m.e.mapa = mapa; m.por(marca); m.montar()
	var c = m.coisa_em(m.aqui())
	e(m.livre(m.aqui()) or c != null and c.tipo == "portao", "%s: %s %s cai num lugar fechado (%s)" % [n, mapa, marca, c.linha if c != null else m.chao(m.aqui())])
func _pessoa(q: String, n: String) -> void:
	e(q == "eu" or Gente.PESSOAS.has(q) or Gente.HEROIS.values().any(func(x): return x.nome == q), "%s: quem é “%s”?" % [n, q])

func mapas() -> void:
	teste("mapas")
	for x in Mapas.erros: e(false, x)
	for id in Mapas.todos:
		var m: Dictionary = Mapas.todos[id]
		e(m.nome != "" and m.regiao != "" and m.musica != "", "%s sem nome, região ou música" % id)
		e(Maestro.existe(m.musica), "%s: música %s" % [id, m.musica])
		if m.entrar != "": e(Roteiro.cenas.has(m.entrar), "%s: cena %s" % [id, m.entrar])
		var tudo := "".join(m.grade)
		var larg: int = m.grade[0].length()
		for l in m.grade.size(): e(m.grade[l].length() == larg, "%s: linha %d da grade tem %d e a primeira %d" % [id, l + 1, m.grade[l].length(), larg])
		for s in tudo: if s.is_valid_int() or s.to_upper() != s.to_lower(): e(m.coisas.has(s), "%s: símbolo %s sem definição" % [id, s])
		for s in m.coisas: e(tudo.contains(s), "%s não aparece na grade" % m.coisas[s].linha)
		for x in m.coisas.values() + m.extras:
			for k in ["cena", "trancada", "fiado"]: if x.has(k): e(Roteiro.cenas.has(x[k]), "%s: cena %s não existe" % [x.linha, x[k]])
			if x.tipo == "porta": e(Mapas.todos.has(x.para[0]) and "".join(Mapas.todos[x.para[0]].grade).contains(x.para[1][0]), "%s: leva a %s" % [x.linha, x.para]); _pouso(x.para[0], x.para[1], x.linha)
			if x.tipo == "bicho": for i in x.luta: e(Bichos.TODOS.has(i.get_slice("@", 0)), "%s: bicho %s" % [x.linha, i])
			if x.tipo == "portao": Mundo.regra(x.regra)
			if x.tipo == "loja": for i in x.vende.split(","): e(Itens.TODOS.has(i) or i[0] == "v" and N.de(i.substr(1)) != N.de(0), "%s: item %s" % [x.linha, i])
			if x.has("memoria"): e(Memorias.TODAS.has(x.memoria), x.linha)
			if x.has("item"): e(Itens.TODOS.has(x.item), x.linha)
		_alcance(id)

## Com portões abertos e gente fora do caminho, tudo tem de ser alcançável a partir de alguma entrada.
func _alcance(id: String) -> void:
	var r := Robo.new(); var m := r.m
	m.e.mapa = id; m.montar()
	for x in m.coisas:
		x.erase("se")
		if x.tipo == "portao": m.e.bandeiras["portao:%s:%s" % [id, x.id]] = 1
	var ini = null
	for x in m.coisas: if ini == null and x.tipo in ["porta", "marca"] and x.get("visual", "-") != "": ini = x
	if ini == null: e(false, id + " sem entrada"); return
	for x in m.coisas:
		if x.tipo == "porta" and not x.has("trilha"): e([Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(d): return m.livre(Vector2i(x.x, x.y) + d) and m.chao(Vector2i(x.x, x.y) + d) != " "), "%s: %s tapada" % [id, x.linha])
	for lado in ["", ":c", ":b", ":e", ":d"]:
		m.por(ini.id + lado)
		if m.livre(m.aqui()) and (lado != "" or ini.tipo == "marca"): break
	for x in m.coisas:
		if x.tipo in ["casa", "marca"]: continue
		for o in m.coisas: o.sumiu = o != x and o.tipo in ["npc", "bicho"]
		# do outro lado do vidro quem precisa chegar é o reflexo
		var meu := m.aqui(); var la: bool = m.reflexo != null and x.x > m.mapa().grade[0].length() / 2
		if la: m.e.x = m.reflexo.x; m.e.y = m.reflexo.y
		if m.aqui() != Vector2i(x.x, x.y): e(m.caminho(Vector2i(x.x, x.y)) != null, "%s: %s inalcançável" % [id, x.linha])
		m.e.x = meu.x; m.e.y = meu.y
	if m.reflexo != null and m.mapa().chapas != "": m.por("s:c"); e(m.resolver_espelho() != null, id + ": o espelho não tem solução")

## Riscos no batente: crescer ao dormir, a fila, os dons e jogos salvos de antes.
func batente() -> void:
	teste("batente")
	var d := Estado.new().para_dados(); d.erase("riscos"); d.nivel = 7; d.grupo = ["voce", "cinco"]; d.vida = { "voce": 48, "cinco": 46 }; d.bandeiras = { "somou": 1, "unaVoz": 1 }
	var a := Estado.de_dados(JSON.parse_string(JSON.stringify(d)))
	ig([a.riscos_livres(), a.vida.voce], [6, a.vida_max("voce")], "jogo de antes recebe os riscos que faltam, e ninguém fica com mais vida do que cabe")
	var r := Robo.new(1, a); r.respostas = { "Quem encosta": 3 }; await Batente.noite(r.m)
	ig([a.riscos, a.riscos_livres()], [{ "voce": 1 }, 5], "“Dormir” guarda o resto para outra noite")
	r.respostas = { "Quem encosta": 2 }; await Batente.noite(r.m, "no poste")
	ig([a.riscos, a.riscos_livres()], [{ "voce": 3, "cinco": 3 }, 0], "a fila reparte por igual"); e(a.dom("voce") and a.dom("cinco") and not a.dom("meia"), "dons")
	ig(a.vida.voce, 16 + 4 + 21 + 15, "cresceu e acordou inteiro"); ig(r.diario.filter(func(x): return x.contains("[dom]")).size(), 2, "cada dom aparece uma vez")
	a.vida.cinco = 10; await r.m.batalhar(["resto@2"], {}); e(a.vida.cinco >= 10 + ceili(a.vida_max("cinco") * Batente.CANTA) - 6, "a viola devolve integridade")
	for id in Batente.DONS: e(Roteiro.cenas.has("dom_" + id) and Roteiro.cenas.has("medir_" + id), "faltam as falas de " + id)

## Manias: contam entre lutas, nascem já valendo, uma por luta, e só com alguém para reparar.
func manias() -> void:
	teste("manias")
	var op := { "pode_mania": true, "tinta": 5, "habitos": { "respiro": 7, "una": 7, "gole": 9, "dueto": 5, "ajuda": 2, "olho": 9, "mao": 9, "corte": 7 }, "pode_una": true, "vestigios": { "3": 1 } }
	var nova := func(mais := {}, hs := [h("voce", 2), h("cinco", 5), h("meia", "1/2")], ins := [40]) -> Batalha: return luta(hs, ins, op.merged(mais, true))
	var b: Batalha = nova.call(); var r := b.respirar("voce")
	ig([b.tinta, r.eventos[0].t, b.manias, b.habitos.respiro], [8, "mania", ["respiro"], 8], "a oitava vez já devolve 3"); ig(r.eventos[0].quem, "voce", "sem a voz da Una, fala você")
	b.agir({ "heroi": "cinco", "parceiro": "meia", "interno": "+", "sinal": "−", "alvo": 1 }); ig(b.manias, ["respiro"], "uma por luta")
	ig((nova.call({ "una_fala": true }) as Batalha).respirar("voce").eventos[0].quem, "una"); ig((nova.call({ "pode_mania": false }) as Batalha).respirar("voce").eventos.size(), 1, "antes da soma, não")
	b = nova.call(); b.agir({ "heroi": "voce", "una": true, "sinal": "−", "alvo": 1 }); ig([b.tinta, b.manias], [4, ["una"]], "a Una sai de graça")
	b = nova.call(); b.agir({ "heroi": "voce", "vestigio": "3", "sinal": "−", "alvo": 1 }); ig(b.vestigios["3"], 1, "meio gole volta"); b.agir({ "heroi": "cinco", "vestigio": "3", "sinal": "−", "alvo": 1 }); ig(b.vestigios["3"], 0, "só o primeiro")
	b = nova.call(); b.agir({ "heroi": "cinco", "parceiro": "voce", "interno": "+", "sinal": "−", "alvo": 1 }); ig(b.tinta, 4, "segunda voz")
	b = nova.call(); b.agir({ "heroi": "meia", "sinal": "÷", "alvo": 1 }); ig(b.tinta, 4, "atacado")
	b = nova.call({}, [h("voce", 2), h("cinco", 5).merged({ "vida": 0 }, true)]); b.levantar("voce", "cinco"); ig(b.heroi("cinco").vida, 15, "de pé com metade")
	b = nova.call({}, [h("voce", 2).merged({ "vida": 10 }, true)], [2, 9]); b.igualar(1); ig([b.heroi("voce").vida, b.tinta], [15, 6], "olho no olho")
	b = nova.call({}, [h("voce", 2)], [2, 9]); b.agir({ "heroi": "voce", "sinal": "−", "alvo": 1 }); ig([b.tinta, b.manias], [5, ["mao"]], "mão pesada")
	b = nova.call({ "habitos": { "escudo": 3 }, "semente": 2 }, [h("treze", 13).merged({ "guarda": true }, true), h("a", 2).merged({ "vida": 3 }, true)], [20]); b.inimigo(1).intencao = { "t": "atacar", "alvo": "treze", "guarda": "a" }; b.passar(); ig([b.manias, b.heroi("treze").vida], [["escudo"], 30 - ceili(Batalha.dano_de(20) * 2 / 3.0)], "costas largas")
	b = nova.call({ "habitos": { "baixa": 5 }, "tinta_max": 9 }, [h("menosQuatro", "-4").merged({ "vocacao": "baixa" }, true)], [3, 6, 40]); var t0 := b.tinta; b._fechar_rodada([]); ig([b.manias, b.vivos().size(), b.tinta - t0], [["baixa"], 2, 1], "carimbo próprio")
	b.baixa = Batalha.BAIXA + Batente.VISTA; b._fechar_rodada([]); ig([b.vivos().size(), b.tinta - t0], [1, 2], "vista grossa chega a seis")
	for id in Manias.TODAS: for f in Manias.TODAS[id].falas: e((f[0] == "una" or Gente.HEROIS.has(f[0])) and f[1].length() < 90, "fala da mania " + id)

## Fiado: a primeira vez é uma conversa, a dívida tem teto, cresce ao dormir e se paga sozinha com o que se ganha.
func fiado() -> void:
	teste("fiado")
	var d := Estado.new().para_dados(); d.erase("maior_divida"); d.virgulas = 10; d.nivel = 3; d.bandeiras = { "somou": 1, "mediu": 1 }
	var a := Estado.de_dados(JSON.parse_string(JSON.stringify(d))); var r := Robo.new(1, a); var m := r.m
	var loja := { "nome": "A", "fiado": "fiadoVinte" }; var outra := { "nome": "B", "fiado": "fiadoTroco" }; var dura := { "nome": "C" }
	e(not m.comprar(loja, "gorro") and a.virgulas == 10, "sem assinar, não leva")
	r.respostas = { "Assinar": 1 }; e(not await Fiado.oferecer(m, loja), "dá para recusar"); ig(Fiado.como(m, loja, 32), "oferece")
	r.respostas = { "Assinar": 0 }; e(await Fiado.oferecer(m, loja) and m.comprar(loja, "gorro"), "assinou e levou")
	ig([a.virgulas, a.itens.get("gorro"), m.v("devendo"), m.v("maiorDivida"), m.v("fiado")], [-22, 1, 22, 22, 1])
	ig([Fiado.como(m, loja, 32), Fiado.como(m, outra, 6), Fiado.como(m, dura, 6), m.comprar(dura, "pao")], ["cheia", "oferece", "nao", false], "a página acaba, e nem toda loja aceita")
	e(await Fiado.oferecer(m, outra) and m.comprar(outra, "pao"), "a mesma caderneta em outra loja"); ig(a.virgulas, -28)
	await Fiado.noite(m); ig(a.virgulas, -31); e(m.v("visto.fiadoNoite") > 0, "o papel dobrado"); await Fiado.noite(m); ig(a.virgulas, -35)
	a.bandeiras.noVermelho = 1; await Fiado.noite(m); ig(a.virgulas, -35, "no Vermelho não tem juros"); a.bandeiras.noVermelho = 0
	var teto := Fiado.teto(m); await m.comando("virgulas", ["40"], {}); await Fiado.fechar_conta(m, dura); ig(m.v("fiadoPago"), 0); await Fiado.fechar_conta(m, loja); ig([a.virgulas, m.v("fiadoPago"), Fiado.teto(m), m.v("maiorDivida")], [5, 1, teto + 10, 35], "pagou, página maior")
	await Fiado.fechar_conta(m, loja); ig(m.v("fiadoPago"), 1, "uma vez por conta")
	await m.comando("virgulas", ["-305"], {}); ig([a.virgulas, Fiado.como(m, loja, 6)], [-300, "cheia"], "a história passa do teto"); await Fiado.noite(m); ig(a.virgulas, -300, "e os juros param")
	r.respostas = {}; await m.cair(); ig(a.virgulas, -300, "cair não mexe no que se deve")

## Adereços: cada um é de uma pessoa, aparece no desenho, e o que faz vale para ela.
func vestir() -> void:
	teste("vestir")
	var d := Estado.new().para_dados(); d.erase("vestidos"); d.nivel = 5; d.grupo = ["voce", "cinco"]; d.itens = { "gorro": 1, "colete": 1, "alianca": 1, "novelo": 1, "pao": 2 }; d.bandeiras = { "somou": 1 }
	var a := Estado.de_dados(JSON.parse_string(JSON.stringify(d))); var r := Robo.new(1, a); var m := r.m
	ig(a.vestidos, { "gorro": "voce", "colete": "cinco", "alianca": "voce", "novelo": "cinco" }, "jogo de antes: cada coisa acha dono"); ig(a.vida_max("voce") - Estado.new().vida_max("voce"), 12 + 12 + 18)
	r.respostas = { "Com quem fica": 1 }; await m.comando("item", ["cachecol"], {}); ig(a.vestidos.get("cachecol"), "cinco"); ig(a.passivo("inicio"), 1); a.grupo = ["voce"]; ig(a.passivo("inicio"), 0, "na reserva não vale"); a.grupo = ["voce", "cinco"]
	Vestir.por(a, "gorro", "cinco"); var roupa: String = Vestir.heroi(a, "cinco").veste; e(not roupa.contains("chapeu ") and roupa.contains("violao") and roupa.contains("gorroOrelha"), "o gorro entra no lugar do chapéu: " + roupa); ig(Gente.HEROIS.cinco.veste, "chapeu violao")
	Vestir.por(a, "novelo", "voce"); e(not a.vestidos.has("alianca") and a.vida.voce <= a.vida_max("voce"), "duas coisas não cabem na mesma mão")
	r.respostas = { "Com quem fica": 2 }; await m.comando("item", ["compacto"], {}); e(not a.vestidos.has("compacto"), "dá para guardar no bolso")
	a.virgulas = 999; e(not m.comprar({ "nome": "A" }, "gorro") and m.comprar({ "nome": "A" }, "guardaChuva"), "de cada adereço só existe um")
	for id in Itens.TODOS:
		if not Vestir.e_adereco(id): continue
		var q: Dictionary = Vestir.de(id); e(q.lugar in ["cabeca", "rosto", "pescoco", "corpo", "mao", "costas"] and q.size() == 3, "adereço " + id); e(q.veste in ["espelhados", "colcha"] or Arte.veste(q.veste, "#000").size() == 2, "falta o desenho de " + q.veste)
	for q in Gente.HEROIS: if q != "una": e(Roteiro.cenas.has("vestir_" + q), "falta a fala de " + q)
	var hs := [h("a", 2).merged({ "gratis": true, "vida": 5, "firme": true }, true), h("b", 3).merged({ "abafa": true, "vida": 20 }, true)]
	var b := luta(hs, [40], { "tinta": 3 }); b.agir({ "heroi": "a", "sinal": "−", "alvo": 1 }); ig(b.tinta, 3, "a primeira conta sai de graça"); e(b.custo(b.heroi("a"), "−") > 0, "a segunda não")
	var ev := []; b.ferir(b.heroi("a"), 50, ev); ig([b.heroi("a").vida, ev.size()], [1, 1], "firme"); b.ferir(b.heroi("a"), 50, ev); ig(b.heroi("a").vida, 0, "uma vez só"); b.ferir(b.heroi("b"), 8, ev); ig(b.heroi("b").vida, 14, "a ombreira")
	var miras := { "a": 0, "b": 0 }
	for s in 200: miras[luta([h("a", 2).merged({ "disfarce": true }, true), h("b", 3)], [9], { "semente": s }).inimigo(1).intencao.alvo] += 1
	e(miras.a > 20 and miras.a < 80, "miram menos em quem usa os óculos: %s" % miras)

## A colcha: quem foi embora inteiro manda um retalho, uma vez por tipo de gente.
func colcha() -> void:
	teste("colcha")
	var a := Estado.new(); a.bandeiras = { "somou": 1 }; a.grupo = ["voce", "cinco"]; a.nivel = 4; var r := Robo.new(1, a); var m := r.m
	var b := luta([h("voce", 9)], [9, 9, 9]); var tipos := ["fiscalTres", "resto", "dado"]
	for i in 3: b.inimigos[i].tipo = tipos[i]
	b.igualar(1); b.inimigos[1].vivo = false; b.inimigos[1].saida = "igualado"; b.inimigos[2].vivo = false; b.inimigos[2].saida = "zerado"
	Colcha.anotar(a, b); Colcha.anotar(a, b); ig(a.poupados, ["fiscalTres"], "uma vez por tipo, sem resto e sem zerado")
	await Colcha.noite(m); ig([a.retalhos, a.itens.has("colcha")], [1, false]); await Colcha.noite(m); ig(a.retalhos, 1, "sem gente nova, sem pano")
	a.poupados.append_array(["dado", "relogio", "grude"]); r.respostas = { "Com quem fica": 1 }; await Colcha.noite(m); ig([a.retalhos, a.vestidos.get("colcha")], [3, "cinco"], "no terceiro vira colcha")
	var antes := a.vida_max("cinco"); await Colcha.noite(m); ig([a.retalhos, a.vida_max("cinco") - antes], [4, Colcha.VIDA], "cresce com gente nova"); e(Vestir.heroi(a, "cinco").veste.contains("colcha4"), "e aparece no desenho")
	for c in Roteiro.cenas: if c.begins_with("retalho_"): e(Bichos.TODOS.has(c.trim_prefix("retalho_")), "retalho de quem não existe: " + c)

## Duplas: a terceira vez dá conversa, uma por noite, e a primeira conta da dupla em cada luta não paga o conluio.
func duplas() -> void:
	teste("duplas")
	var a := Estado.new(); a.bandeiras = { "somou": 1 }; a.grupo = ["voce", "cinco", "meia"]; var r := Robo.new(1, a)
	var conta := { "heroi": "meia", "parceiro": "cinco", "interno": "+", "sinal": "−", "alvo": 1 }; var hs := func() -> Array: return [h("voce", 2), h("cinco", 5), h("meia", 3)]
	var b := luta(hs.call(), [90], { "habitos": { "dupla:cinco_meia": 2 } }); var cheio: int = b.prever(conta).custo; var x := b.agir(conta)
	ig(b.habitos["dupla:cinco_meia"], 3, "conta igual, não importa quem puxou"); e(x.eventos.all(func(v): return v.t != "dupla"), "sem nome ainda")
	a.habitos = b.habitos; a.habitos["dupla:cinco_treze"] = 9; await Duplas.noite(r.m); ig(Duplas.de(a), ["cinco_meia"], "quem não está no grupo espera"); await Duplas.noite(r.m); ig(Duplas.de(a).size(), 1)
	b = luta(hs.call(), [90], { "duplas": Duplas.de(a) }); ig(cheio - b.prever(conta).custo, b.custo(b.heroi("meia"), "+"), "a estreia sai sem o conluio"); ig(b.agir(conta).eventos[0].nome, "Cinco & Meia")
	for q in b.herois: q.agiu = false
	b.tinta = 9; ig(b.prever(conta).custo, cheio, "só a primeira")
	a = Estado.new(); a.bandeiras = { "somou": 1 }; r = Robo.new(1, a); e(not Noite.espera(r.m), "nada espera"); a.nivel = 2; e(Noite.espera(r.m), "um risco espera"); await Noite.passar(r.m); e(not Noite.espera(r.m), "e a cama se cala")
	a = Estado.new(); a.bandeiras = { "somou": 1, "dupla:cinco_meia": 1 }; a.grupo = ["voce", "cinco", "meia"]; a.habitos = { "dupla:cinco_meia": Duplas.ANTIGA, "dupla:voce_cinco": Duplas.VEZES }; r = Robo.new(1, a)
	ig(Duplas.prato(a, "meia"), 1.0); await Duplas.noite(r.m); ig(a.bandeiras.get("dupla:voce_cinco"), 1, "dupla sem nome passa na frente"); await Duplas.noite(r.m); ig(a.bandeiras["dupla:cinco_meia"], 2, "depois a segunda conversa"); ig(Duplas.vez(a), "", "e não há terceira")
	for id in a.grupo: a.vida[id] = 1
	Receitas.dividir(a, 12); ig([a.vida.voce, a.vida.cinco, a.vida.meia], [5, 6, 6], "quem divide o prato come mais"); a.grupo = ["voce", "meia"]; ig(Duplas.prato(a, "meia"), 1.0, "sozinha não divide")
	for p in Duplas.NOMES: e(Roteiro.cenas.has("dupla2_" + p) and Roteiro.cenas.has("dupla_" + p) and Array(p.split("_")).all(func(id): return Gente.HEROIS.has(id)), "dupla sem conversa: " + p)

## Cartas da Vó: manda-se dinheiro na caixa de correio, e na noite seguinte chega uma receita que vale para sempre.
func receitas() -> void:
	teste("receitas")
	var a := Estado.new(); a.bandeiras = { "somou": 1, "mediu": 1 }; a.virgulas = 20; var r := Robo.new(1, a); var m := r.m; r.respostas = { "para a Vó": 0 }
	await m.comando("vale", [], {}); ig([a.virgulas, m.v("vale")], [20, 0], "sem dinheiro, não manda")
	a.virgulas = 1000; r.respostas = { "para a Vó": 1 }; await m.comando("vale", [], {}); ig(a.virgulas, 1000, "dá para não mandar"); r.respostas = { "para a Vó": 0 }
	a.vigiar(30); ig(a.vigilancia, 30); await m.comando("vale", [], {}); await m.comando("vale", [], {}); ig([a.virgulas, m.v("vale"), m.v("receitas")], [970, 1, 0], "um envelope de cada vez")
	a.bandeiras.semCorreio = 1; await m.comando("vale", [], {}); e(not await Receitas.noite(m) and a.virgulas == 970, "sem correio, nada sai nem chega"); a.bandeiras.erase("semCorreio")
	e(await Receitas.noite(m) and Receitas.tem(a, "bolo") and not Receitas.tem(a, "caldo"), "chegou a primeira"); e(not await Receitas.noite(m), "sem vale, sem carta")
	a.vigiar(30); ig(a.vigilancia, 50, "um terço a menos"); a.vigiar(-20); ig(a.vigilancia, 30, "baixar é igual")
	for i in 5: await m.comando("vale", [], {}); await Receitas.noite(m)
	ig([a.virgulas, m.v("receitas"), a.itens.get("aventalVo")], [1000 - 860, 6, 1], "as seis"); await m.comando("vale", [], {}); ig(a.virgulas, 140, "não mande mais")
	ig([m.preco({}, 100), Receitas.cura(a, 28), m.v("cafe")], [80, 42, 0]); await Noite.passar(m); ig(m.v("cafe"), 1, "o café sai toda noite"); await m.batalhar(["resto@2"], {}); ig([m.v("cafe"), r.m.ultima.fartura], [0, 1.5], "o café é da primeira luta")
	a.virgulas = 100; await m.cair(); ig(a.virgulas, 100, "pão com recheio")
	for x in Receitas.TODAS: e(Roteiro.cenas.has("receita_" + x.id), "receita sem carta: " + x.id)
	for c in ["desparelha", "parelha", "baixa"]: e(Mapas.todos[c].extras.any(func(x): return x.get("cena", "") == "valeCaixa") or Mapas.todos[c].coisas.values().any(func(x): return x.get("cena", "") == "valeBaixa"), "cidade sem correio: " + c)

## Botões: cada noite no seu número de zerados, uma por vez; o vidro enche e dá tinta, e devolver esvazia.
func botoes() -> void:
	teste("botoes")
	var a := Estado.new(); a.bandeiras = { "somou": 1, "mediu": 1 }; var r := Robo.new(1, a); var m := r.m
	e(not await Botoes.noite(m), "ninguém zerado, nenhum botão"); a.zerados = 12
	for i in 3: e(await Botoes.noite(m), "noite %d" % i)
	e(not await Botoes.noite(m), "a quarta pede mais gente"); ig([a.itens.get("vidroBotoes"), a.vestidos.get("vidroBotoes"), a.passivo("inicio")], [1, "voce", 1], "o vidro")
	a.zerados = 40; ig(a.passivo("inicio"), 3); e(Vestir.heroi(a, "voce").veste.contains("botoes9"), "cheio no desenho"); a.bandeiras.botoesDevolvidos = 40; ig([a.passivo("inicio"), Botoes.cheio(a)], [0, 0], "devolveu")

## Reserva: quem ficou de fora traz alguma coisa de noite, e dormir duas vezes seguidas não rende.
func reserva() -> void:
	teste("reserva")
	var a := Estado.new(); a.bandeiras = { "somou": 1, "mediu": 1 }; a.reserva = ["cinco", "meia", "treze", "menosQuatro"]; a.vigilancia = 50; var r := Robo.new(1, a)
	await Reserva.noite(r.m); ig([a.virgulas > 0, a.vestigios.size(), a.vigilancia < 50], [true, 1, true], "cada um trouxe a sua parte")
	var tinha := a.virgulas; await Reserva.noite(r.m); ig(a.virgulas, tinha, "sem conta nova, sem bico"); a.contas += Reserva.CONTAS; await Reserva.noite(r.m); e(a.virgulas > tinha, "dia novo, bico novo")
	for id in Gente.HEROIS: if not id in ["voce", "una"]: e(Roteiro.cenas.has("bico_" + id), "sem bico: " + id)

## As noites: carta e dupla se revezam, e estreia não divide a noite com outra.
func noites() -> void:
	teste("noites")
	var a := Estado.new(); a.bandeiras = { "somou": 1, "mediu": 1, "mediuJunto": 1, "vale": 1 }; a.grupo = ["voce", "cinco", "meia"]; a.virgulas = 900; a.zerados = 1; a.poupados = ["dado", "relogio", "grude", "juros", "capanga"]
	a.habitos = { "dupla:voce_cinco": 3, "dupla:cinco_meia": 4 }; var r := Robo.new(1, a); var m := r.m; r.respostas = { "Com quem fica": 0 }
	await Noite.passar(m); ig([m.v("receitas"), Duplas.de(a).size(), a.retalhos, m.v("noitesDeBotao")], [0, 0, 2, 0], "o primeiro pano, e só")
	await Noite.passar(m); ig([m.v("receitas"), Duplas.de(a).size(), a.itens.has("colcha")], [1, 0, true], "a carta, e a colcha fica pronta")
	a.bandeiras.vale = 1; await Noite.passar(m); ig([m.v("receitas"), Duplas.de(a)], [1, ["cinco_meia"]], "agora a dupla"); await Noite.passar(m); ig([m.v("receitas"), Duplas.de(a).size()], [2, 1], "e a carta de novo")
	await Noite.passar(m); ig([Duplas.de(a).size(), m.v("noitesDeBotao")], [2, 0]); await Noite.passar(m); ig(m.v("noitesDeBotao"), 1, "e só então o botão")

func salvar() -> void:
	teste("salvar")
	var a := Estado.new(); a.guardar_vestigio(3, 2); a.missoes = { "una": "ponte" }; a.descanso = { "mapa": "vila", "x": 3 }; a.nivel = 4
	var b := Estado.de_dados(JSON.parse_string(JSON.stringify(a.para_dados())))
	ig(b.para_dados(), a.para_dados()); e(b.nivel is int and b.descanso.x is int, "inteiros voltam inteiros"); e(Estado.de_dados({ "a": 1 }) == null, "lixo recusado")
	var vaga := 1000 + OS.get_process_id() # uma por processo: várias partidas rodam ao mesmo tempo
	for x in ["", ".antes", ".novo"]: if FileAccess.file_exists(Estado.caminho(vaga) + x): DirAccess.remove_absolute(Estado.caminho(vaga) + x)
	ig(Estado.ler(vaga), {}, "vaga vazia"); a.virgulas = 10; e(a.salvar(vaga), "grava"); a.virgulas = 20; e(a.salvar(vaga), "grava por cima"); ig(Estado.carregar(vaga).virgulas, 20, "lê a última")
	var inteiro := FileAccess.get_file_as_string(Estado.caminho(vaga))
	for resto in [inteiro.left(inteiro.length() / 2), "", "null", "{}"]:
		var f := FileAccess.open(Estado.caminho(vaga), FileAccess.WRITE); f.store_string(resto); f.close()
		var volta := Estado.carregar(vaga); e(volta != null and volta.virgulas == 10, "arquivo cortado (%d letras): volta à gravação anterior" % resto.length())
	a.virgulas = 30; e(a.salvar(vaga), "grava por cima do estragado"); ig(Estado.carregar(vaga).virgulas, 30)
	DirAccess.remove_absolute(Estado.caminho(vaga)); ig(Estado.carregar(vaga).virgulas, 10, "a cópia boa não foi trocada pela estragada")
	for x in ["", ".antes", ".novo"]: if FileAccess.file_exists(Estado.caminho(vaga) + x): DirAccess.remove_absolute(Estado.caminho(vaga) + x)
	a.mapa = "fimPrologo"; a.bandeiras.venceuOito = 1; a.descanso = { "mapa": "fimPrologo" }
	var m := Mundo.new(Robo.new(), a); m.acertar(); m.montar()
	ig([a.mapa, a.descanso.mapa], ["estrada", "estrada"], "jogo salvo na 0.1.0 continua na estrada"); e(m.livre(m.aqui()), "e num lugar livre")

## "rapido" joga só com a semente 1; "semente=7" joga só com a 7 (para rodar várias ao mesmo tempo).
func _sementes() -> Array:
	for a in OS.get_cmdline_user_args():
		if a == "rapido": return [1]
		if a.begins_with("semente="): return [int(a.trim_prefix("semente="))]
	return [1, 7, 42]
func historia() -> void:
	for semente in _sementes():
		teste("prólogo, semente %d" % semente)
		var r := Robo.new(semente)
		await Percurso.prologo(r)
		for f in r.falhas: e(false, f)
		ig(r.m.e.valor, "2"); ig(r.m.e.mapa, "estrada", "chegou à estrada"); ig([r.m.e.missoes.get("fila"), r.m.e.missoes.get("cartazes")], ["feita", "feita"], "missões")
		ig(r.m.e.memorias.size(), 3, "memórias")
		ig([r.m.v("afanou.VóNove"), r.m.e.itens.get("cachimbo", 0), r.m.v("afanou.FiscalOito"), r.m.v("devolvidos"), r.m.v("afanados")], [2, 0, 1, 1, 1], "a mão esquerda: devolveu o cachimbo e afanou o fiscal pelas costas")
		for l in r.lutas: e(l.fim == "vitoria", str(l))
		teste("Desparelha, semente %d" % semente)
		r.lutas = []
		for t in ["desparelha", "porao", "torre"]: await Percurso.trecho(r, t)
		for f in r.falhas: e(false, f)
		ig(r.m.e.mapa, "estradaPares", "saiu pelo sul"); e(bool(r.m.v("derivou")) and "cinco" in r.m.e.grupo, "ato completo"); ig(r.m.e.memorias.size(), 6, "memórias")
		for q in ["quarenta", "meia", "racha"]: ig(r.m.e.missoes.get(q), "feita", "missão " + q)
		ig([r.m.v("violaSolta"), r.m.v("visto.violaEstreia"), r.m.v("violas")], [1, 1, 1], "a viola do Cinco: estreou na praça e tocou de novo com um estalo"); e(r.m.v("chapeu") > 0, "e a praça pôs vírgula no chapéu")
		ig([r.m.v("pesou:fundoFalso:K"), r.m.v("pesou:fundoFalso2:L"), r.m.v("somasDeCaixote"), r.m.v("pegou:fundoFalso3:x"), r.m.v("visto.caixoteSoma")], [1, 1, 3, 1, 1], "os caixotes do Vinte: três somas, duas balanças e a lata do terceiro fundo")
		ig([r.m.v("paresOuImpares"), r.m.v("parimpar.trintaNove.saldo")], [1, 4], "par ou ímpar no Sobrante: um dedo contra três, quatro, par")
		for l in r.lutas: e(l.fim == "vitoria", str(l))
		teste("Parelha, semente %d" % semente)
		r.lutas = []
		for t in ["parelha", "avulsos", "palacio"]: await Percurso.trecho(r, t)
		for f in r.falhas: e(false, f)
		ig(r.m.e.mapa, "crivoEstrada", "saiu para o Crivo"); ig(r.m.e.grupo, ["voce", "cinco", "meia"], "grupo"); ig([r.m.e.itens.get("limiteBaixo"), r.m.e.itens.get("limiteCima")], [1, 1], "os dois limites"); ig(r.m.e.memorias.size(), 9, "memórias")
		for q in ["alma", "porta", "naoachado"]: ig(r.m.e.missoes.get(q), "feita", "missão " + q)
		ig([r.m.v("jeito:avulsos1:F"), r.m.v("jeito:avulsos1:E"), r.m.v("jeitos.meia")], [1, 1, 2], "a Meia: a fresta da chegada e a que você achou")
		for l in r.lutas: e(l.fim == "vitoria", str(l))
		teste("O Crivo, semente %d" % semente)
		r.lutas = []
		for t in ["baixa", "cidade", "patio", "agulha"]: await Percurso.trecho(r, t)
		for f in r.falhas: e(false, f)
		ig(r.m.e.mapa, "patioVazio", "chegou ao fim do ato"); ig(r.m.e.missoes.get("una"), "menos", "próximo: o Menos"); ig(r.m.e.grupo, ["voce", "cinco", "meia", "treze"], "grupo de quatro"); ig(r.m.e.itens.get("dentro"), 1, "a peça de dentro"); ig(r.m.e.memorias.size(), 12, "memórias")
		for q in ["cartas", "boaIdeia", "tempo", "quinteto"]: ig(r.m.e.missoes.get(q), "feita", "missão " + q)
		ig([r.m.v("pesou:camaraFria:K"), r.m.v("pegou:camaraFria2:x"), r.m.v("parimpar.quarentaQuatro.saldo")], [1, 1, 3], "Bar 51: o caixote de 13 na balança dos primos, a lata do fundo, e um dedo contra dois no par ou ímpar")
		for l in r.lutas: e(l.fim == "vitoria", str(l))
		print("  nível %d, %d vírgulas, lutas: %s" % [r.m.e.nivel, r.m.e.virgulas, " | ".join(r.lutas.map(func(l): return "%s %dr %s" % [l.nome, l.rodadas, l.vida]))])
		if semente == 1 and "diario" in OS.get_cmdline_user_args(): print("\n".join(r.diario))

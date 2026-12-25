class_name Roteiro
extends RefCounted
## Lê e executa as cenas escritas em dados/cenas/*.txt. A linguagem está explicada em docs/ROTEIRO.md.

const COMANDOS := {
	"vale": 0,
	"marca": 1, "missao": 2, "vestigio": 1, "item": 1, "virgulas": 1, "aprende": 1, "entra": 1, "sai": 1, "valor": 1,
	"viola": 0, "jeito": 1, # mecânicas (nucleo/viola.gd, nucleo/jeito.gd)
	"luta": 1, "efeito": 1, "memoria": 1, "vai": 2, "cena": 1, "espera": 1, "olha": 2, "anda": 2, "musica": 1, "som": 1,
	"abre": 1, "fim": 0, "vigia": 1, "cura": 0, "salva": 0, "podeigualar": 0, "podeconluio": 0, "mesa": 0, "xp": 1, "camera": 2, "danca": 1, "corrida": 1, "espelho": 0, "quadro": 1, "risca": 1, "batente": 0, "descansa": 1, "frente": 1,
}
static var cenas := {}
static var erros: Array[String] = []

static func carregar(pasta := "res://dados/cenas") -> void:
	cenas = {}; erros = []
	for arq in DirAccess.get_files_at(pasta):
		if arq.ends_with(".txt"): ler(FileAccess.get_file_as_string(pasta + "/" + arq), arq)

static func ler(texto: String, origem := "texto") -> void:
	var linhas := []
	var n := 0
	for bruta in texto.split("\n"):
		n += 1
		var l := bruta.strip_edges(false, true).replace("\t", "  ")
		var s := l.strip_edges()
		if s == "" or s.begins_with("#"): continue
		linhas.append({ "r": l.length() - l.strip_edges(true, false).length(), "s": s, "n": "%s:%d" % [origem, n] })
	var i := 0
	while i < linhas.size():
		var l: Dictionary = linhas[i]
		if l.r != 0 or not l.s.begins_with("cena "):
			erros.append("%s: esperava “cena nome” sem recuo, veio “%s”" % [l.n, l.s]); i += 1; continue
		var nome: String = l.s.substr(5).strip_edges()
		if cenas.has(nome): erros.append("%s: a cena %s já existe" % [l.n, nome])
		var r := _bloco(linhas, i + 1, 0)
		cenas[nome] = r[0]; i = r[1]

static func _bloco(ls: Array, i: int, pai: int) -> Array:
	var out := []
	if i >= ls.size() or ls[i].r <= pai: return [out, i]
	var rec: int = ls[i].r
	while i < ls.size() and ls[i].r >= rec:
		var l: Dictionary = ls[i]
		if l.r > rec:
			erros.append("%s: recuo a mais em “%s”" % [l.n, l.s]); i += 1; continue
		var s: String = l.s
		var p := s.get_slice(" ", 0)
		if p == "se" or p == "senao":
			var cond := s.substr(3) if p == "se" else s.substr(6).strip_edges().trim_prefix("se ")
			var r := _bloco(ls, i + 1, rec)
			i = r[1]
			if cond != "": _checar(cond, l.n)
			if p == "se": out.append({ "t": "se", "ramos": [[cond, r[0]]], "n": l.n })
			elif out.is_empty() or out[-1].t != "se": erros.append("%s: senao sem se" % l.n)
			else: out[-1].ramos.append([cond, r[0]])
		elif p in ["escolha", "rodizio"]:
			var no := { "t": p, "opcoes": [], "n": l.n, "quem": "", "texto": "" }
			if p == "escolha":
				var q := s.substr(8).strip_edges()
				var f := { "quem": "", "texto": q.substr(1).strip_edges() } if q.begins_with(":") else _fala(q)
				if f.is_empty(): erros.append("%s: escreva “escolha Nome: pergunta”" % l.n)
				else: no.merge(f, true)
			i += 1
			while i < ls.size() and ls[i].r > rec and ls[i].s.begins_with("-"):
				var o: String = ls[i].s.substr(1).strip_edges()
				var cond := ""
				if o.begins_with("[se "):
					cond = o.get_slice("]", 0).substr(4); o = o.substr(o.find("]") + 1).strip_edges()
					_checar(cond, ls[i].n)
				var r := _bloco(ls, i + 1, ls[i].r)
				no.opcoes.append({ "texto": o, "se": cond, "bloco": r[0] })
				i = r[1]
			if no.opcoes.is_empty(): erros.append("%s: %s sem opções" % [l.n, p])
			out.append(no)
		elif s.begins_with(">"):
			out.append({ "t": "fala", "quem": "", "texto": s.substr(1).strip_edges(), "n": l.n }); i += 1
		elif COMANDOS.has(p):
			var a := partes(s.substr(p.length()))
			if a.pos.size() < COMANDOS[p]: erros.append("%s: %s precisa de %d informação(ões)" % [l.n, p, COMANDOS[p]])
			out.append({ "t": p, "a": a.pos, "op": a.op, "n": l.n }); i += 1
		else:
			var f := _fala(s)
			if f.is_empty(): erros.append("%s: não entendi “%s”" % [l.n, s])
			else: out.append({ "t": "fala", "quem": f.quem, "texto": f.texto, "n": l.n })
			i += 1
	return [out, i]

static func _fala(s: String) -> Dictionary:
	var k := s.find(":")
	if k < 1 or k > 32: return {}
	return { "quem": s.substr(0, k).strip_edges(), "texto": s.substr(k + 1).strip_edges() }

## Divide "a b "com espaço" chave=valor chave="valor longo"" em posições e opções.
static func partes(s: String) -> Dictionary:
	var pos := []; var op := {}
	var re := RegEx.create_from_string('([\\w.]+)="([^"]*)"|([\\w.]+)=(\\S+)|"([^"]*)"|(\\S+)')
	for m in re.search_all(s):
		if m.get_start(1) >= 0: op[m.get_string(1)] = m.get_string(2)
		elif m.get_start(3) >= 0: op[m.get_string(3)] = m.get_string(4)
		elif m.get_start(5) >= 0: pos.append(m.get_string(5))
		else: pos.append(m.get_string(6))
	return { "pos": pos, "op": op }

# ---------- condições ----------
static var _exp := {}
static func _compilar(cond: String) -> Expression:
	if _exp.has(cond): return _exp[cond]
	var saida := ""
	var re := RegEx.create_from_string("\"[^\"]*\"|'[^']*'|[A-Za-zÀ-ú_][\\wÀ-ú.:]*|\\d+(\\.\\d+)?|[<>!=]=|[<>=!()+*/-]|\\s+")
	for m in re.search_all(cond):
		var t := m.get_string()
		var c := t[0]
		if c == "'": saida += "\"%s\"" % t.trim_prefix("'").trim_suffix("'")
		elif c == "\"" or c.strip_edges() == "" or c.is_valid_int(): saida += t
		elif t == "e": saida += "and"
		elif t == "ou": saida += "or"
		elif t == "nao" or t == "!": saida += "not "
		elif t == "=": saida += "=="
		elif c.to_upper() != c.to_lower() or c == "_": saida += "v(\"%s\")" % t
		else: saida += t
	var e := Expression.new()
	if e.parse(saida) != OK: e = null
	_exp[cond] = e
	return e
static func _checar(cond: String, n: String) -> void:
	if _compilar(cond) == null: erros.append("%s: condição estranha “%s”" % [n, cond])
static func vale(cond: String, m: Mundo) -> bool:
	if cond == "": return true
	var e := _compilar(cond)
	if e == null: return false
	var r = e.execute([], m, false)
	if e.has_execute_failed(): push_error("condição falhou: " + cond); return false
	return true if r else false

# ---------- execução ----------
## Devolve "fim" se a cena pediu para parar.
static func rodar(nome: String, m: Mundo) -> void:
	if not cenas.has(nome): push_error("cena desconhecida: " + nome); return
	await _executar(cenas[nome], m, nome)
	m.e.bandeiras["visto." + nome] = m.e.bandeiras.get("visto." + nome, 0) + 1

static func _executar(bloco: Array, m: Mundo, cena: String) -> String:
	for passo in bloco.size():
		var c: Dictionary = bloco[passo]
		if m.abortou: return "fim"
		Quadros.adiante(bloco, passo) # ilustração que vem logo depois começa a carregar agora
		var r := ""
		match c.t:
			"fala": await m.falar(c.quem, c.texto)
			"se":
				for ramo in c.ramos:
					if vale(ramo[0], m):
						r = await _executar(ramo[1], m, cena); break
			"escolha":
				var ops: Array = c.opcoes.filter(func(o): return vale(o.se, m))
				var i: int = await m.escolher(c.quem, c.texto, ops.map(func(o): return o.texto))
				r = await _executar(ops[i].bloco, m, cena)
			"rodizio":
				var ops: Array = c.opcoes.filter(func(o): return vale(o.se, m))
				var k: String = "rodizio." + c.n
				var q: int = m.e.bandeiras.get(k, 0)
				m.e.bandeiras[k] = q + 1
				var o: Dictionary = ops[q % ops.size()]
				if o.texto != "":
					var f := {} if o.texto.begins_with(">") else _fala(o.texto)
					await m.falar(f.get("quem", ""), f.get("texto", o.texto.trim_prefix(">").strip_edges()))
				r = await _executar(o.bloco, m, cena)
			"fim": return "fim"
			_: await m.comando(c.t, c.a.map(func(x): return m.preencher(x) if x is String and x.contains("{") else x), c.op)
		if r == "fim" or m.abortou: return "fim"
	return ""

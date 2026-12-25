class_name Mapas
extends RefCounted
## Lê os mapas de dados/mapas/*.txt. O formato está explicado em docs/ROTEIRO.md.

const TIPOS := ["npc", "placa", "item", "mesa", "cama", "cartaz", "portao", "objeto", "loja", "porta", "gatilho", "bicho", "casa", "marca", "goteira", "reflexo", "chapa"]
static var todos := {}
static var erros: Array[String] = []
static var emendas: Array = [] ## o que os blocos “em mapa” pedem; só entra depois de todos os mapas lidos

static func carregar(pasta := "res://dados/mapas") -> void:
	todos = {}; erros = []; emendas = []
	for arq in DirAccess.get_files_at(pasta):
		if arq.ends_with(".txt"): ler(FileAccess.get_file_as_string(pasta + "/" + arq), arq)
	emendar()

static func ler(texto: String, origem := "texto") -> void:
	var m := {}
	var fase := ""
	var alvo := ""
	var n := 0
	for l in texto.split("\n"):
		n += 1
		l = l.trim_suffix("\r")
		if fase == "grade":
			if l.strip_edges() == "coisas": fase = "coisas"
			else: m.grade.append(l)
			continue
		var s := l.strip_edges()
		if s == "" or s.begins_with("//"): continue
		var p := s.get_slice(" ", 0)
		var resto := s.substr(p.length()).strip_edges()
		if p == "mapa" and resto != "" and not (fase == "coisas" and resto.get_slice(" ", 0) in TIPOS):
			m = { "id": resto, "nome": "", "regiao": "", "musica": "", "base": ".", "dentro": false, "entrar": "", "abrigo": false, "tapete": "", "chapas": "", "noite": "", "vidro": "", "patio": "", "crivo": "", "clima": "", "juros": "", "passo": "", "patioFim": "", "refugio": "s:c", "segura": "", "mudo": false, "clarao": false, "lotes": "", "grade": [], "coisas": {}, "extras": [], "origem": origem }
			if todos.has(resto): erros.append("%s:%d: o mapa %s já existe" % [origem, n, resto])
			todos[resto] = m; fase = "cabeca"
		elif p == "em" and resto != "" and not resto.contains(" "): alvo = resto; fase = "em"
		elif fase == "em":
			var a := Roteiro.partes(resto); var c: Dictionary = a.op; c.linha = "%s:%d" % [origem, n]
			if p.begins_with("+"): # +nome x y tipo …: uma coisa a mais, sem mexer na grade
				if a.pos.size() < 3 or not a.pos[0].is_valid_int() or not a.pos[1].is_valid_int() or not a.pos[2] in TIPOS or a.pos[2] in ["casa", "reflexo", "chapa"]:
					erros.append("%s:%d: escreva “+nome x y tipo …”, veio “%s”" % [origem, n, s]); continue
				c.x = int(a.pos[0]); c.y = int(a.pos[1]); c.tipo = a.pos[2]; c.pos = a.pos.slice(3); c.id = p
				_completar(c)
				emendas.append({ "mapa": alvo, "nova": c })
			elif p.length() == 1 and a.pos.is_empty() and c.size() > 1: emendas.append({ "mapa": alvo, "id": p, "troca": c }) # símbolo chave=valor: troca um detalhe de quem já está lá
			else: erros.append("%s:%d: não entendi “%s”" % [origem, n, s])
		elif fase == "cabeca":
			if p == "grade": fase = "grade"
			elif p in ["dentro", "abrigo", "mudo", "clarao"]: m[p] = true
			elif m.has(p): m[p] = resto
			else: erros.append("%s:%d: não entendi “%s”" % [origem, n, s])
		elif fase == "coisas":
			var a := Roteiro.partes(resto)
			if p.length() != 1 or a.pos.is_empty() or not a.pos[0] in TIPOS:
				erros.append("%s:%d: não entendi “%s”" % [origem, n, s]); continue
			var c: Dictionary = a.op
			c.tipo = a.pos.pop_front(); c.pos = a.pos; c.linha = "%s:%d" % [origem, n]
			_completar(c)
			m.coisas[p] = c
		else: erros.append("%s:%d: linha fora de um mapa: “%s”" % [origem, n, s])

## Aplica os blocos “em mapa”: gente e coisas a mais, e detalhes trocados, sem tocar no arquivo do mapa.
static func emendar() -> void:
	var nomes := {}
	for e in emendas:
		var l: String = e.get("nova", e.get("troca", {})).linha
		if not todos.has(e.mapa): erros.append("%s: “em %s”, e esse mapa não existe" % [l, e.mapa]); continue
		var m: Dictionary = todos[e.mapa]
		if e.has("troca"):
			if not m.coisas.has(e.id): erros.append("%s: %s não tem o símbolo %s" % [l, e.mapa, e.id]); continue
			var t: Dictionary = e.troca.duplicate(); t.erase("linha")
			m.coisas[e.id].merge(t, true)
			continue
		var c: Dictionary = e.nova
		if nomes.has([e.mapa, c.id]): erros.append("%s: %s já tem %s" % [l, e.mapa, c.id]); continue
		nomes[[e.mapa, c.id]] = 1
		var g: Array = m.grade
		if c.y < 0 or c.y >= g.size() or c.x < 0 or c.x >= g[c.y].length(): erros.append("%s: %s fica fora de %s" % [l, c.id, e.mapa]); continue
		var s: String = g[c.y][c.x]
		if m.coisas.has(s) or m.extras.any(func(o): return o.x == c.x and o.y == c.y): erros.append("%s: a casa %d %d de %s já tem coisa" % [l, c.x, c.y, e.mapa]); continue
		m.extras.append(c)
		if str(c.get("chao", "")).length() == 1: g[c.y] = g[c.y].substr(0, c.x) + c.chao + g[c.y].substr(c.x + 1) # a coisa nova traz o próprio chão: abre passagem na beira do mapa
	emendas = []

static func _completar(c: Dictionary) -> void:
	var p: Array = c.pos
	match c.tipo:
		"porta":
			if p.size() < 2: erros.append(c.linha + ": porta precisa de mapa e marca"); return
			c.para = [p[0], p[1]]; c.visual = p[2] if p.size() > 2 else ""
		"casa":
			var t: PackedStringArray = p[0].split("x")
			c.w = int(t[0]); c.h = int(t[1]); c.cor = p[1] if p.size() > 1 else "cor1"
		"npc", "loja":
			for h in Gente.HEROIS: if p.size() and Gente.HEROIS[h].nome == p[0]: c.nome = p[0]; c.merge(Gente.HEROIS[h]); return
			if p.is_empty() or not Gente.PESSOAS.has(p[0]): erros.append("%s: pessoa desconhecida %s (veja dados/gente.gd)" % [c.linha, p]); return
			c.nome = p[0]
			c.merge(Gente.PESSOAS[p[0]])
		"bicho": c.luta = p.duplicate()
		"portao": c.regra = p[0] if p.size() else "par"
		"goteira": c.valor = p[0] if p.size() else "1"; c.visual = "goteira"
		"objeto", "placa", "item", "cama", "mesa": c.visual = p[0] if p.size() else c.tipo

class_name Mapas
extends RefCounted
## Lê os mapas de dados/mapas/*.txt. O formato está explicado em docs/ROTEIRO.md.

const TIPOS := ["npc", "placa", "item", "mesa", "cama", "cartaz", "portao", "objeto", "loja", "porta", "gatilho", "bicho", "casa", "marca", "goteira", "reflexo", "chapa"]
static var todos := {}
static var erros: Array[String] = []

static func carregar(pasta := "res://dados/mapas") -> void:
	todos = {}; erros = []
	for arq in DirAccess.get_files_at(pasta):
		if arq.ends_with(".txt"): ler(FileAccess.get_file_as_string(pasta + "/" + arq), arq)

static func ler(texto: String, origem := "texto") -> void:
	var m := {}
	var fase := ""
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
			m = { "id": resto, "nome": "", "regiao": "", "musica": "", "base": ".", "dentro": false, "entrar": "", "abrigo": false, "tapete": "", "chapas": "", "noite": "", "vidro": "", "patio": "", "crivo": "", "juros": "", "passo": "", "patioFim": "", "refugio": "s:c", "segura": "", "mudo": false, "clarao": false, "lotes": "", "grade": [], "coisas": {}, "origem": origem }
			if todos.has(resto): erros.append("%s:%d: o mapa %s já existe" % [origem, n, resto])
			todos[resto] = m; fase = "cabeca"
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

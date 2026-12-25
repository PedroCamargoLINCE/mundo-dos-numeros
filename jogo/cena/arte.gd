class_name Arte
## Fábrica de desenhos: monta SVG em texto, transforma em textura e guarda. Nada de imagem pronta.

const ESC := 2.0 ## nitidez: pixels de textura por unidade
static var _tex := {}

static func svg(chave: String, corpo: String, caixa: Rect2, esc := ESC, justo := false) -> Texture2D:
	if _tex.has(chave): return _tex[chave]
	var c := _pintado(corpo, caixa) if justo else caixa
	var t: Texture2D = ImageTexture.create_from_image(_imagem(chave, corpo, c, esc))
	if c != caixa: # por fora continua do tamanho da caixa, mas só a parte pintada ocupa memória
		var a := AtlasTexture.new(); a.atlas = t; a.region = Rect2(Vector2.ZERO, t.get_size())
		a.margin = Rect2((c.position - caixa.position) * esc, caixa.size * esc - t.get_size()); t = a
	_tex[chave] = t
	return t
static func _imagem(chave: String, corpo: String, caixa: Rect2, esc: float) -> Image:
	var s := '<svg xmlns="http://www.w3.org/2000/svg" width="%f" height="%f" viewBox="%f %f %f %f"><g fill="none" stroke-linecap="round" stroke-linejoin="round">%s</g></svg>' % [caixa.size.x, caixa.size.y, caixa.position.x, caixa.position.y, caixa.size.x, caixa.size.y, corpo]
	var im := Image.new()
	if im.load_svg_from_string(s, esc) != OK: push_error("SVG ruim: " + chave)
	return im
## Em que parte da caixa há tinta: olha num desenho pequeno e deixa uma folga. Anda de unidade em unidade, para os pixels caírem no mesmo lugar.
static func _pintado(corpo: String, caixa: Rect2) -> Rect2:
	var u := Rect2(_imagem("", corpo, caixa, 0.5).get_used_rect())
	if not u.has_area(): return caixa
	return Rect2(caixa.position + u.position * 2, u.size * 2).grow(3).intersection(caixa)

# ---------- pedaços de SVG ----------
static func li(d: String, cor: String, w: float, extra := "") -> String: return '<path d="%s" stroke="%s" stroke-width="%s" %s/>' % [d, cor, w, extra]
static func fo(d: String, cor: String, tinta := "", w := 4.0) -> String: return '<path d="%s" fill="%s"%s/>' % [d, cor, ' stroke="%s" stroke-width="%s"' % [tinta, w] if tinta != "" else ""]
static func ci(x: float, y: float, r: float, cor: String, tinta := "", w := 4.0) -> String: return '<circle cx="%s" cy="%s" r="%s" fill="%s"%s/>' % [x, y, r, cor, ' stroke="%s" stroke-width="%s"' % [tinta, w] if tinta != "" else ""]
static func el(x: float, y: float, a: float, b: float, cor: String, tinta := "", w := 4.0) -> String: return '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s"%s/>' % [x, y, a, b, cor, ' stroke="%s" stroke-width="%s"' % [tinta, w] if tinta != "" else ""]
static func re(x: float, y: float, w: float, h: float, r: float, cor: String, tinta := "", tw := 4.0) -> String: return '<rect x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s"%s/>' % [x, y, w, h, r, cor, ' stroke="%s" stroke-width="%s"' % [tinta, tw] if tinta != "" else ""]
static func g(t: String, corpo: String) -> String: return '<g transform="%s">%s</g>' % [t, corpo]
static func op(o: float, corpo: String) -> String: return '<g opacity="%s">%s</g>' % [o, corpo]
## Tinta fora de registro: a cor sai um pouco deslocada do contorno, como numa impressão barata.
static func fora(d: String, cor: String, tinta: String, w := 4.0, dx := 3.0, dy := 3.0) -> String: return g("translate(%s %s)" % [dx, dy], fo(d, cor)) + li(d, tinta, w)

# ---------- algarismos ----------
## símbolo: [traço numa caixa de 100 de altura, largura, olho [x, y, afastamento]]
const GLIFOS := {
	"0": ["M30 8 C4 8 4 92 30 92 C56 92 56 8 30 8 Z", 60, [30, 14, 9]],
	"1": ["M14 30 L32 10 L32 90", 46, [31, 22, 8]],
	"2": ["M10 30 C10 4 50 2 50 30 C50 52 18 66 12 90 L52 90", 60, [31, 15, 9]],
	"3": ["M10 16 C24 0 52 8 48 28 C46 42 32 47 26 47 C44 46 56 58 51 74 C46 95 18 96 8 80", 58, [31, 14, 9]],
	"4": ["M42 92 L42 10 L8 64 L58 64", 62, [40, 24, 8]],
	"5": ["M48 10 L18 10 L14 46 C30 34 54 42 52 66 C50 96 18 98 8 80", 60, [32, 13, 9]],
	"6": ["M44 10 C18 22 8 48 10 68 C12 98 52 98 52 68 C52 42 18 42 11 64", 60, [31, 50, 10]],
	"7": ["M8 10 L52 10 L26 92 M20 52 L46 52", 58, [31, 13, 10]],
	"8": ["M31 47 C4 40 8 8 31 8 C54 8 58 40 31 47 C2 56 4 92 31 92 C58 92 60 56 31 47 Z", 62, [31, 15, 9]],
	"9": ["M16 90 C42 78 52 52 50 32 C48 2 8 2 8 32 C8 58 42 58 49 36", 60, [30, 14, 10]],
	"-": ["M8 52 L38 52", 46, []],
	"√": ["M4 58 L14 52 L28 92 L44 4", 46, []],
	"π": ["M8 26 C14 14 20 14 56 14 M22 16 L18 90 M42 16 C40 70 42 90 56 88", 64, [32, 16, 10]],
	"e": ["M12 56 L50 56 C52 24 12 22 10 58 C10 94 40 96 50 80", 60, [30, 40, 9]],
	"i": ["M30 40 L30 90 M30 12 L30 14", 44, [30, 48, 8]],
	"∞": ["M62 50 C44 14 8 18 8 50 C8 82 44 86 62 50 C80 14 116 18 116 50 C116 82 80 86 62 50 Z", 124, [62, 46, 14]],
	"?": ["M12 30 C12 4 52 4 50 30 C48 48 30 48 30 66 M30 88 L30 90", 60, [31, 16, 9]],
}
## Onde saem as pernas de cada algarismo: [centro, afastamento].
const PES := { "0": [30, 11], "1": [32, 7], "2": [32, 13], "3": [28, 11], "4": [42, 7], "5": [30, 11], "6": [31, 11], "7": [27, 7], "8": [31, 11], "9": [22, 8], "π": [36, 18], "e": [32, 10], "i": [30, 7], "∞": [62, 34], "?": [30, 7] }
static var _figs := {}

## Monta o corpo de um valor: glifos com posição e escala, largura, olhos e topo da cabeça.
static func figura(valor) -> Dictionary:
	var k := N.chave(valor) if not valor is String or valor.is_valid_int() or valor.contains("/") else str(valor)
	if _figs.has(k): return _figs[k]
	var f: Dictionary
	if k.contains("/"):
		var cima := _linha(k.get_slice("/", 0).trim_prefix("-")); var baixo := _linha(k.get_slice("/", 1))
		var es := 0.52; var larg: float = maxf(cima.larg, baixo.larg) * es
		var off := 24.0 if k.begins_with("-") else 0.0
		var gl := []
		for x in cima.gl: gl.append({ "s": x.s, "x": off + (larg - cima.larg * es) / 2 + x.x * es, "y": -8.0, "e": es })
		for x in baixo.gl: gl.append({ "s": x.s, "x": off + (larg - baixo.larg * es) / 2 + x.x * es, "y": 54.0, "e": es })
		gl.append({ "s": "barra", "x": off - 4, "y": 48.0, "e": 1.0, "larg": larg + 8 })
		if off > 0: gl.append({ "s": "-", "x": -6.0, "y": 22.0, "e": 0.52 })
		f = { "gl": gl, "larg": larg + off, "olhos": [Vector2(off + larg / 2 - 8, 6), Vector2(off + larg / 2 + 8, 6)], "cabeca": Vector2(off + larg / 2, -6), "pequeno": true, "pes": [off + larg / 2 - 8, off + larg / 2 + 8] }
	else: f = _linha(k)
	f.chave = k
	_figs[k] = f
	return f

static func _linha(t: String) -> Dictionary:
	var x := 0.0; var gl := []; var com := []
	for s in t:
		var q: String = s if GLIFOS.has(s) else "?"
		var d: Array = GLIFOS[q]
		gl.append({ "s": q, "x": x, "y": 0.0, "e": 1.0 })
		if d[2].size(): com.append([x, d[2]])
		x += d[1]
	var pes := []
	for q in gl: if PES.has(q.s): pes.append([q.x + PES[q.s][0], PES[q.s][1]])
	if pes.size() == 1: pes = [pes[0][0] - pes[0][1], pes[0][0] + pes[0][1]]
	else: pes = [pes[0][0], pes[-1][0]]
	var o: Array
	if com.size() == 1:
		var c: Array = com[0]; o = [Vector2(c[0] + c[1][0] - c[1][2], c[1][1]), Vector2(c[0] + c[1][0] + c[1][2], c[1][1])]
	else:
		var m := (com.size() - 1) / 2
		o = [com[m], com[m + 1]].map(func(c): return Vector2(c[0] + c[1][0], c[1][1]))
	return { "gl": gl, "larg": x, "olhos": o, "cabeca": Vector2((o[0].x + o[1].x) / 2, minf(o[0].y, o[1].y) - 14), "pequeno": false, "pes": pes }

static func _passar(f: Dictionary, w: float, cor: String, extra := "") -> String:
	var s := ""
	for q in f.gl:
		if q.s == "barra": s += li("M%s %s h%s" % [q.x, q.y, q.larg], cor, w * 0.6)
		else: s += g("translate(%s %s) scale(%s)" % [q.x, q.y, q.e], li(GLIFOS[q.s][0], cor, w * (1.3 if q.e < 1 else 1.0), extra))
	return s

const MARGEM := Vector2(26, 34)
## Textura do corpo. A caixa começa em -MARGEM e tem 100 de altura útil.
static func corpo(valor, cor: String, tinta: String, resto := false) -> Texture2D:
	var f := figura(valor)
	var caixa := Rect2(-MARGEM, Vector2(f.larg, 100) + MARGEM * 2)
	var s := _passar(f, 36, "#ffffff") + _passar(f, 28, tinta)
	if resto: s += _passar(f, 16, cor, 'stroke-dasharray="17 24"')
	else: s += _passar(f, 18, cor) + g("translate(-3.4 -3.4)", op(0.5, _passar(f, 3.6, "#ffffff")))
	return svg("corpo %s %s %s %s" % [f.chave, cor, tinta, resto], s, caixa, 3.0, true)

const SINAL := { "+": "M0 -30 V30 M-30 0 H30", "−": "M-30 0 H30", "×": "M-23 -23 L23 23 M23 -23 L-23 23", "÷": "M-30 0 H30 M0 -24 V-23.9 M0 23.9 V24", "=": "M-28 -17 H28 M-28 17 H28", "^": "M-22 14 L0 -20 L22 14", "√": "M-34 6 L-22 0 L-8 30 L10 -30 H36", "conluio": "M-14 -14 A20 20 0 1 0 -14 14 A20 20 0 1 0 -14 -14 M14 -14 A20 20 0 1 0 14 14 A20 20 0 1 0 14 -14" }
static func sinal(s: String, cor: String, tinta: String) -> Texture2D:
	var w: Array = { "conluio": [7.0, 16.0, 23.0], "=": [12.0, 22.0, 30.0] }.get(s, [15.0, 27.0, 35.0])
	return svg("sinal %s %s %s" % [s, cor, tinta], li(SINAL[s], "#ffffff", w[2]) + li(SINAL[s], tinta, w[1]) + li(SINAL[s], cor, w[0]), Rect2(-54, -54, 108, 108), 3.0)

# ---------- roupas ----------
## Cada peça: [âncora, desenho]. A âncora é o topo da cabeça, o rosto (entre os olhos) ou o corpo.
static func veste(nome: String, t: String) -> Array:
	if nome.begins_with("botoes"): return ["rosto", _vidro(int(nome.substr(6)), t)]
	if nome.begins_with("colcha"): return ["rosto", g("rotate(16 -20 22)", _retalho(0, -34, 15, 26, 17, t)) + g("rotate(-16 20 22)", _retalho(1, 8, 15, 26, 17, t)) + ci(0, 28, 6.5, "#ffd23f", t, 3.6)] # as pontas, presas com um botão
	var v := "#e8213a"
	match nome:
		"laco": return ["cabeca", fo("M0 0 L-21 -13 L-19 12 Z M0 0 L21 -13 L19 12 Z", v, t) + ci(0, 0, 6, v, t)]
		"quepe": return ["cabeca", fo("M-26 -16 Q0 -30 26 -16 L19 3 H-19 Z", "#263a7a", t) + el(0, 4, 26, 6, "#10142a", t) + ci(0, -9, 5, "#ffd23f")]
		"chapeu": return ["cabeca", el(0, 2, 34, 8, "#f0c060", t) + fo("M-17 2 V-10 Q-15 -22 0 -21 Q15 -22 17 -10 V2 Z", "#f0c060", t) + re(-15, -7, 30, 6, 0, v)]
		"coque": return ["cabeca", ci(0, -14, 11, "#e3e6f2", t) + fo("M-23 3 Q-22 -11 0 -11 Q22 -11 23 3 Z", "#e3e6f2", t)]
		"bigode": return ["rosto", fo("M0 11 Q14 6 24 20 Q10 25 0 18 Q-10 25 -24 20 Q-14 6 0 11 Z", "#ffffff", t)]
		"avental": return ["cabeca", ci(-10, -8, 10, "#fff", t) + ci(10, -8, 10, "#fff", t) + ci(0, -15, 12, "#fff", t) + re(-16, -8, 32, 11, 3, "#fff", t)]
		"gravata": return ["rosto", fo("M-6 16 H6 L10 42 L0 51 L-10 42 Z", v, t)]
		"coroa": return ["cabeca", fo("M-22 5 L-26 -20 L-12 -8 L0 -27 L12 -8 L26 -20 L22 5 Z", "#ffd23f", t)]
		"capuz": return ["cabeca", fo("M-30 28 Q-34 -26 0 -30 Q34 -26 30 28 Q18 -2 0 -2 Q-18 -2 -30 28 Z", t, t)]
		"cartola": return ["cabeca", el(0, 2, 28, 6, t, t) + fo("M-17 1 L-20 -32 H20 L17 1 Z", t, t) + re(-17, -10, 34, 7, 0, v)]
		"flor": return ["cabeca", g("translate(14 -4)", "".join(range(5).map(func(i): return ci(cos(i * TAU / 5) * 9, sin(i * TAU / 5) * 9, 6.5, v, t, 3))) + ci(0, 0, 5, "#ffd23f", t, 3))]
		"tapaolho": return ["rosto", li("M-22 -12 L22 8", t, 4) + el(9, 1, 11, 12, t)]
		"barba": return ["rosto", fo("M-22 8 Q0 20 22 8 Q24 38 0 52 Q-24 38 -22 8 Z", "#e3e6f2", t)]
		"gorro": return ["cabeca", fo("M-22 4 Q-20 -26 4 -26 Q22 -22 22 4 Z", "#2fb4e4", t) + re(-25, -2, 50, 9, 4, "#ffffff", t) + ci(6, -29, 6.5, "#ffffff", t)]
		"chaveiro": return ["rosto", ci(-20, 58, 11, "none", t, 7) + ci(-20, 58, 11, "none", "#a9b6d6", 3) + li("M-20 70 V88 h6 M-26 68 L-34 82 l5 3 M-14 68 L-6 82 l-5 3", t, 6)]
		"leque": return ["rosto", fo("M22 58 L2 34 Q22 18 44 34 Z", "#ff7aa8", t) + li("M22 58 L10 28 M22 58 V24 M22 58 L36 28", t, 2.6)]
		"monoculo": return ["rosto", ci(9, 0, 13, "none", t, 4.5) + li("M20 8 Q28 24 22 40", t, 3)]
		"trancas": return ["cabeca", li("M-18 -4 Q-34 10 -28 34 M18 -4 Q34 10 28 34", t, 13) + li("M-18 -4 Q-34 10 -28 34 M18 -4 Q34 10 28 34", "#8a4a1e", 6) + fo("M-20 4 Q-20 -18 0 -18 Q20 -18 20 4 Q0 -8 -20 4 Z", "#8a4a1e", t)]
		"faixa": return ["rosto", fo("M-22 14 L-10 10 L26 56 L16 66 Z", "#1f9e6d", t) + ci(20, 58, 9, "#ffd23f", t)]
		"laurel": return ["cabeca", li("M-20 2 Q-24 -16 -8 -22 M20 2 Q24 -16 8 -22", t, 9) + li("M-20 2 Q-24 -16 -8 -22 M20 2 Q24 -16 8 -22", "#1f9e6d", 4)]
		"chapeuPalha": return ["cabeca", el(0, 3, 40, 10, "#ffe08a", t) + fo("M-19 2 Q-18 -20 0 -20 Q18 -20 19 2 Z", "#ffe08a", t)]
		"cachimbo": return ["rosto", li("M4 20 Q16 26 24 20", t, 8) + re(20, 8, 13, 14, 3, "#8a4a1e", t)]
		"turbante": return ["cabeca", fo("M-26 4 Q-30 -26 0 -28 Q30 -26 26 4 Q0 -6 -26 4 Z", "#ffffff", t) + li("M-22 -6 Q0 -22 22 -12 M-14 -20 Q4 -18 22 -4", t, 3) + ci(0, -12, 6, v, t, 3)]
		# o Crivo
		"feltro": return ["cabeca", el(0, 3, 35, 7.5, "#33263f", t) + fo("M-20 2 Q-22 -20 -10 -22 Q0 -17 10 -22 Q22 -20 20 2 Z", "#33263f", t) + re(-19.5, -6, 39, 7, 0, v)]
		"lapela": return ["rosto", fo("M-20 24 L-5 19 L0 27 L5 19 L20 24 L17 66 H-17 Z", "#33263f", t) + fo("M-7 20 L0 42 L7 20 Z", "#ffffff", t, 3) + fo("M-3.6 24 H3.6 L5 39 L0 45 L-5 39 Z", v, t, 3)]
		"terno": return ["rosto", fo("M-27 20 L-5 15 L0 24 L5 15 L27 20 L22 74 H-22 Z", "#ffffff", t) + fo("M-8 16 L0 46 L8 16 Z", "#e4e8f4", t, 3) + fo("M-4 21 H4 L5 42 L0 48 L-5 42 Z", "#20243c", t, 3) + ci(-1, 57, 2.6, t) + ci(-1, 66, 2.6, t)]
		"cravo": return ["rosto", g("translate(15 31)", li("M0 0 L3 14", "#1f9e6d", 4) + "".join(range(6).map(func(i): return ci(cos(i * TAU / 6) * 5, sin(i * TAU / 6) * 5, 4.4, v, t, 2.4))) + ci(0, 0, 4, "#ff7a6b"))]
		"jaleco": return ["rosto", fo("M-26 20 L-6 15 L0 30 L6 15 L26 20 L23 78 H-23 Z", "#ffffff", t) + li("M0 32 V76", t, 3) + g("translate(28 48) rotate(12)", re(-11, -16, 22, 30, 2, "#c08a3a", t, 3.6) + re(-8, -12, 16, 23, 0, "#fffdf2") + li("M-5 -7 H5 M-5 -1 H5", t, 2.4) + li("M-5 5 L5 5", v, 3))]
		"cicatriz": return ["rosto", li("M-37 62 L35 -10", t, 15) + li("M-37 62 L35 -10", v, 7)]
		"viseira": return ["cabeca", fo("M-22 2 Q-20 -9 0 -10 Q20 -9 22 2 Z", "#ffffff", t) + fo("M-27 3 Q0 -7 27 3 L33 12 Q0 1 -33 12 Z", "#1f9e6d", t)]
		"nariz": return ["rosto", fo("M-6 3 Q-12 20 0 20 Q12 20 6 3 Z", "#ffb08a", t, 3.6) + fo("M0 20 Q12 17 22 26 Q8 31 0 26 Q-8 31 -22 26 Q-12 17 0 20 Z", t, t, 2)]
		"cachecol": return ["rosto", fo("M-24 14 Q0 24 24 14 L26 29 Q0 39 -26 29 Z", "#f2a93b", t) + fo("M10 27 L25 24 L31 66 L15 69 Z", "#f2a93b", t) + li("M-14 18 L-16 33 M0 20 V35 M14 18 L16 33 M13 40 L28 37 M14 52 L30 49", v, 4) + li("M17 69 V76 M23 68 V75 M29 66 V73", t, 3)]
		"xale": return ["rosto", fo("M-32 26 Q0 8 32 26 L40 62 L20 54 L10 72 L0 58 L-10 72 L-20 54 L-40 62 Z", "#f7ecd8", t) + li("M-26 32 Q0 18 26 32 M-30 44 Q0 30 30 44", v, 3, 'stroke-dasharray="1 7"') + ci(0, 26, 6, "#ffd23f", t, 3)]
		"agulhas": return ["cabeca", li("M-26 -34 L17 -4 M26 -34 L-17 -4", t, 7) + li("M-26 -34 L17 -4 M26 -34 L-17 -4", "#dfe6f7", 3) + ci(-28, -35, 5, v, t, 3) + ci(28, -35, 5, v, t, 3)]
		"piteira": return ["rosto", li("M8 19 L38 10", t, 6.5) + li("M8 19 L30 12.4", "#ffffff", 2.4) + li("M30 12.4 L38 10", "#ff7a3a", 3.4) + li("M42 4 q6 -7 0 -13 q-6 -7 1 -14", "#cfd6e8", 3)]
		"cartas": return ["rosto", g("translate(30 50)", "".join(range(5).map(func(i): return g("rotate(%d)" % (-52 + i * 24), re(-7, -36, 15, 24, 2, "#ffffff", t, 3) + li("M-3 -24 H4", v if i % 2 else t, 3)))))]
		"fone": return ["cabeca", li("M-25 14 Q-28 -22 0 -22 Q28 -22 25 14", t, 11) + li("M-25 14 Q-28 -22 0 -22 Q28 -22 25 14", "#dfe6f7", 4.4) + re(-33, 6, 14, 20, 6, v, t) + re(19, 6, 14, 20, 6, v, t)]
		"baquetas": return ["rosto", li("M-34 64 L-12 24 M34 64 L12 24", t, 8) + li("M-34 64 L-12 24 M34 64 L12 24", "#e9b872", 3.6) + ci(-12, 24, 4.6, "#e9b872", t, 2.6) + ci(12, 24, 4.6, "#e9b872", t, 2.6)]
		"topete": return ["cabeca", fo("M-22 6 Q-30 -20 -4 -24 Q26 -34 28 -10 Q18 -14 14 -4 Q20 0 21 6 Q0 -4 -22 6 Z", "#2b1030", t) + li("M-12 -12 Q2 -24 18 -17", "#8d6a9c", 3)]
		"paete": return ["rosto", fo("M-25 20 L-7 15 L0 36 L7 15 L25 20 L21 70 H-21 Z", "#f2b632", t) + "".join(range(12).map(func(i): return ci(-16 + (i % 4) * 10.6 + (i / 4 % 2) * 4, 34 + (i / 4) * 12, 2.6, "#fffdf2" if i % 3 else v)))]
		"microfone": return ["rosto", li("M30 62 L22 28", t, 9) + li("M30 62 L22 28", "#5a5f7c", 4) + ci(21, 22, 9, "#dfe6f7", t) + li("M15 20 H27 M21 14 V30", t, 1.8)]
		"boina": return ["cabeca", fo("M-27 4 Q-34 -14 -6 -20 Q28 -20 27 0 Q0 -8 -27 4 Z", "#2a9d8f", t) + li("M-2 -20 V-27", t, 5)]
		"bandana": return ["cabeca", fo("M-23 5 Q0 -20 23 5 Z", v, t) + fo("M20 2 L36 -6 L34 10 Z", v, t)]
		# adereços que o grupo ganha (nucleo/vestir.gd)
		"gorroOrelha": return ["cabeca", fo("M17 2 Q35 4 33 24 Q31 34 24 28 Q19 16 14 6 Z", "#ffffff", t) + fo("M-22 4 Q-20 -26 4 -26 Q22 -22 22 4 Z", "#7a4fd0", t) + li("M-15 -12 l6 -6 l6 6 l6 -6 l6 6 l6 -6", "#ffd23f", 3) + re(-25, -2, 50, 9, 4, "#ffffff", t)]
		"cachecolLongo": return ["rosto", fo("M-25 17 Q0 28 25 17 L27 33 Q0 44 -27 33 Z", "#8fd14f", t) + fo("M-24 30 L-9 34 L-13 92 L-30 90 Z", "#8fd14f", t) + li("M-15 22 L-17 37 M0 25 V40 M15 22 L17 37 M-23 46 L-11 48 M-25 60 L-12 62 M-27 74 L-13 76", "#1f9e6d", 3.4) + li("M-28 91 v7 M-21 92 v7 M-14 93 v7", t, 3)]
		"alianca": return ["rosto", li("M-17 16 L0 40 L17 16", t, 3) + ci(0, 49, 9, "none", t, 8.5) + ci(0, 49, 9, "none", "#ffd23f", 3.6)]
		"compacto": return ["rosto", ci(-31, 52, 19, "#20243c", t) + ci(-31, 52, 13, "none", "#5a5f7c", 1.6) + ci(-31, 52, 7, v, t, 2.4) + ci(-31, 52, 1.8, "#fffdf2")]
		"novelo": return ["rosto", li("M30 62 Q44 74 34 84 Q24 92 40 96", t, 5) + li("M30 62 Q44 74 34 84 Q24 92 40 96", "#ffffff", 2.4) + ci(27, 52, 14, "#ffffff", t) + li("M16 48 Q28 40 38 50 M15 55 Q28 48 40 57 M21 63 Q24 50 34 41", "#9aa5c8", 2.6)]
		"luva": return ["rosto", g("translate(30 50) rotate(14)", fo("M-9 13 V-6 Q-9 -13 -5 -13 Q-2 -20 2 -15 Q7 -19 9 -10 V-2 Q17 -8 17 0 Q15 8 9 9 V13 Z", "#ffffff", t, 3.6) + re(-11, 11, 22, 7, 2, "#e8213a", t, 3))]
		"paleto": return ["rosto", fo("M-41 27 Q-42 12 -25 13 L-6 15 L0 30 L6 15 L25 13 Q42 12 41 27 L25 34 L22 76 H-22 L-25 34 Z", "#7a4fd0", t) + li("M0 31 V74", t, 3) + fo("M-12 15 L-5 15 L0 30 L-6 40 L-14 27 Z M12 15 L5 15 L0 30 L6 40 L14 27 Z", "#5b34a8", t, 2.8) + ci(6, 52, 2.8, "#ffd23f", t, 2)]
		"aventalVo": return ["rosto", li("M-13 32 L-22 16 M13 32 L22 16", t, 9) + li("M-13 32 L-22 16 M13 32 L22 16", "#ffffff", 4) + fo("M-15 32 H15 L18 46 L29 53 L25 77 Q0 84 -25 77 L-29 53 L-18 46 Z", "#ffffff", t) + li("M-23 72 Q0 78 23 72", "#ff5a47", 3.5, 'stroke-dasharray="1 7"') + fo("M-12 53 H6 V64 Q-3 68 -12 64 Z", "#ffd9e0", t, 2.8) + ci(9, 41, 3.2, t)]
		"coleteCroche": return ["rosto", fo("M-24 20 L-8 15 L0 36 L8 15 L24 20 L21 70 L0 74 L-21 70 Z", "#ff9fb8", t) + li("M-18 32 q4 -6 8 0 q4 -6 8 0 M6 32 q4 -6 8 0 M-18 44 q4 -6 8 0 q4 -6 8 0 q4 -6 8 0 q4 -6 8 0 M-17 56 q4 -6 8 0 q4 -6 8 0 q4 -6 8 0 q4 -6 8 0", "#ffffff", 2.8)]
		"guardaChuva": return ["rosto", li("M38 82 Q38 91 31 91 Q25 91 25 84", t, 8) + li("M38 84 V-34", t, 8) + li("M38 82 Q38 91 31 91 Q25 91 25 84", "#c08a3a", 3.4) + li("M38 82 V-34", "#dfe6f7", 3) + li("M38 -36 Q16 -34 6 -14 M38 -36 Q28 -26 26 -10 M38 -36 Q48 -26 50 -10 M38 -36 Q60 -34 66 -20", t, 4.2) + ci(38, -39, 4, v, t, 2.6)]
		# Abaixo de Zero
		"coco": return ["cabeca", el(0, 3, 31, 7.5, "#2a2438", t) + fo("M-19 2 Q-21 -25 0 -25 Q21 -25 19 2 Z", "#2a2438", t) + re(-18.5, -6, 37, 6, 0, "#8a8fa8") + li("M-11 -16 Q-6 -21 2 -21", "#6b6584", 3)]
		"carne": return ["rosto", g("translate(-31 54) rotate(-12)", re(-10, -13, 23, 31, 2, "#e9dcc0", t, 3.4) + re(-12, -16, 24, 32, 2, "#fffdf2", t, 3.6) + re(-12, -16, 24, 8, 1, v, t, 3) + li("M-7 -3 H7 M-7 3 H7 M-7 9 H1", t, 2.4) + li("M-12 -8 H12", t, 1.6, 'stroke-dasharray="2 3"'))]
		"perolas": return ["rosto", li("M-30 12 Q0 50 30 12", t, 2) + "".join(range(11).map(func(i): return ci(-30 + i * 6, 12 + sin(PI * i / 10.0) * 19, 5, "#fffdf2", t, 2.6) + ci(-31.4 + i * 6, 10.6 + sin(PI * i / 10.0) * 19, 1.4, "#ffffff")))]
		"pele": return ["rosto", fo("M-56 20 Q-62 12 -52 10 Q-44 4 -36 12 Q-26 8 -18 16 Q-8 12 0 18 Q8 12 18 16 Q26 8 36 12 Q44 4 52 10 Q62 12 56 22 Q64 30 56 38 Q62 50 54 58 Q60 70 50 78 Q40 82 38 70 Q32 60 38 50 Q34 42 36 36 Q24 44 12 40 Q0 46 -12 40 Q-24 44 -36 38 Q-48 42 -56 34 Q-62 28 -56 20 Z", "#f2e6d0", t) + li("M-44 22 l6 5 M-24 26 l5 5 M-4 28 l4 6 M16 26 l5 5 M44 24 l-2 7 M48 46 l-4 6 M46 64 l-3 5", "#c9b48c", 2.8)]
		"toucaSorvete": return ["cabeca", fo("M-25 5 L-21 -17 Q0 -25 21 -17 L25 5 Z", "#ffffff", t) + li("M-23 -5 H23", v, 4.5) + g("translate(0 -22)", fo("M-6 0 H6 L0 -4 Z", "#e9b872", t, 2.4) + ci(0, -9, 7.5, "#ff9db8", t, 3) + ci(-2, -11, 2, "#ffffff"))]
		"veu": return ["cabeca", op(0.34, fo("M-24 0 H24 L27 22 Q14 17 7 25 Q0 17 -7 25 Q-14 17 -27 22 Z", t)) + li("M-24 0 L-27 22 Q-14 17 -7 25 Q0 17 7 25 Q14 17 27 22 L24 0", t, 2.4) + "".join(range(7).map(func(i): return ci(-18 + i * 6, 7 + (i % 2) * 7, 1.6, t))) + el(0, 1, 31, 7, "#2a2438", t) + fo("M-17 0 Q-18 -19 0 -19 Q18 -19 17 0 Z", "#2a2438", t) + ci(12, -9, 5, v, t, 2.6)]
		"veuNoiva": return ["cabeca", op(0.6, fo("M-25 0 Q-35 26 -31 54 Q-21 44 -22 8 Z M25 0 Q35 26 31 54 Q21 44 22 8 Z", "#ffffff", t, 2.4)) + fo("M-24 3 Q-22 -13 0 -13 Q22 -13 24 3 Z", "#ffffff", t, 3) + "".join([-14, 0, 14].map(func(x): return ci(x, -7, 4.2, "#ffd23f" if x == 0 else "#ffffff", t, 2.4)))]
		"buque": return ["rosto", g("translate(31 50)", li("M0 6 L3 24", t, 7) + li("M0 6 L3 24", "#7bb661", 3) + ci(-7, -2, 6.5, "#ffffff", t, 3) + ci(7, -2, 6.5, "#ffffff", t, 3) + ci(0, -9, 6.5, v, t, 3) + ci(0, 2, 5, "#ffd23f", t, 2.6))]
		"martelinho": return ["rosto", g("translate(36 34) rotate(24)", li("M0 34 V-12", t, 8.5) + li("M0 32 V-10", "#c08a3a", 3.8) + re(-17, -29, 34, 18, 5, "#8a4a1e", t, 4) + li("M-9 -29 V-11 M9 -29 V-11", t, 2.6))]
		"bandoleira": return ["rosto", fo("M-25 13 L-13 8 L29 60 L18 69 Z", "#6b4a2a", t) + "".join(range(4).map(func(i): return g("translate(%s %s) rotate(-40)" % [-12 + i * 10.6, 21 + i * 13.2], re(-3, -8, 6, 16, 1.5, "#fffdf2", t, 2.4))))]
	return []
static func veste_atras(nome: String, t: String) -> String:
	if nome.begins_with("colcha"): return _colcha(int(nome.substr(6)), t)
	match nome:
		"vassoura": return g("translate(40 58) rotate(8)", li("M0 56 V-70", t, 9) + li("M0 54 V-68", "#c08a3a", 4) + fo("M-9 34 H9 L17 62 H-17 Z", "#ffd98a", t) + li("M-9 60 L-6 42 M0 60 V42 M9 60 L6 42", t, 2.6) + re(-10, 28, 20, 8, 2, "#e8213a", t, 3))
		"xale": return fo("M-24 14 Q-52 50 -46 92 Q0 104 46 92 Q52 50 24 14 Z", "#f7ecd8", t)
		"mochila": return re(-34, 34, 68, 44, 10, "#b8743a", t) + li("M-20 50 H20", t, 4)
		"violao": return g("translate(16 56) rotate(34)", re(-4, -74, 9, 62, 3, "#8a4a1e", t) + el(0, 2, 17, 15, "#d9772f", t) + el(0, 26, 24, 21, "#d9772f", t) + ci(0, 14, 6, t))
		"dado": return re(-52, -8, 104, 116, 20, "#fffdf2", t, 6) + "".join([[-36, 8], [36, 8], [-36, 92], [36, 92]].map(func(q): return ci(q[0], q[1], 6, "#e8213a")))
		"engrenagem": return g("translate(0 50)", "".join(range(10).map(func(i): return g("rotate(%d)" % (i * 36), re(-9, -72, 18, 24, 3, "#c08a3a", t, 5)))) + ci(0, 0, 58, "#e0a94a", t, 6) + ci(0, 0, 44, "#ffe9b8", t, 4))
		"palha": return li("M-30 30 L-46 24 M-32 44 L-50 46 M-28 58 L-44 66 M30 30 L46 24 M32 44 L50 46 M28 58 L44 66 M-10 96 L-18 112 M10 96 L18 112", t, 8) + li("M-30 30 L-46 24 M-32 44 L-50 46 M-28 58 L-44 66 M30 30 L46 24 M32 44 L50 46 M28 58 L44 66 M-10 96 L-18 112 M10 96 L18 112", "#ffd98a", 3.4)
		"moldura": return re(-58, -16, 116, 134, 58, "#c08a3a", t, 6) + re(-47, -5, 94, 112, 47, "#d5f1fb", t, 4) + li("M-28 22 L-8 2 M-30 44 L10 4", "#ffffff", 5)
		"cadeado": return li("M-26 -20 V-46 Q-26 -74 0 -74 Q26 -74 26 -46 V-20", t, 20) + li("M-26 -20 V-46 Q-26 -74 0 -74 Q26 -74 26 -46 V-20", "#a9b6d6", 9)
		"asas": return "".join([-1, 1].map(func(k): return g("scale(%d 1)" % k, fo("M14 34 Q52 -6 74 10 Q70 26 60 30 Q66 38 54 44 Q58 54 44 56 Q30 60 14 52 Z", "#ffffff", t, 5) + li("M28 36 Q44 22 58 22 M30 46 Q42 38 50 40", t, 3))))
		"papelada": return re(-34, -14, 68, 126, 3, "#ffffff", t, 6) + li("M-22 98 H22 M-22 88 H10", "#9aa5c8", 4) + ci(20, 96, 9, "#e8213a", t, 3)
		"capa": return fo("M-18 22 Q-46 60 -40 104 Q0 92 40 104 Q46 60 18 22 Z", "#263a7a", t)
	return ""

const RETALHOS := ["#5b7bd5", "#ffd23f", "#8fd14f", "#ff9fb8", "#fffdf2", "#2a9d8f", "#e8213a", "#c9a6f2", "#f2a93b", "#263a7a", "#8fd6f2", "#c08a3a"]
static func _retalho(i: int, x: float, y: float, w: float, h: float, t: String) -> String:
	return re(x, y, w, h, 2, RETALHOS[i % RETALHOS.size()], t, 4) + (ci(x + w / 2, y + h / 2, 3.4, "#ffffff") if i % 3 == 1 else li("M%s %s h%s" % [x + 6, y + h / 2, w - 12], "#ffffff", 3, 'stroke-dasharray="3 4"'))
## Vidro de geleia com os botões de quem foi zerado, na mão.
static func _vidro(q: int, t: String) -> String:
	var s := fo("M17 44 H41 Q45 48 45 54 V74 Q45 80 39 80 H19 Q13 80 13 74 V54 Q13 48 17 44 Z", "#e6f4ff", t)
	for i in q:
		var x := 20 + i % 3 * 9 + (i / 3 % 2) * 1.5; var y := 73 - i / 3 * 8.5
		s += ci(x, y, 4.2, RETALHOS[i * 5 % RETALHOS.size()], t, 2) + ci(x - 1.2, y, 0.8, t) + ci(x + 1.2, y, 0.8, t)
	return s + re(15, 36, 28, 9, 3, "#ff5a47", t) + li("M18 54 V66", "#ffffff", 3)

## A colcha nas costas, como capa: quatro retalhos por fileira, abrindo para baixo. Cresce com quem foi embora inteiro.
static func _colcha(q: int, t: String) -> String:
	var no := func(c: int, l: int) -> Vector2: return Vector2((c / 2.0 - 1) * (36 + l * 11), 20 + l * 25 + absf(c - 2) * -2.5) # canto da costura: coluna, fileira
	var s := ""
	for i in q:
		var l := i / 4; var c: int = [1, 2, 0, 3][i % 4]
		var k := [no.call(c, l), no.call(c + 1, l), no.call(c + 1, l + 1), no.call(c, l + 1)]; var m: Vector2 = (k[0] + k[2]) / 2
		s += fo("M%s %s L%s %s L%s %s L%s %s Z" % [k[0].x, k[0].y, k[1].x, k[1].y, k[2].x, k[2].y, k[3].x, k[3].y], RETALHOS[i % RETALHOS.size()], t, 4)
		s += ci(m.x, m.y, 3.2, "#ffffff") if i % 3 == 1 else li("M%s %s h12" % [m.x - 6, m.y], "#ffffff", 3, 'stroke-dasharray="3 4"')
	return s

# ---------- chão, árvores e paredes (casas de 64) ----------
static func _pts(q: int, r: float, raio: float, cor: String) -> String:
	var s := ""
	for y in range(-int(raio / q), int(raio / q) + 1):
		for x in range(-int(raio / q), int(raio / q) + 1):
			var a := Vector2(x + (0.5 if y % 2 else 0.0), y) * q
			if a.length() < raio - r and a.x + a.y > raio * 0.15: s += ci(a.x, a.y, r * clampf((a.x + a.y) / raio, 0.4, 1.0), cor)
	return s

## Árvore de fatores: o tronco se divide como uma conta de fatoração. Pé em (0, 0).
static func arvore(v: int, cor: String, t: String) -> Texture2D:
	var copas: Array = [[[0, -66, 27], [-17, -46, 19], [18, -44, 20]], [[-9, -62, 24], [16, -54, 22], [-2, -40, 17]], [[0, -58, 30]], [[-14, -52, 22], [14, -66, 23], [18, -42, 17]]][v % 4]
	var s := el(4, 0, 26, 7, t).replace("/>", ' opacity="0.16"/>') + li("M0 -2 V-26 M0 -22 L-15 -42 M0 -26 L16 -44", "#fff", 13) + li("M0 -2 V-26 M0 -22 L-15 -42 M0 -26 L16 -44", t, 7.5)
	for c in copas: s += ci(c[0], c[1], c[2] + 4.5, "#ffffff")
	for c in copas: s += ci(c[0], c[1], c[2], t)
	for c in copas: s += ci(c[0], c[1], c[2] - 4, cor)
	for c in copas: s += g("translate(%s %s)" % [c[0], c[1]], op(0.32, _pts(7, 2.6, c[2] - 4, t))) + op(0.6, li("M%s %s q3 -9 11 -11" % [c[0] - c[2] * 0.6, c[1] - c[2] * 0.15], "#ffffff", 3.4))
	return svg("arvore %d %s %s" % [v % 4, cor, t], s, Rect2(-46, -104, 92, 114))

static func objeto(nome: String, p: Dictionary, op_ := {}) -> Dictionary:
	## Devolve { tex, pe }: textura e o deslocamento do canto até o pé (meio de baixo da casa).
	var t: String = p.tinta
	var cor := Paletas.cor(op_.get("cor", "cor2"), p)
	var s := ""; var c := Rect2(-40, -84, 80, 92)
	match nome:
		"pedra": s = el(4, -1, 28, 7, t).replace("/>", ' opacity="0.16"/>') + fora("M-26 0 Q-30 -22 -12 -32 Q6 -40 20 -26 Q32 -12 26 0 Z", p.mato, t, 4.5) + li("M-12 -20 q6 -6 13 -6 M2 -10 h12", t, 3)
		"placa": s = li("M0 0 V-24", t, 9) + fora("M-27 -52 H27 L33 -40 L27 -26 H-27 Z", p.cor2, t) + li("M-17 -43 H15 M-17 -34 H6", t, 3.4)
		"cartaz": s = re(-19, -62, 38, 48, 1, "#fffdf2", t, 3.6) + li("M-9 -44 C-16 -52 -16 -36 -9 -44 C-2 -52 9 -36 2 -44 M9 -44 C16 -52 16 -36 9 -44 C2 -52 -9 -36 -2 -44", "#e8213a", 3.6) + li("M-11 -28 H11 M-11 -22 H5", t, 2.8) + li("M0 -14 V0", t, 6)
		"cartazRasgado": s = li("M0 -30 V0", t, 6) + fo("M-19 -62 h9 l-6 8 z M19 -62 v10 l-7 -7 z M-19 -16 v-9 l8 8 z M19 -16 h-9 l6 -7 z", "#fffdf2", t, 2.6)
		"poco": s = el(0, -10, 31, 13, "#8b98b8", t) + re(-31, -26, 62, 17, 0, "#a9b6d6") + li("M-31 -26 V-10 M31 -26 V-10", t, 4.5) + el(0, -26, 31, 12, "#a9b6d6", t, 4.5) + el(0, -26, 21, 7.5, t) + li("M-27 -28 V-66 M27 -28 V-66", t, 6) + fora("M-36 -60 L0 -82 L36 -60 Z", p.cor1, t, 4.5)
		"vestigio": s = op(0.35, ci(0, -22, 23, p.cor3)) + ci(0, -22, 14, "#ffffff", t) + li("M0 -30 V-14 M-8 -22 H8", p.cor1, 5)
		"memoria": s = g("rotate(-8)", re(-20, -46, 40, 34, 3, "#fffdf2", t) + li("M-12 -36 q6 -7 12 0 t12 0 M-12 -25 h15", p.cor1, 3.6)) + li("M22 -52 v9 M17.5 -47.5 h9", t, 3)
		"tracinho": s = li("M-11 -16 H11", "#fff", 18) + li("M-11 -16 H11", t, 13) + li("M-11 -16 H11", p.cor3, 6)
		"cama": s = re(-27, -60, 54, 58, 7, "#ffffff", t, 4.5) + re(-20, -55, 40, 16, 6, "#fffdf2", t, 3) + fora("M-27 -34 H27 V-8 Q27 -2 21 -2 H-21 Q-27 -2 -27 -8 Z", cor, t, 4.5, 0, 0) + li("M-27 -26 H27", "#ffffff", 3)
		"caderneta": s = li("M0 -76 V-66", t, 4) + g("rotate(-4 0 -70)", re(-17, -66, 34, 44, 3, "#2b2f45", t, 4.5) + li("M10 -64 V-24", "#e8213a", 3.6) + re(-11, -56, 15, 9, 1, "#fffdf2", t, 2.4)) + ci(0, -73, 3.4, "#fffdf2", t, 2.4)
		"poltrona": s = fora("M-24 -8 V-52 Q-24 -64 0 -64 Q24 -64 24 -52 V-8 Z", p.cor1, t, 4.5, 0, 0) + re(-31, -36, 15, 34, 7, p.cor1, t, 4.5) + re(16, -36, 15, 34, 7, p.cor1, t, 4.5) + re(-17, -28, 34, 20, 5, "#ffffff", t)
		"escrivaninha": s = re(-29, -40, 58, 14, 3, p.cor2, t, 4.5) + re(-25, -27, 20, 25, 1, p.cor2, t) + li("M22 -26 V-2", t, 7) + li("M-19 -15 h8", t, 3.4) + g("rotate(-9)", re(0, -53, 21, 13, 1, "#fff", t, 3))
		"batente": s = re(-7, -66, 14, 64, 2, p.cor2, t, 4.5) + li("M-3 -50 h9 M-3 -46 h9 M-3 -36 h9 M-3 -32 h9 M-3 -22 h9 M-3 -18 h9", p.cor1, 2.6)
		"mesa": s = li("M-20 -14 V0 M20 -14 V0", t, 7) + el(0, -26, 31, 17, "#ffffff", t, 4.5) + ci(-14, -28, 7, p.cor3, t, 3) + ci(2, -21, 7, p.cor1, t, 3) + ci(16, -29, 7, p.cor2, t, 3)
		"fogao": s = re(-27, -48, 54, 46, 4, "#ffffff", t, 4.5) + re(-19, -28, 38, 19, 3, t) + re(-14, -24, 28, 11, 2, p.cor2) + fo("M-17 -48 V-62 H17 V-48 Z", p.cor1, t) + li("M-23 -60 H23 M-4 -70 q4 -5 0 -10 M6 -70 q4 -5 0 -10", t, 3.4)
		"lousa": s = re(-32, -74, 64, 50, 0, "#1f5b53") + li("M-32 -74 H32 M-32 -24 H32", t, 5) + li(["M-20 -58 h10 M-15 -63 v10 M-2 -58 h12", "M-20 -62 l10 10 M-10 -62 l-10 10 M2 -60 h12 M2 -54 h12", "M-18 -50 q8 -12 16 0 t16 0"][op_.get("v", 0) % 3], "#e4f3ee", 3)
		"carteira": s = li("M-18 -16 V0 M18 -16 V0", t, 6) + fora("M-25 -36 H25 L28 -18 H-28 Z", p.cor2, t, 4.5, 0, 0) + li("M-14 -28 h9 M2 -30 v7 M-1.5 -26.5 h7", t, 2.6)
		"poste":
			c = Rect2(-40, -124, 80, 132)
			s = el(0, -1, 17, 5, t).replace("/>", ' opacity="0.2"/>') + op(0.35, ci(0, -97, 24, p.cor2)) + li("M0 -2 V-82", t, 10) + li("M0 -6 V-80", p.cor2, 3.6) + re(-9, -7, 18, 8, 3, t) + fora("M-13 -84 L-9 -108 H9 L13 -84 Z", "#fff3c4", t, 4.5, 1, 1) + li("M-13 -110 H13 M0 -110 V-117", t, 5)
		"banco": s = el(0, -1, 30, 5, t).replace("/>", ' opacity="0.2"/>') + li("M-21 -14 V0 M21 -14 V0", t, 7) + re(-30, -40, 60, 10, 4, p.cor2, t, 4) + re(-31, -22, 62, 11, 4, p.cor2, t, 4)
		"vaso": s = el(0, -1, 20, 5, t).replace("/>", ' opacity="0.2"/>') + fora("M0 -22 C-26 -26 -24 -50 -14 -46 C-14 -66 14 -66 14 -46 C24 -50 26 -26 0 -22 Z", p.arvores[0], t, 4.5) + fo("M-17 -25 H17 L12 0 H-12 Z", p.cor1, t, 4.5)
		"caixote": s = el(0, -1, 27, 5, t).replace("/>", ' opacity="0.2"/>') + re(-25, -46, 50, 45, 3, p.cor2, t, 4.5) + li("M-25 -32 H25 M-25 -15 H25", t, 3.2) + li("M-10 -23.5 H10", t, 5)
		"procurado": s = li("M0 -16 V0", t, 6) + re(-28, -74, 56, 58, 1, "#fffdf2", t, 3.6) + re(-28, -74, 56, 14, 1, "#e8213a", t, 3.6) + li("M-17 -67 H17", "#fffdf2", 3) + li("M-15 -25 H15", t, 2.2) # o número vem por cima, do palco (nucleo/procurado.gd)
		"alcapao": s = re(-27, -31, 54, 30, 3, t) + re(-27, -34, 54, 30, 3, p.cor2, t, 4.5) + li("M-9 -34 V-4 M9 -34 V-4", t, 3) + el(17, -19, 4.5, 4.5, p.cor2, t, 3.4) # a tampa no assoalho da carroça do Vinte
		"balanca": s = el(0, -5, 31, 16, t) + el(0, -10, 31, 16, "#a9b6d6", t, 4) + el(0, -10, 23, 11, "#fffdf2", t, 3) # o mostrador (o número) vem por cima, do palco
		"fresta": s = fo("M-5 -70 L3 -56 L-3 -44 L6 -30 L0 -16 L4 -4 L-7 -4 L-9 -18 L-4 -30 L-11 -44 L-5 -58 L-10 -70 Z", t) + li("M3 -56 l8 -5 M-11 -44 l-9 -3 M6 -30 l7 3 M-9 -18 l-6 4", t, 2.6) # só a Meia passa (nucleo/jeito.gd)
		"pilhaBamba": # caixotes empilhados por alguém sem imaginação para o pior: perto do Treze, caem (nucleo/jeito.gd)
			c = Rect2(-46, -124, 92, 132)
			s = el(0, -1, 29, 5, t).replace("/>", ' opacity="0.2"/>') + re(-25, -42, 50, 41, 3, p.cor2, t, 4.5) + li("M-25 -28 H25 M-25 -14 H25", t, 3.2) + g("rotate(-6 0 -42)", re(-24, -80, 44, 37, 3, p.cor3, t, 4.5) + li("M-24 -62 H20", t, 3.2)) + g("rotate(8 0 -80)", re(-8, -116, 36, 32, 3, p.cor2, t, 4.5) + li("M-8 -100 H28", t, 3.2))
		"fonte":
			c = Rect2(-100, -120, 200, 130)
			s = el(0, -14, 92, 26, "#8fa0c6", t, 5) + el(0, -26, 92, 26, "#c6d2ea", t, 5) + el(0, -26, 78, 19, p.agua, t, 4) + li("M-50 -28 q8 -5 16 0 t16 0 M14 -20 q8 -5 16 0 t16 0", "#ffffff", 3.4) + li("M0 -30 V-76", t, 15) + li("M0 -32 V-74", "#c6d2ea", 7) + el(0, -78, 30, 9, "#c6d2ea", t, 4.5) + li("M-22 -80 Q-34 -84 -38 -40 M22 -80 Q34 -84 38 -40 M0 -84 V-100", p.agua, 6)
		"fogueira": c = Rect2(-50, -90, 100, 98); s = el(0, -2, 34, 9, t).replace("/>", ' opacity="0.2"/>') + op(0.3, ci(0, -28, 44, p.cor2)) + li("M-24 -4 L22 -16 M24 -4 L-22 -16", t, 15) + li("M-24 -4 L22 -16 M24 -4 L-22 -16", "#b8743a", 7) + fora("M0 -14 C-30 -18 -24 -48 -8 -54 C-8 -44 0 -44 2 -72 C22 -58 30 -26 14 -16 Z", p.cor1, t, 4.5, 0, 0) + fo("M1 -16 C-12 -18 -10 -34 0 -42 C10 -34 12 -20 1 -16 Z", p.cor2)
		"saco": s = el(0, -4, 28, 9, t).replace("/>", ' opacity="0.2"/>') + fora("M-28 -6 Q-32 -26 -8 -28 H20 Q32 -26 28 -6 Z", p.cor1, t, 4.5) + re(-26, -32, 24, 16, 7, "#ffffff", t, 4) + li("M6 -26 V-8", t, 3)
		"bueiro": s = el(0, -10, 32, 16, t) + el(0, -13, 28, 13, "#a9b6d6", t, 4) + li("M-14 -17 H14 M-18 -11 H18 M-14 -5 H14", t, 3.4)
		"cano": s = re(-14, -80, 28, 78, 3, "#8fa0c6", t, 4.5) + re(-19, -56, 38, 12, 3, "#c6d2ea", t, 4) + re(-19, -18, 38, 12, 3, "#c6d2ea", t, 4)
		"cadeira": s = li("M-15 -20 V0 M15 -20 V0 M0 -16 V2", t, 6.5) + re(-20, -30, 40, 13, 4, p.cor2, t, 4) + fora("M-17 -30 L-22 -66 H16 L18 -30 Z", p.cor1, t, 4.5, 0, 0)
		"urna": s = el(0, -1, 30, 6, t).replace("/>", ' opacity="0.2"/>') + re(-27, -50, 54, 49, 4, p.cor3, t, 4.5) + li("M-17 -40 H-5 M5 -40 H17 M-6 -32 H6", t, 5) + re(-16, -24, 32, 15, 2, "#ffffff", t, 3) + li("M-9 -17 l5 4 l9 -9", "#e8213a", 3.4) + g("rotate(10)", re(-20, -66, 18, 22, 1, "#fffdf2", t, 3))
		"varalMeias":
			c = Rect2(-60, -96, 120, 104)
			s = li("M-50 0 V-84 M50 0 V-84", t, 7) + li("M-50 -80 Q0 -66 50 -80", t, 3.4)
			for i in 4: s += g("translate(%s %s)" % [-34 + i * 22, -73 + absf(i - 1.5) * -2], fo("M-6 0 H6 V20 L16 27 Q16 34 8 34 H-1 Q-6 34 -6 27 Z", [p.cor1, p.cor2, p.cor3, "#ffffff"][i], t, 3.4))
		"luvas": s = el(0, -14, 27, 14, p.cor3, t, 4.5) + g("translate(-9 -20) rotate(-14)", fo("M-9 8 V-8 Q-9 -15 -5 -15 Q-2 -22 2 -17 Q7 -21 9 -12 V8 Z", p.cor1, t, 3.4)) + g("translate(13 -20) rotate(12) scale(0.7)", fo("M-9 8 V-8 Q-9 -15 -5 -15 Q-2 -22 2 -17 Q7 -21 9 -12 V8 Z", p.cor1, t, 4.4))
		"estatuaResto":
			c = Rect2(-60, -160, 120, 170)
			s = el(0, -2, 50, 11, t).replace("/>", ' opacity="0.2"/>') + re(-44, -30, 88, 28, 3, "#a9b6d6", t, 5) + re(-32, -48, 64, 20, 3, "#c6d2ea", t, 5) + g("translate(-30 -148) scale(0.98)", li(GLIFOS["1"][0], t, 30) + li(GLIFOS["1"][0], "#d7e0f2", 19) + li(GLIFOS["1"][0], t, 3, 'stroke-dasharray="3 14"') + ci(31, 22, 9, "#ffffff", t, 3.4) + ci(31, 22, 3.4, t)) + g("translate(28 -34)", li("M0 0 V-12", "#1f9e6d", 4) + ci(0, -15, 6, p.cor1, t, 3))
		"derivada":
			c = Rect2(-110, -150, 220, 160)
			s = el(0, -2, 92, 12, t).replace("/>", ' opacity="0.22"/>') + re(-80, -58, 160, 40, 6, "#7d89a8", t, 5.5) + ci(-52, -16, 20, "#263a7a", t, 5) + ci(-52, -16, 7, "#c6d2ea", t, 3.4) + ci(52, -16, 20, "#263a7a", t, 5) + ci(52, -16, 7, "#c6d2ea", t, 3.4) + fora("M-22 -58 L-34 -112 L-18 -140 H18 L34 -112 L22 -58 Z", "#c6d2ea", t, 5.5, 0, 0) + el(0, -138, 24, 9, "#10142a", t, 5) + el(0, -138, 13, 4.5, "#e8213a") + li("M-12 -106 h-9 a8 8 0 1 0 9 9 V-120 M4 -84 L16 -122 M27 -101 L39 -84 M39 -101 L27 -84", t, 5)
		"mesaConta":
			c = Rect2(-52, -72, 104, 80)
			s = el(0, 0, 44, 9, t).replace("/>", ' opacity="0.2"/>') + re(-27, -26, 54, 25, 5, "#7c8bab", t, 4.5) + el(0, -35, 45, 21, "#c6d2ea", t, 5) + el(-24, -36, 11, 7, "#8fa0c6", t, 3) + el(24, -36, 11, 7, "#8fa0c6", t, 3) + li("M0 -44 V-28 M-9 -36 H9", t, 10) + li("M0 -44 V-28 M-9 -36 H9", p.cor1, 5)
		"bandeirinhas":
			c = Rect2(-420, -190, 840, 120)
			for q in 2:
				var x0 := -400.0 + q * 400
				s += li("M%s -176 Q%s -104 %s -176" % [x0, x0 + 200, x0 + 400], t, 4)
				for i in range(1, 10): s += fo("M%s %s h26 l-3 32 l-10 -10 l-10 10 z" % [x0 + i * 40 - 13, -176 + 72 * 2 * (i / 10.0) * (1 - i / 10.0)], [p.cor1, p.cor2, p.cor3][(i + q) % 3], t, 3)
		"mesaQuebrada":
			c = Rect2(-52, -72, 104, 80)
			s = el(0, 0, 44, 9, t).replace("/>", ' opacity="0.2"/>') + fo("M-46 -24 Q-44 -46 -8 -48 L-14 -36 L-4 -30 L-12 -16 Q-40 -12 -46 -24 Z", "#c6d2ea", t, 4.5) + g("rotate(16 26 -20)", fo("M6 -46 Q42 -44 46 -26 Q42 -12 8 -14 L16 -26 L6 -34 Z", "#c6d2ea", t, 4.5)) + fo("M-34 -14 L-30 0 H-10 L-12 -13 Z M12 -10 L14 0 H34 L36 -6 Z", "#7c8bab", t, 4)
		"armario": s = re(-30, -74, 60, 72, 3, p.cor2, t, 4.5) + li("M-30 -51 H30 M-30 -28 H30", t, 4) + re(-22, -66, 8, 14, 1, p.cor1, t, 3) + re(-13, -63, 8, 11, 1, p.cor3, t, 3) + ci(12, -58, 6, "#fff", t, 3) + re(-6, -44, 24, 15, 2, "#fff", t, 3) + ci(-18, -36, 6, p.cor3, t, 3)
		"espantalho":
			c = Rect2(-50, -120, 100, 128)
			s = el(0, -1, 16, 5, t).replace("/>", ' opacity="0.2"/>') + li("M0 0 V-70 M-40 -58 H40", t, 9) + li("M0 0 V-70 M-40 -58 H40", "#b8743a", 4) + li("M-40 -58 l-7 9 M-40 -58 l-9 1 M40 -58 l7 9 M40 -58 l9 1", "#ffd98a", 4) + fora("M-22 -66 H22 L17 -26 H-17 Z", p.cor1, t, 5, 0, 0) + ci(0, -80, 16, "#ffe9b8", t, 5) + li("M-7 -84 l5 5 M-2 -84 l-5 5 M4 -84 l5 5 M9 -84 l-5 5 M-6 -72 H6", t, 2.8) + el(0, -92, 28, 7, "#ffe08a", t, 4.5) + fo("M-14 -93 Q-13 -112 0 -112 Q13 -112 14 -93 Z", "#ffe08a", t, 4.5)
		"palha": s = el(2, -1, 34, 7, t).replace("/>", ' opacity="0.2"/>') + fora("M-34 -2 Q-30 -34 -4 -40 Q28 -38 34 -2 Z", "#ffd98a", t, 5, 0, 0) + li("M-20 -8 l6 -14 M-8 -6 l2 -20 M6 -8 l-3 -16 M18 -8 l-7 -14 M-26 -4 l-8 -6 M27 -6 l9 -6", t, 3)
		"quadro":
			c = Rect2(-40, -116, 80, 124)
			s = li("M-14 -98 L0 -108 L14 -98", t, 3.4) + re(-27, -100, 54, 62, 2, p.cor2, t, 5) + re(-20, -93, 40, 48, 0, "#fffdf2", t, 3) + g("translate(-14 -88) scale(0.2)", li(GLIFOS["6"][0], t, 26) + g("translate(62 0)", li(GLIFOS["4"][0], t, 26))) + g("translate(-14 -66) scale(0.2)", li(GLIFOS["6"][0], p.cor1, 20) + g("translate(62 0)", li(GLIFOS["4"][0], p.cor1, 20)))
		"regua": s = g("rotate(24)", re(-7, -76, 16, 74, 1, "#ffcf57", t, 5) + "".join(range(7).map(func(i): return li("M-7 %d h%d" % [-68 + i * 10, 8 if i % 2 else 5], t, 2.6))))
		"vidroTopo":
			c = Rect2(-40, -130, 80, 140)
			s = re(-17, -112, 34, 110, 15, p.cor2, t, 5) + re(-9, -104, 18, 98, 9, "#e6f8ff", t, 3) + li("M-4 -40 L4 -62 M-4 -66 L4 -88", "#9ed9ef", 4) + ci(0, -116, 8, p.cor1, t, 4)
		"estatuaDupla":
			c = Rect2(-90, -170, 180, 180)
			s = el(0, -2, 78, 12, t).replace("/>", ' opacity="0.2"/>') + re(-74, -30, 148, 28, 3, "#a9b6d6", t, 5) + re(-60, -48, 120, 20, 3, "#c6d2ea", t, 5) + "".join([-1, 1].map(func(k): return g("scale(%d 1) translate(4 -148)" % k, li(GLIFOS["6"][0], t, 28) + li(GLIFOS["6"][0], "#d7e0f2", 17)))) + li("M-14 -96 H14", t, 16) + li("M-14 -96 H14", "#d7e0f2", 7)
		"camaRedonda", "camaFuga":
			c = Rect2(-130, -110, 260, 124)
			s = el(0, -2, 104, 13, t).replace("/>", ' opacity="0.2"/>') + fora("M-104 -30 V-66 C-128 -100 -78 -116 -72 -84 C-66 -116 -16 -100 -40 -66 V-30 Z", p.cor1, t, 5.5, 0, 0) + re(-104, -48, 208, 34, 15, "#ffffff", t, 5.5) + fora("M-46 -52 H92 Q106 -52 106 -40 V-24 Q106 -14 94 -14 H-46 Z", p.cor1, t, 5.5, 0, 0) + li("M-46 -40 H104 M-46 -26 H104", "#ffffff", 3) + re(-92, -60, 42, 20, 8, "#fff6da", t, 4.5)
			if nome == "camaFuga": for q in [-78, 78]: s += ci(q, -8, 13, "#263a7a", t, 5) + ci(q, -8, 4.5, "#c6d2ea", t, 3)
		"viatura":
			c = Rect2(-110, -120, 220, 134)
			s = el(0, -2, 92, 12, t).replace("/>", ' opacity="0.22"/>') + fora("M-88 -58 H66 L90 -36 V-16 H-88 Z", "#7d89a8", t, 5.5, 0, 0) + re(-88, -46, 178, 10, 0, "#ffffff", t, 3.4) + "".join(range(9).map(func(i): return li("M%d -46 v%d" % [-78 + i * 19, 9 if i % 2 else 5], t, 2.6))) + li("M-70 -58 V-88", t, 7) + re(-82, -104, 24, 17, 7, "#e8213a", t, 4.5) + ci(-50, -14, 18, "#263a7a", t, 5) + ci(-50, -14, 6, "#c6d2ea", t, 3) + ci(54, -14, 18, "#263a7a", t, 5) + ci(54, -14, 6, "#c6d2ea", t, 3)
		"barril": s = el(0, -1, 26, 6, t).replace("/>", ' opacity="0.2"/>') + fora("M-20 -52 Q-30 -27 -20 -3 H20 Q30 -27 20 -52 Z", p.cor2, t, 5, 0, 0) + li("M-25 -39 H25 M-25 -16 H25", t, 4.5) + el(0, -52, 20, 7, "#fff6da", t, 4.5)
		"buraco": s = el(0, -10, 36, 13, t) + el(3, -7, 27, 8, "#10101c") + li("M-38 -20 l-8 -8 M36 -18 l9 -7 M-30 2 l-9 6", t, 4)
		"barraca":
			c = Rect2(-56, -108, 112, 116)
			s = el(0, -1, 44, 7, t).replace("/>", ' opacity="0.2"/>') + li("M-36 -4 V-80 M36 -4 V-80", t, 7) + re(-42, -40, 84, 36, 3, p.cor3, t, 5) + fora("M-46 -72 L-38 -98 H38 L46 -72 Z", p.cor1, t, 5, 0, 0) + li("M-20 -97 L-24 -73 M0 -97 V-73 M20 -97 L24 -73", "#ffffff", 7) + "".join(range(4).map(func(i): return ci(-28 + i * 18, -46, 8, p.cor2, t, 3.4)))
		"rodaSolta": s = op(0.35, ci(0, -26, 34, "#ffffff")) + ci(0, -26, 22, "#263a7a", t, 5) + ci(0, -26, 8, "#c6d2ea", t, 3.4) + li("M0 -48 V-34 M0 -18 V-4 M-22 -26 H-8 M8 -26 H22", "#c6d2ea", 4)
		"caixaConta": s = el(0, -1, 34, 6, t).replace("/>", ' opacity="0.2"/>') + re(-33, -62, 66, 60, 5, "#fffdf2" if op_.get("boa", true) else "#ffc9bd", t, 5.5) + li("M-33 -50 H33 M-33 -14 H33", p.cor2, 4)
		"pilhaPapel": s = el(0, -1, 28, 6, t).replace("/>", ' opacity="0.2"/>') + "".join(range(6).map(func(i): return g("translate(%s %s)" % [[-2, 3, -3, 2, 0, 4][i], -6 - i * 9], re(-22, -8, 44, 10, 1, "#ffffff", t, 3.4)))) + ci(6, -60, 7, "#e8213a", t, 3)
		"guiche":
			c = Rect2(-40, -110, 80, 118)
			s = re(-32, -46, 64, 44, 3, p.cor2, t, 5) + re(-32, -96, 64, 50, 3, "#d5f1fb", t, 5) + li("M-14 -94 V-48 M0 -94 V-48 M14 -94 V-48", t, 3.4) + re(-36, -106, 72, 14, 3, p.cor1, t, 4.5)
		"grade": s = li("M-26 0 V-78 M-9 0 V-78 M9 0 V-78 M26 0 V-78 M-32 -78 H32 M-32 -10 H32", t, 9) + li("M-26 0 V-78 M-9 0 V-78 M9 0 V-78 M26 0 V-78 M-32 -78 H32 M-32 -10 H32", "#a9b6d6", 3.4)
		"beliche": s = re(-29, -78, 58, 76, 3, "none", t, 6) + re(-26, -34, 52, 18, 5, p.cor3, t, 4.5) + re(-26, -68, 52, 18, 5, p.cor1, t, 4.5) + re(-24, -72, 18, 11, 4, "#ffffff", t, 3) + re(-24, -38, 18, 11, 4, "#ffffff", t, 3)
		"abajur": s = el(0, -1, 16, 5, t).replace("/>", ' opacity="0.2"/>') + op(0.35, ci(0, -58, 30, p.cor2)) + li("M0 -4 V-44", t, 8) + li("M0 -4 V-44", p.cor2, 3) + fora("M-24 -42 L-14 -70 H14 L24 -42 Z", p.cor1, t, 5, 0, 0) + li("M-20 -42 v7 M-10 -42 v7 M0 -42 v7 M10 -42 v7 M20 -42 v7", p.cor2, 3)
		"plaquinha": s = li("M0 0 V-34", t, 8) + re(-30, -66, 60, 34, 5, "#2a0d30", t, 5) + li("M-14 -58 Q-23 -49 -14 -40 M14 -58 Q23 -49 14 -40", p.cor1, 5)
		"penteadeira": s = re(-28, -34, 56, 32, 3, p.cor2, t, 5) + li("M-10 -20 h20", t, 4) + el(0, -60, 21, 25, p.cor1, t, 5) + el(0, -60, 14, 18, "#e6f8ff", t, 3) + li("M-5 -56 L4 -70", "#9ed9ef", 4)
		"sapato": s = fora("M-20 -8 V-34 H-4 V-24 Q18 -22 22 -8 Z", "#8a4a1e", t, 5, 0, 0) + li("M-22 -5 H24", t, 6) + el(-12, -36, 9, 4, "#ffd98a", t, 3.4)
		"sino": s = li("M-22 0 V-70 H22 V0", t, 8) + li("M-22 0 V-70 H22 V0", p.cor2, 3) + fora("M-14 -26 Q-14 -58 0 -58 Q14 -58 14 -26 L19 -20 H-19 Z", p.cor2, t, 5, 0, 0) + ci(0, -17, 5, t)
		"corda": s = li("M0 0 V-84", t, 9) + li("M0 0 V-84", "#e9b872", 4) + el(0, -6, 12, 6, "#e9b872", t, 4)
		"forca": c = Rect2(-120, -40, 240, 50); s = re(-112, -30, 224, 30, 3, p.cor2, t, 5) + "".join(range(6).map(func(i): return li("M%d -30 V0" % (-76 + i * 38), t, 3.4)))
		# ---------- o Crivo ----------
		"lote": s = li("M-14 0 V-30 M14 0 V-30", t, 7) + re(-26, -56, 52, 30, 2, "#fffdf2", t, 4.5)
		"loteUm":
			c = Rect2(-150, -130, 300, 140)
			s = li("M-128 -4 V-112 H128 V-4 H40 M-128 -4 H-40", t, 9) + li("M-128 -4 V-112 H128 V-4 H40 M-128 -4 H-40", "#a9b6d6", 4) + li("M-70 -4 V-60 H-128 M70 -112 V-52", t, 6, 'stroke-dasharray="3 12"') + li("M-108 -20 q6 -14 2 -24 M-100 -20 q8 -8 10 -18 M96 -18 q-6 -14 0 -26 M104 -18 q2 -12 10 -18", "#2f9c95", 5)
		"correio": s = li("M0 0 V-36", t, 9) + li("M0 -2 V-34", p.cor2, 4) + fora("M-24 -34 V-54 Q-24 -68 -10 -68 H12 Q26 -68 26 -54 V-34 Z", p.cor1, t, 5, 0, 0) + li("M-14 -52 H14", t, 6) + li("M26 -56 V-76 h10 v8 h-10", t, 4)
		"caminhao":
			c = Rect2(-170, -150, 340, 162)
			s = el(0, -2, 150, 11, t).replace("/>", ' opacity="0.2"/>') + re(-150, -122, 200, 96, 5, "#7d89a8", t, 6) + li("M-128 -112 V-42 M-100 -112 V-42 M-72 -112 V-42 M-44 -112 V-42 M-16 -112 V-42 M12 -112 V-42 M34 -112 V-42", t, 7) + fora("M54 -26 V-98 H108 L140 -60 V-26 Z", "#c6d2ea", t, 6, 0, 0) + fo("M66 -88 H102 L122 -62 H66 Z", "#d5f1fb", t, 4.5) + "".join([-104, 96].map(func(x): return ci(x, -18, 21, "#263a7a", t, 5) + ci(x, -18, 8, "#c6d2ea", t, 3.4))) + re(-150, -146, 200, 22, 3, "#fffdf2", t, 4.5) + li("M-136 -135 H-60 M-48 -135 H-20 M-8 -135 H34", t, 5)
		"roleta":
			c = Rect2(-66, -96, 132, 104)
			s = el(0, 0, 50, 10, t).replace("/>", ' opacity="0.2"/>') + re(-14, -34, 28, 34, 3, p.cor2, t, 5) + el(0, -46, 60, 34, p.cor2, t, 5.5) + el(0, -48, 48, 26, t) + "".join(range(12).map(func(i): return fo("M0 -48 L%s %s L%s %s Z" % [cos(i * TAU / 12) * 45, -48 + sin(i * TAU / 12) * 24, cos((i + 1) * TAU / 12) * 45, -48 + sin((i + 1) * TAU / 12) * 24], "#e8213a" if i % 2 else "#20243c", t, 1.6))) + el(0, -48, 17, 9, p.cor2, t, 4) + li("M0 -50 V-64", t, 6) + ci(0, -66, 5, "#ffffff", t, 3) + ci(30, -56, 4.6, "#ffffff", t, 2.6)
		"mesaJogo":
			c = Rect2(-62, -76, 124, 84)
			s = el(0, -1, 48, 9, t).replace("/>", ' opacity="0.2"/>') + li("M-26 -22 V0 M26 -22 V0", t, 9) + el(0, -36, 56, 25, p.cor2, t, 5) + el(0, -38, 47, 19, "#1f9e6d", t, 3.4) + g("translate(-20 -42) rotate(-14)", re(-6, -8, 12, 17, 1, "#ffffff", t, 2.6)) + g("translate(-6 -34) rotate(8)", re(-6, -8, 12, 17, 1, "#ffffff", t, 2.6)) + ci(16, -34, 6, "#e8213a", t, 2.6) + ci(18, -40, 6, "#ffffff", t, 2.6) + ci(30, -40, 6, "#20243c", t, 2.6)
		"bateria":
			c = Rect2(-84, -112, 168, 120)
			s = el(0, 0, 66, 11, t).replace("/>", ' opacity="0.2"/>') + li("M-58 0 V-78 M58 0 V-84", t, 5) + el(-58, -80, 25, 7, "#ffd23f", t, 4) + el(58, -86, 25, 7, "#ffd23f", t, 4) + ci(0, -34, 33, p.cor1, t, 5.5) + ci(0, -34, 25, "#fffdf2", t, 3.4) + re(-44, -76, 34, 22, 4, p.cor3, t, 5) + re(10, -76, 34, 22, 4, p.cor3, t, 5) + el(-27, -76, 17, 5, "#ffffff", t, 3.4) + el(27, -76, 17, 5, "#ffffff", t, 3.4)
		"microfonePe": s = el(0, -2, 16, 5, t) + li("M0 -4 V-66", t, 7) + li("M0 -6 V-64", "#a9b6d6", 2.6) + ci(0, -73, 10, "#dfe6f7", t, 4) + li("M-7 -75 H7 M0 -82 V-66", t, 2)
		"garrafas": s = re(-31, -76, 62, 74, 3, "#8a4a1e", t, 4.5) + li("M-31 -40 H31", t, 4.5) + "".join(range(8).map(func(i): return g("translate(%s %s)" % [-21 + (i % 4) * 14, -42 - (0 if i > 3 else -36)], fo("M-5 0 V-16 L-2 -20 V-28 H2 V-20 L5 -16 V0 Z", [p.cor1, p.cor2, p.cor3, "#ffffff"][(i * 3) % 4], t, 2.6))))
		"livrao": s = el(0, -1, 26, 6, t).replace("/>", ' opacity="0.2"/>') + fo("M-7 0 L-4 -30 H4 L7 0 Z", p.cor2, t, 4.5) + fora("M0 -34 Q-18 -46 -36 -38 V-62 Q-18 -70 0 -58 Q18 -70 36 -62 V-38 Q18 -46 0 -34 Z", "#fffdf2", t, 5, 0, 0) + li("M0 -58 V-35 M-28 -54 H-9 M-28 -47 H-14 M9 -54 H28 M9 -47 H22", t, 2.8)
		"fichario":
			c = Rect2(-40, -106, 80, 114)
			s = re(-30, -92, 60, 90, 3, p.cor3, t, 5) + "".join(range(4).map(func(i): return re(-24, -87 + i * 21, 48, 17, 2, "#ffffff", t, 3) + li("M-6 %s h12" % (-78 + i * 21), t, 4)))
		"lanterna":
			var on: bool = op_.get("acesa", true)
			s = (op(0.4, ci(0, -40, 36, p.cor2)) if on else "") + li("M-14 -64 Q0 -84 14 -64", t, 5) + re(-17, -64, 34, 46, 5, "#ffe58a" if on else "#5b5570", t, 5) + re(-20, -20, 40, 10, 2, p.cor1, t, 4.5) + (fora("M0 -26 C-12 -30 -8 -44 0 -54 C8 -44 12 -30 0 -26 Z", "#ff9d1f", t, 3, 0, 0) if on else li("M0 -26 V-32", t, 4))
		"novelo": s = el(0, -1, 26, 6, t).replace("/>", ' opacity="0.2"/>') + ci(0, -24, 24, cor, t, 5) + li("M-18 -34 Q0 -20 20 -36 M-22 -22 Q0 -8 22 -24 M-8 -46 Q-20 -24 -4 -2 M8 -46 Q22 -24 8 -2", t, 2.8) + li("M20 -10 Q36 -2 30 4", t, 6) + li("M20 -10 Q36 -2 30 4", cor, 2.6)
		"balanco":
			c = Rect2(-40, -106, 80, 114)
			s = li("M-30 -6 Q0 8 30 -6", t, 9) + li("M-30 -6 Q0 8 30 -6", p.cor2, 4) + li("M-18 -2 L-14 -30 M18 -2 L14 -30", t, 7) + re(-21, -36, 42, 12, 4, p.cor2, t, 4.5) + fora("M-19 -36 L-23 -84 Q0 -96 23 -84 L19 -36 Z", p.cor1, t, 5, 0, 0) + li("M-9 -40 L-11 -80 M0 -40 V-84 M9 -40 L11 -80", t, 3)
		"muroQuebrado":
			c = Rect2(-110, -140, 220, 150)
			s = fo("M-96 0 V-120 H96 V0 H58 L66 -34 L44 -48 L52 -84 L20 -78 L4 -98 L-18 -76 L-46 -82 L-40 -46 L-62 -30 L-54 0 Z", "#aab8d8", t, 6) + fo("M-54 0 L-62 -30 L-40 -46 L-46 -82 L-18 -76 L4 -98 L20 -78 L52 -84 L44 -48 L66 -34 L58 0 Z", t) + fo("M-60 2 L-44 -12 L-30 4 Z M24 4 L40 -14 L62 2 Z M-14 6 L0 -8 L14 6 Z", "#c6d2ea", t, 4) + li("M-96 -84 H-52 M96 -58 H70 M-96 -44 H-66 M60 -100 V-120", t, 4)
		"espelhoCoberto":
			c = Rect2(-40, -106, 80, 114)
			s = li("M-20 0 V-10 M20 0 V-10", t, 7) + fora("M-26 -8 Q-30 -60 -22 -88 Q0 -104 22 -88 Q30 -60 26 -8 Q14 -16 8 -6 Q0 -16 -8 -6 Q-16 -16 -26 -8 Z", "#ffffff", t, 5, 0, 0) + li("M-12 -80 Q-16 -46 -12 -20 M4 -86 Q0 -50 6 -18 M16 -80 Q20 -46 16 -20", "#c3cbdf", 3.4)
		"listaPrimos":
			c = Rect2(-40, -106, 80, 114)
			s = re(-24, -92, 48, 64, 2, "#c3cbdf", t, 4.5) + re(-19, -87, 38, 54, 0, "#fffdf2", t, 2.6) + "".join(range(5).map(func(i): return li("M-12 %s h%s" % [-80 + i * 10, [18, 24, 14, 22, 9][i]], t, 2.8)))
		"gaveteiro": s = re(-28, -56, 56, 54, 3, p.cor2, t, 5) + li("M-28 -30 H28", t, 4) + ci(0, -43, 4, t) + ci(0, -16, 4, t) + (re(-24, -34, 48, 12, 2, "#fffdf2", t, 3.4) if op_.get("aberta", false) else "")
		"alavanca": s = re(-20, -16, 40, 15, 3, "#8fa0c6", t, 4.5) + (li("M0 -14 L-20 -50", t, 9) + ci(-21, -53, 8, p.cor3, t, 4) if op_.get("puxada", false) else li("M0 -14 L20 -50", t, 9) + ci(21, -53, 8, p.cor1, t, 4))
		"barraco":
			c = Rect2(-80, -130, 160, 140)
			s = fo("M-64 0 V-74 H60 V0 Z", "#c98f5e", t, 5) + li("M-44 0 V-74 M-22 0 V-74 M40 0 V-74", t, 3) + fo("M-76 -70 L-60 -104 H70 L74 -70 Z", "#8fa0c6", t, 5) + li("M-46 -72 L-36 -102 M-20 -72 L-14 -102 M8 -72 L10 -102 M34 -72 L32 -102", t, 3) + re(-6, -50, 30, 50, 1, t) + re(-58, -52, 22, 20, 1, "#ffe58a", t, 4)
		"vassouras": s = el(0, -1, 30, 5, t).replace("/>", ' opacity="0.2"/>') + "".join(range(5).map(func(i): return g("translate(%d 0) rotate(%d)" % [-22 + i * 11, -7 + i * 4], li("M0 -14 V-84", t, 7.5) + li("M0 -16 V-82", [p.cor2, "#c98a4b", p.cor2, "#e9b872", "#c98a4b"][i], 3) + fora("M-7 -22 H7 L10 0 H-10 Z", "#e9b872", t, 4) + li("M-5 -8 v6 M0 -10 v8 M5 -8 v6", t, 2.2))))
		"caixaSapato":
			s = el(0, -1, 28, 6, t).replace("/>", ' opacity="0.2"/>') + re(-26, -24, 52, 22, 3, p.cor2, t, 4.5) + re(-20, -46, 40, 22, 2, "#b8743a", t, 4.5) + re(-23, -54, 46, 11, 2, "#d99a55", t, 4.5) + "".join([-14, -5, 5, 14].map(func(x): return ci(x, -48.5, 2, t)))
			s += op(0.28, fo("M-27 -24 V-52 Q-27 -80 0 -80 Q27 -80 27 -52 V-24 Z", "#e6f8ff")) + li("M-27 -24 V-52 Q-27 -80 0 -80 Q27 -80 27 -52 V-24", t, 4) + li("M-18 -52 Q-17 -68 -6 -72", "#ffffff", 4)
		"arroz": s = "".join([[-16, -6, 20], [-6, -13, -30], [5, -4, 50], [13, -11, 10], [-2, -1, -15], [19, -3, 70], [-12, -1, 40]].map(func(q): return g("translate(%s %s) rotate(%s)" % q, el(0, 0, 4.4, 2.1, "#ffffff", t, 1.8))))
		"retratoAntigo": # alguém de coque, pequeno demais para se ler o número
			s = re(-22, -70, 44, 54, 2, p.cor2, t, 4.5) + re(-16, -64, 32, 42, 1, "#efe6d2", t, 3) + ci(0, -54, 5, "#e3e6f2", t, 2.6) + fora("M-9 -24 V-40 Q-9 -50 0 -50 Q9 -50 9 -40 V-24 Z", "#cdb9a0", t, 2.6) + ci(-3.5, -41, 1.6, t) + ci(3.5, -41, 1.6, t) + li("M0 -78 V-70", t, 3)
		"retrato91":
			s = re(-22, -70, 44, 54, 2, p.cor2, t, 4.5) + re(-16, -64, 32, 42, 1, "#e6f0fb", t, 3) + g("translate(-12 -61) scale(0.2)", li(GLIFOS["9"][0], t, 24) + g("translate(62 0)", li(GLIFOS["1"][0], t, 24))) + ci(-9, -30, 4.5, "#ffffff", t, 2.6) + ci(9, -30, 4.5, "#ffffff", t, 2.6) + li("M0 -78 V-70", t, 3)
		"retratoVirado": s = re(-22, -66, 44, 50, 2, "#a5764a", t, 4.5) + li("M-22 -66 L22 -16 M22 -66 L-22 -16", t, 2.6) + fora("M-6 -40 H6 L12 -14 H-12 Z", "#c98a4b", t, 3.4)
		"plateia":
			c = Rect2(-40, -70, 80, 78); s = "".join([[-16, -30], [14, -34], [-2, -14]].map(func(q): return ci(q[0], q[1] - 12, 11, "#1c1230", p.parede, 3) + fo("M%s %s q-15 2 -15 20 h32 q0 -18 -15 -20 Z" % [q[0], q[1]], "#1c1230", p.parede, 3) + ci(q[0] - 4, q[1] - 13, 2.4, "#fff6da") + ci(q[0] + 4, q[1] - 13, 2.4, "#fff6da")))
		"cerca": s = li("M0 0 V-32", "#fff", 14) + li("M0 0 V-32", t, 9) + li("M0 -4 V-29", p.cor2, 4)
		"vidraca":
			c = Rect2(-44, -110, 88, 118)
			s = re(-32, -102, 64, 104, 4, p.cor2, t, 5) + re(-23, -93, 46, 90, 2, "#e6f8ff", t, 3.6) + li("M-14 -52 L4 -82 M-14 -28 L14 -74", "#9ed9ef", 5) + li("M-9 -44 H9 M-9 -34 H9", t, 5)
		"portao":
			c = Rect2(-44, -96, 88, 104)
			s = li("M-29 0 V-78 M29 0 V-78", t, 13) + li("M-29 -3 V-76 M29 -3 V-76", p.cor2, 6) + re(-34, -92, 68, 24, 5, "#fffdf2", t, 4.5)
			if not op_.get("aberto", false): s += li("M-14 0 V-60 M0 0 V-60 M14 0 V-60 M-28 -46 H28 M-28 -16 H28", t, 7) + li("M-14 0 V-60 M0 0 V-60 M14 0 V-60", "#c6d2ea", 2.6)
		# Abaixo de Zero
		"lanternaEscura": s = op(0.3, ci(0, -27, 30, "#0b0f24")) + op(0.3, ci(0, -27, 19, "#0b0f24")) + li("M-9 -45 Q0 -60 9 -45", t, 4) + re(-12, -46, 24, 7, 2, "#8fa0c6", t, 3.6) + re(-9.5, -39, 19, 25, 3, "#0b0f24", t, 4) + re(-13, -14, 26, 8, 2, "#8fa0c6", t, 3.6) + li("M-4 -33 v10", "#3d4a86", 3)
		"posteEscuro":
			c = Rect2(-46, -130, 92, 138)
			s = el(0, -1, 17, 5, t).replace("/>", ' opacity="0.2"/>') + op(0.28, ci(0, -97, 42, "#0b0f24")) + op(0.34, ci(0, -97, 27, "#0b0f24")) + li("M0 -2 V-82", t, 10) + li("M0 -6 V-80", "#8fa0c6", 3.6) + re(-9, -7, 18, 8, 3, t) + fo("M-13 -84 L-9 -108 H9 L13 -84 Z", "#0b0f24", t, 4.5) + li("M-13 -110 H13 M0 -110 V-117", t, 5) + li("M-4 -102 v12", "#3d4a86", 3)
		"zeradoGelo":
			c = Rect2(-50, -132, 100, 142); var k: int = int(op_.get("v", 0)) % 3
			var gelo: String = ["M-32 0 L-38 -66 L-18 -116 L14 -122 L36 -70 L32 0 Z", "M-36 0 L-30 -84 L-6 -124 L26 -104 L38 -52 L30 0 Z", "M-30 0 L-40 -50 L-24 -108 L8 -126 L32 -92 L36 0 Z"][k]
			s = el(0, -2, 42, 9, t).replace("/>", ' opacity="0.18"/>') + fora(gelo, "#e4f6fd", t, 4.5, 2, 2)
			s += op(0.62, g("translate(-15.5 -104) scale(0.52)", li(GLIFOS["0"][0], p.cor3, 30)) + li("M-6 -56 V-34 M7 -56 V-34 M-6 -34 h-6 M7 -34 h6", p.cor3, 7))
			s += ci(0, -90, 13, "#f6fdff", p.cor3, 2.6) + li("M-8 -91 h5 M3 -91 h5", t, 2.6) + li(["M-26 -60 L-20 -98 M22 -40 L26 -64", "M-22 -40 L-20 -72 M26 -50 L20 -92", "M-28 -44 L-22 -84 M24 -30 L24 -70"][k], "#ffffff", 4) + fo("M-38 0 Q-30 -12 -16 -8 Q0 -16 14 -8 Q30 -12 38 0 Z", "#f3fbff", t, 3.6)
		"guiche":
			c = Rect2(-48, -116, 96, 124)
			s = re(-36, -106, 72, 104, 3, p.cor2, t, 5) + re(-27, -96, 54, 46, 2, "#e6f8ff", t, 3.6) + li("M-14 -96 V-50 M0 -96 V-50 M14 -96 V-50", t, 3.6) + re(-11, -58, 22, 9, 3, t) + re(-41, -48, 82, 10, 2, "#ffffff", t, 4) + re(-20, -30, 40, 17, 2, "#fffdf2", t, 3) + li("M-13 -24 H13 M-13 -19 H5", t, 2.4) + ci(26, -98, 5, p.cor1, t, 3)
		"senha": s = el(0, -1, 15, 4, t).replace("/>", ' opacity="0.2"/>') + li("M0 0 V-42", t, 9) + li("M0 -3 V-40", "#8fa0c6", 3.6) + fo("M-6 -42 H6 V-25 L3 -28 L0 -25 L-3 -28 L-6 -25 Z", "#fffdf2", t, 3) + fora("M-15 -70 H15 V-42 H-15 Z", p.cor1, t, 4.5, 2, 2) + li("M-6 -61 H6 M-6 -54 H2", "#ffffff", 3.4)
		"prego":
			c = Rect2(-48, -116, 96, 124)
			s = li("M-38 -104 H38", t, 8) + li("M-38 -104 H38", "#c08a3a", 3.4) + li("M-24 -104 V-88 M2 -104 V-92 M26 -104 V-90", t, 2.6) + ci(-24, -104, 3, t) + ci(2, -104, 3, t) + ci(26, -104, 3, t)
			s += g("translate(-24 -60) scale(0.62)", re(-4, -46, 9, 40, 3, "#8a4a1e", t) + el(0, 2, 15, 13, "#d9772f", t) + el(0, 22, 21, 18, "#d9772f", t) + ci(0, 12, 5, t))
			s += fo("M-6 -92 H10 L12 -44 L2 -40 L-8 -44 Z", "#f2a93b", t, 3.6) + li("M-6 -80 H11 M-7 -66 H11 M-7 -54 H12", "#e8213a", 3.4)
			s += ci(26, -76, 12, "#fffdf2", t, 4) + li("M26 -76 V-83 M26 -76 h5", t, 2.6) + "".join([[-34, -26], [-2, -30], [20, -56]].map(func(q): return g("translate(%s %s) rotate(-8)" % q, re(0, 0, 15, 10, 1, "#fffdf2", t, 2.4) + li("M3 5 h8", "#e8213a", 2))))
		"carrinhoSorvete":
			c = Rect2(-64, -122, 128, 130)
			s = el(0, -1, 46, 7, t).replace("/>", ' opacity="0.2"/>') + li("M-30 -50 V-96", t, 6) + fo("M-58 -92 Q-30 -124 -2 -92 Z", "#ffffff", t, 4.5) + fo("M-44 -92 Q-37 -112 -30 -117 Q-23 -112 -16 -92 Z", p.cor1, t, 3) + fora("M-44 -54 H44 V-14 Q44 -8 38 -8 H-38 Q-44 -8 -44 -14 Z", "#ffffff", t, 5, 2, 2) + li("M-44 -42 H44", p.cor1, 6) + li("M44 -46 H58 V-30", t, 6)
			s += ci(-24, -9, 12, "#c6d2ea", t, 4.5) + ci(-24, -9, 3.4, t) + ci(24, -9, 12, "#c6d2ea", t, 4.5) + ci(24, -9, 3.4, t) + g("translate(16 -30)", fo("M-7 0 H7 L0 16 Z", "#e9b872", t, 2.6) + ci(0, -5, 8, "#ff9db8", t, 3))
		"cofre":
			s = el(0, -1, 34, 6, t).replace("/>", ' opacity="0.2"/>') + re(-25, -8, 12, 8, 2, t) + re(13, -8, 12, 8, 2, t) + fora("M-31 -68 H31 V-6 H-31 Z", "#6f7c9e", t, 5, 2, 2)
			if op_.get("aberto", false): s += re(-24, -61, 48, 48, 2, "#10142a", t, 3.6) + g("rotate(-6)", re(-10, -38, 22, 16, 1, "#fffdf2", t, 3) + li("M-5 -32 H7 M-5 -27 H3", t, 2)) + fo("M24 -61 L42 -70 V-4 L24 -13 Z", "#8fa0c6", t, 4)
			else: s += re(-24, -61, 48, 48, 3, "#8fa0c6", t, 3.6) + ci(-3, -37, 12, "#c6d2ea", t, 4) + li("M-3 -49 V-25 M-15 -37 H9", t, 2.6) + ci(-3, -37, 3.4, t) + li("M16 -46 V-28", t, 6) + ci(-19, -56, 2.4, t) + ci(19, -56, 2.4, t) + ci(-19, -18, 2.4, t) + ci(19, -18, 2.4, t)
		"pulpito": s = el(0, -1, 28, 6, t).replace("/>", ' opacity="0.2"/>') + fo("M-21 0 L-17 -48 H17 L21 0 Z", p.cor2, t, 4.5) + li("M-9 -8 L-7 -40 M9 -8 L7 -40", t, 3) + fora("M-29 -64 H29 L25 -46 H-25 Z", p.cor1, t, 4.5, 2, 2) + re(-8, -72, 16, 8, 3, "#8a4a1e", t, 3.6) + ci(0, -24, 7, "#ffd23f", t, 3)
		"cartasColadas":
			c = Rect2(-48, -116, 96, 124)
			s = re(-38, -106, 76, 86, 2, "#b8a078", t, 5)
			for i in 7:
				var q: Array = [[-22, -90, -8], [8, -94, 5], [-14, -64, 4], [16, -66, -10], [-24, -42, -4], [0, -40, 9], [22, -40, -3]][i]
				s += g("translate(%s %s) rotate(%s)" % q, fo("M-12 -9 H9 L12 -5 V7 L8 9 H-10 L-12 5 Z", "#fffdf2", "#5a3a22", 3) + li("M-7 -3 H6 M-7 2 H2", t, 2) + fo("M9 -9 L12 -5 L12 -9 Z M-12 5 L-10 9 H-12 Z", "#2a1a12"))
			s += li("M-30 -78 H30 M-30 -52 H30", "#e8213a", 1.6, 'stroke-dasharray="3 5"')
		"riscoGiz":
			c = Rect2(-40, -72, 80, 80)
			var d := "M-32 -32 q8 -3 16 0 t16 0 t16 0 t16 0" if op_.get("deitado", false) else "M0 -64 q-3 8 0 16 t0 16 t0 16 t0 16"
			s = op(0.35, li(d, "#ffffff", 13)) + li(d, "#ffffff", 5.5) + op(0.8, li(d, "#ffffff", 9, 'stroke-dasharray="1 9"'))
		"cinza": s = el(2, -1, 32, 6, t).replace("/>", ' opacity="0.16"/>') + fora("M-30 -1 Q-28 -22 -8 -27 Q16 -32 30 -1 Z", "#dcdee6", t, 4.5, 2, 2) + li("M-16 -9 q5 -6 11 -6 M4 -16 q6 -2 10 4", "#ffffff", 3.4) + g("translate(-9 -24) rotate(-14)", fo("M-7 -5 H6 L8 4 H-5 Z", "#fffdf2", "#5a3a22", 2.4) + li("M-3 -1 H4", t, 1.8)) + g("translate(15 -8) rotate(20)", fo("M-6 -4 H5 L6 4 H-6 Z", "#fffdf2", "#5a3a22", 2.4) + li("M-3 0 H3", t, 1.8)) + ci(-20, -6, 1.8, "#2a1a12") + ci(2, -6, 1.6, "#2a1a12") + ci(22, -3, 1.8, "#2a1a12")
		"buracoGelo":
			c = Rect2(-60, -70, 120, 82)
			s = li("M-34 -42 L-52 -54 M30 -46 L48 -60 M40 -16 L56 -8 M-40 -12 L-56 -2 M0 -52 L4 -66", t, 2.6) + fo("M-38 -30 L-30 -46 L-10 -42 L2 -52 L22 -44 L36 -46 L42 -28 L34 -12 L40 -4 L16 -2 L4 -8 L-18 -2 L-34 -8 Z", "#f3fbff", t, 4.5) + fo("M-28 -28 L-22 -38 L-8 -34 L4 -42 L20 -36 L30 -36 L32 -26 L26 -16 L12 -10 L2 -14 L-14 -10 L-26 -16 Z", p.agua, t, 4) + li("M-14 -26 q5 -4 10 0 t10 0 M6 -20 q4 -3 8 0", Color(p.agua).lightened(0.4).to_html(false).insert(0, "#"), 2.8) + g("rotate(12 14 -28)", fo("M8 -31 H22 L20 -24 H10 Z", "#f3fbff", t, 2.6))
		_: s = re(-24, -48, 48, 48, 4, "#ff00ff", t)
	return { "tex": svg("obj %s %s %s %s" % [nome, t, cor, op_], s, c), "pe": c.position }

## Fachada com w × h casas; porta na coluna p (contada em casas). O pé é o canto de baixo à esquerda.
static func casa(w: int, h: int, cor: String, p: Dictionary, porta: int, velha: bool) -> Dictionary:
	var t: String = p.tinta; var L := w * 64.0; var A := h * 64.0
	var pa := 100.0; var s := ""
	s += re(8, -pa, L - 16, pa - 3, 3, "#ffffff", t, 5)
	s += op(0.35, li("M12 -12 H%s M12 -%s H%s" % [L - 12, pa - 40, L - 12], cor, 5))
	# telhado: faixas de telha com a cor fora de registro
	var telha := "M-2 -%s L26 -%s H%s L%s -%s Z" % [pa - 8, A + 18, L - 26, L + 2, pa - 8]
	s += fora(telha, cor, t, 5.5, 4, 4)
	var n := int((A - pa + 26) / 24)
	for i in n:
		var y := -(pa - 8) - (i + 1) * (A - pa + 26) / (n + 1); var k := (i + 1.0) / (n + 1) * 28
		s += op(0.55, li("M%s %s H%s" % [-2 + k + 5, y, L + 2 - k - 5], t, 3))
		for x in range(int(24 + (i % 2) * 20), int(L - 20), 40): s += op(0.55, li("M%s %s v11" % [x, y], t, 3))
	# chaminé, janelas e porta
	if not velha: s += re(L * 0.72, -A - 34, 26, 34, 2, "#ffffff", t, 5) + re(L * 0.72 - 4, -A - 40, 34, 11, 3, cor, t, 5)
	else: s += fo("M%s -%s l22 10 l-8 14 l20 8 l-36 6 z" % [L * 0.3, A - 14], t)
	for x in w:
		if x == porta: continue
		var X := x * 64 + 17
		if absf(x - porta) < 1 or X > L - 46 or X < 10: continue
		s += re(X, -76, 31, 34, 2, "#ffe58a" if not velha else t, t, 4.5) + li("M%s -76 v34 M%s -59 h31" % [X + 15.5, X], t, 3.4)
		if velha: s += li("M%s -80 l40 42 M%s -80 l-40 42" % [X - 5, X + 36], t, 7) + li("M%s -80 l40 42 M%s -80 l-40 42" % [X - 5, X + 36], "#b98a55", 3)
	var px := porta * 64 + 8
	s += fo("M%s -4 V-62 Q%s -84 %s -84 Q%s -84 %s -62 V-4 Z" % [px, px, px + 24, px + 48, px + 48], cor if not velha else "#8a6a4a", t, 5) + ci(px + 38, -36, 4, "#ffd23f", t, 2.4) + re(px - 7, -7, 62, 9, 3, "#c6d2ea", t, 4)
	var c := Rect2(-10, -A - 50, L + 24, A + 62)
	return { "tex": svg("casa %d %d %s %s %d %s" % [w, h, cor, t, porta, velha], s, c), "pe": c.position }

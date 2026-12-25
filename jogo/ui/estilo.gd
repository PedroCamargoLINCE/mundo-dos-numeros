class_name Estilo
## Letras, cores de tela e caixas. Tudo com cara de papel recortado e carimbo.

const TINTA := Color("#17246b")
const PAPEL := Color("#fffdf2")
const CORAL := Color("#ff5a47")
const SOL := Color("#ffc21f")
const CEU := Color("#2fb4e4")
const VERDE := Color("#1f9e6d")
const TINTA_FRACA := Color("#3d4a85") ## texto de apoio, em cima de papel
const AVISO := Color("#fff3c4") ## papel amarelado: dica, intenção, o que fazer
const FOCO := Color("#bfe9fb") ## o que está escolhido
const PERIGO := Color("#e8213a")
static var _t: Font
static var _x := {}

static func titulo() -> Font:
	if _t == null: _t = load("res://fontes/bowlby.woff2")
	return _t
static func texto(peso := 560) -> Font:
	if not _x.has(peso):
		var f := FontVariation.new()
		f.base_font = load("res://fontes/shantell.woff2")
		f.variation_opentype = { "wght": peso }
		_x[peso] = f
	return _x[peso]

static func caixa(cor := PAPEL, raio := 14, sombra := 7, borda := 5, margem := 18, tinta := TINTA) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor; s.border_color = tinta
	s.set_border_width_all(borda); s.set_corner_radius_all(raio); s.set_content_margin_all(margem)
	if sombra:
		s.shadow_color = Color(tinta, 1.0); s.shadow_size = 1; s.shadow_offset = Vector2(sombra, sombra)
	s.anti_aliasing_size = 1.2
	return s

static func rotulo(t: String, tam := 24, cor := TINTA, fonte: Font = null) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", fonte if fonte != null else texto())
	l.add_theme_font_size_override("font_size", tam); l.add_theme_color_override("font_color", cor)
	return l

## Dinheiro por extenso. Abaixo de zero é o que se deve.
static func virgulas(q: int) -> String: return "%s%d %s" % ["−" if q < 0 else "", absi(q), "vírgula" if absi(q) == 1 else "vírgulas"]

static func rico(t: String, tam := 25, cor := TINTA) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true; r.fit_content = true; r.scroll_active = false; r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_override("normal_font", texto()); r.add_theme_font_override("bold_font", texto(800))
	for k in ["normal_font_size", "bold_font_size"]: r.add_theme_font_size_override(k, tam)
	r.add_theme_color_override("default_color", cor); r.add_theme_constant_override("line_separation", 4)
	r.text = realce(t)
	return r
## *assim* vira destaque.
static func realce(t: String, cor := "#d92f1c") -> String:
	var s := t.replace("[", "[lb]"); var saida := ""; var dentro := false
	for parte in s.split("*"):
		saida += ("[b][color=%s]%s[/color][/b]" % [cor, parte]) if dentro else parte
		dentro = not dentro
	return saida

static func botao(t: String, tam := 23, cor := PAPEL) -> Button:
	var b := Button.new()
	b.text = t
	vestir_botao(b, tam, cor)
	return b
static func vestir_botao(b: Button, tam := 23, cor := PAPEL) -> void:
	b.add_theme_font_override("font", texto(680)); b.add_theme_font_size_override("font_size", tam)
	for k in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(k, TINTA)
	b.add_theme_color_override("font_disabled_color", Color(TINTA, 0.42))
	var m := 11
	b.add_theme_stylebox_override("normal", caixa(cor, 11, 4, 4, m))
	b.add_theme_stylebox_override("hover", caixa(SOL.lightened(0.35), 11, 4, 4, m))
	b.add_theme_stylebox_override("pressed", caixa(SOL, 11, 0, 4, m))
	b.add_theme_stylebox_override("disabled", caixa(cor.lerp(Color("#c9d3e8"), 0.6), 11, 0, 4, m))
	var f := caixa(SOL, 11, 4, 4, m)
	b.add_theme_stylebox_override("focus", f)
	b.focus_entered.connect(func(): Som.toque("foco"))
	b.mouse_entered.connect(func(): if not b.disabled and b.focus_mode != Control.FOCUS_NONE: b.grab_focus())
	# o foco é desenhado por cima, então o texto dele precisa ser repetido
	b.draw.connect(func():
		if b.has_focus() and not b.disabled and b.text != "":
			var fo := b.get_theme_font("font"); var h := fo.get_ascent(tam)
			var w := fo.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
			var x := (b.size.x - w) / 2 if b.alignment == HORIZONTAL_ALIGNMENT_CENTER else float(m)
			b.draw_string(fo, Vector2(x, (b.size.y + h - fo.get_descent(tam)) / 2), b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, TINTA))

static func faccao(v) -> String:
	var f := N.faccoes(v).filter(func(x): return x != "inteiros")
	return " · ".join(f.map(func(x): return N.NOME_FACCAO[x]))
const COR_FACCAO := { "primos": "#8a2be2", "pares": "#1f9e6d", "impares": "#e8552d", "quadrados": "#c08a00", "negativos": "#2456c9", "partidos": "#d6338a", "irracionais": "#00807a", "zero": "#555a70", "inteiros": "#17246b" }

## As facções de um valor, cada uma com a sua cor.
static func faccoes(v, borda := 0) -> HBoxContainer:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 6); h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for f in N.faccoes(v).filter(func(x): return x != "inteiros"): h.add_child(etiqueta_faccao(f, borda))
	return h
## Uma facção só, na cor dela. É a mesma etiqueta no painel, na fala, no caderno e no cartão de quando você muda.
static func etiqueta_faccao(f: String, borda := 0, tam := 17) -> Label:
	var l := rotulo(N.NOME_FACCAO[f], tam, Color.WHITE, texto(750)); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var s := StyleBoxFlat.new(); s.bg_color = Color(COR_FACCAO.get(f, "#17246b")); s.set_corner_radius_all(int(tam * 0.55)); s.content_margin_left = tam * 0.55; s.content_margin_right = tam * 0.55; s.content_margin_top = 0; s.content_margin_bottom = 1
	if borda: s.border_color = TINTA; s.set_border_width_all(borda); s.content_margin_top = 2; s.content_margin_bottom = 3
	l.add_theme_stylebox_override("normal", s)
	return l

## Barra de quanto: vida, experiência, o que vier. O texto vai por cima, no meio.
class Barra extends Control:
	var cheio := 1.0: set = _c
	var cor := Color("#1f9e6d")
	var texto := ""
	var perigo := 0.35 ## abaixo disto a barra fica coral; 0 desliga
	func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE
	func _c(v: float) -> void: cheio = clampf(v, 0, 1); queue_redraw()
	func _draw() -> void:
		var r := Rect2(Vector2(2, 2), size - Vector2(4, 4)); var c: Color = Color("#ff5a47") if cor == Color("#1f9e6d") and cheio < perigo else cor
		draw_rect(r, Color.WHITE); draw_rect(Rect2(r.position, Vector2(r.size.x * cheio, r.size.y)), c); draw_rect(r, Color("#17246b"), false, 3.4)
		if texto != "":
			var f := Estilo.texto(800); var tam := int(clampf(size.y - 9, 15, 19))
			var w := f.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x + 14 # uma etiqueta branca atrás do número: contorno em letra pequena vira borrão em cima da cor
			draw_rect(Rect2((size.x - w) / 2, 4.5, w, size.y - 9), Color.WHITE)
			draw_string(f, Vector2(0, size.y / 2 + tam * 0.36), texto, HORIZONTAL_ALIGNMENT_CENTER, size.x, tam, Color("#17246b"))

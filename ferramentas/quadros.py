#!/usr/bin/env python3
"""Pinta as camadas das ilustrações de tela cheia (jogo/arte/quadros/*.png).
   ferramentas/quadros.py            pinta todas
   ferramentas/quadros.py vilaManha  pinta só essa
   ferramentas/quadros.py -p nome    pinta e junta as camadas numa prévia em /tmp/q_<nome>.png
Precisa de `pip install resvg-py pillow`. O traço segue docs/INTERFACE.md: contorno com a tinta da paleta,
cor chapada, preenchimento fora de registro e nenhum grão (o papel do jogo entra por cima).
Cada quadro é uma função em ferramentas/quadros/*.py que devolve as camadas, do fundo para a frente."""
import importlib, json, pathlib, re, sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
SAIDA = RAIZ / "jogo/arte/quadros"
L, A = 1280, 720          # a tela em que se desenha
SOBRA = 1.1               # cada camada tem 10% a mais em volta, para a câmera andar
PX = 3840                 # largura do arquivo

def _ler(arq, padrao):
    d = {}
    for l in (RAIZ / arq).read_text(encoding="utf-8").splitlines():
        m = re.match(padrao, l)
        if m: d[m[1]] = json.loads(m[2])
    return d
PALETAS = _ler("jogo/cena/paletas.gd", r'^\t"(\w+)": (\{.*\}),$')
GLIFOS = _ler("jogo/cena/arte.gd", r'^\t"(.)": (\[".*\]),$')

# ---------- pedaços de SVG, com os mesmos nomes de jogo/cena/arte.gd ----------
def n(v): return f"{v:.2f}".rstrip("0").rstrip(".") if isinstance(v, float) else str(v)
def li(d, cor, w, extra=""): return f'<path d="{d}" stroke="{cor}" stroke-width="{n(w)}" {extra}/>'
def _t(tinta, w): return f' stroke="{tinta}" stroke-width="{n(w)}"' if tinta else ""
def fo(d, cor, tinta="", w=5.0): return f'<path d="{d}" fill="{cor}"{_t(tinta, w)}/>'
def ci(x, y, r, cor, tinta="", w=5.0): return f'<circle cx="{n(x)}" cy="{n(y)}" r="{n(r)}" fill="{cor}"{_t(tinta, w)}/>'
def el(x, y, a, b, cor, tinta="", w=5.0): return f'<ellipse cx="{n(x)}" cy="{n(y)}" rx="{n(a)}" ry="{n(b)}" fill="{cor}"{_t(tinta, w)}/>'
def re_(x, y, w, h, r, cor, tinta="", tw=5.0): return f'<rect x="{n(x)}" y="{n(y)}" width="{n(w)}" height="{n(h)}" rx="{n(r)}" fill="{cor}"{_t(tinta, tw)}/>'
def g(t, corpo): return f'<g transform="{t}">{corpo}</g>'
def em(x, y, corpo, esc=1.0, gira=0.0): return g(f"translate({n(x)} {n(y)}) rotate({n(gira)}) scale({n(esc)})", corpo)
def op(o, corpo): return f'<g opacity="{n(o)}">{corpo}</g>'
def fora(d, cor, tinta, w=5.0, dx=4.0, dy=4.0): return g(f"translate({n(dx)} {n(dy)})", fo(d, cor)) + li(d, tinta, w)
def recorte(d, corpo, k=[0]):
    k[0] += 1; return f'<clipPath id="r{k[0]}"><path d="{d}"/></clipPath><g clip-path="url(#r{k[0]})">{corpo}</g>'
def pontos(d, cor, passo=9.0, r=2.2, gira=30.0, k=[0]):
    """Sombra de retícula: bolinhas de uma cor só dentro da forma."""
    k[0] += 1
    return f'<pattern id="p{k[0]}" width="{n(passo)}" height="{n(passo)}" patternUnits="userSpaceOnUse" patternTransform="rotate({n(gira)})"><circle cx="{n(passo/2)}" cy="{n(passo/2)}" r="{n(r)}" fill="{cor}"/></pattern><path d="{d}" fill="url(#p{k[0]})"/>'
def riscos(d, cor, passo=10.0, w=2.4, gira=-35.0, k=[0]):
    """Sombra de hachura."""
    k[0] += 1
    return f'<pattern id="h{k[0]}" width="{n(passo)}" height="{n(passo)}" patternUnits="userSpaceOnUse" patternTransform="rotate({n(gira)})"><rect width="{n(passo)}" height="{n(w)}" fill="{cor}"/></pattern><path d="{d}" fill="url(#h{k[0]})"/>'
def mistura(a, b, k):
    a, b = a.lstrip("#"), b.lstrip("#")
    return "#" + "".join(f"{round(int(a[i:i+2], 16) * (1 - k) + int(b[i:i+2], 16) * k):02x}" for i in (0, 2, 4))
def escuro(c, k): return mistura(c, "#000000", k)
def claro(c, k): return mistura(c, "#ffffff", k)
def glifo(s, x, y, alt, cor, w, extra=""):
    """Um algarismo com a letra do jogo. (x, y) é o canto de cima, alt a altura."""
    e = alt / 100.0; x0 = 0.0; r = ""
    for c in s:
        if c == " ": x0 += 34; continue
        q = GLIFOS.get(c) or SINAIS.get(c)
        r += g(f"translate({n(x + x0 * e)} {n(y)}) scale({n(e)})", li(q[0], cor, w / e, extra)); x0 += q[1]
    return r
SINAIS = { "+": ["M30 22 V78 M2 50 H58", 60], "×": ["M8 28 L52 72 M52 28 L8 72", 60], "=": ["M6 36 H54 M6 64 H54", 60], "÷": ["M4 50 H56 M30 24 V25 M30 75 V76", 60], ".": ["M12 88 V90", 24] }
def retangulo(x, y, w, h): return f"M{n(x)} {n(y)} h{n(w)} v{n(h)} h{n(-w)} Z"

def svg(corpo):
    sx, sy = L * (SOBRA - 1) / 2, A * (SOBRA - 1) / 2
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{PX}" height="{round(PX * A / L)}" viewBox="{n(-sx)} {n(-sy)} {n(L * SOBRA)} {n(A * SOBRA)}">'
            f'<g fill="none" stroke-linecap="round" stroke-linejoin="round">{corpo}</g></svg>')
TELA = (-L * (SOBRA - 1) / 2, -A * (SOBRA - 1) / 2, L * SOBRA, A * SOBRA)   # x, y, largura, altura com a sobra
def tudo(cor): return re_(TELA[0] - 2, TELA[1] - 2, TELA[2] + 4, TELA[3] + 4, 0, cor)

def pintar(nome, previa=False):
    import resvg_py
    mod = importlib.import_module("quadros_" + ARQUIVO[nome]); camadas = getattr(mod, nome)()
    SAIDA.mkdir(parents=True, exist_ok=True); arqs = []
    for i, c in enumerate(camadas):
        arq = SAIDA / f"{nome}_{i}.png"; arq.write_bytes(bytes(resvg_py.svg_to_bytes(svg_string=svg(c)))); arqs.append(arq)
    for velho in SAIDA.glob(f"{nome}_*.png"):
        if velho not in arqs: velho.unlink()
    print(nome, len(camadas), "camadas,", sum(a.stat().st_size for a in arqs) // 1024, "KB")
    if previa:
        from PIL import Image
        im = Image.new("RGBA", (1408, 792), (20, 20, 40, 255))
        for a in arqs: im.alpha_composite(Image.open(a).convert("RGBA").resize((1408, 792), Image.LANCZOS))
        im.convert("RGB").save(f"/tmp/q_{nome}.png")

ARQUIVO = {}
def _achar():
    pasta = pathlib.Path(__file__).resolve().parent / "quadros"; sys.path.insert(0, str(pasta))
    for arq in sorted(pasta.glob("quadros_*.py")):
        for m in re.finditer(r"^def ([a-z]\w*)\(\):", arq.read_text(encoding="utf-8"), re.M): ARQUIVO[m[1]] = arq.stem[8:]

if __name__ == "__main__":
    sys.modules["quadros"] = sys.modules["__main__"]; _achar()
    a = sys.argv[1:]; previa = "-p" in a; a = [x for x in a if x != "-p"]
    for nome in a or ARQUIVO: pintar(nome, previa)

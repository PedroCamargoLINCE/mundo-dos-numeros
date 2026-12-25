class_name N
## Aritmética exata do mundo. Um valor é um Vector3i(n, d, r) = n/d × √r, sempre simplificado, d > 0.
## r = 1 nos racionais; r > 1 sem fator quadrado (√2, √3…); PI e E têm código próprio.
## Nada aqui sabe de tela: é testado sozinho em testes/.

const LIMITE := 9999 ## acima disso o mundo recusa a conta
const PI_ := -314
const E_ := -271
const SINAIS := ["+", "−", "×", "÷", "^", "√"]
const NOME_FACCAO := {
	"zero": "Sem facção", "partidos": "Partidos", "negativos": "Negativos", "primos": "Primos",
	"quadrados": "Quadrados", "pares": "Pares", "impares": "Ímpares", "inteiros": "Inteiros", "irracionais": "Irracionais",
}

static func mdc(a: int, b: int) -> int:
	a = absi(a); b = absi(b)
	while b != 0:
		var t := a % b
		a = b; b = t
	return maxi(a, 1)

static func fazer(n: int, d := 1, r := 1) -> Vector3i:
	assert(d != 0, "divisão por zero")
	if n == 0: return Vector3i(0, 1, 1)
	if d < 0:
		n = -n; d = -d
	if r > 1:
		var i := 2
		while i * i <= r:
			while r % (i * i) == 0:
				r = r / (i * i); n *= i
			i += 1
	var g := mdc(n, d)
	return Vector3i(n / g, d / g, r)

## Lê "3", "-4", "1/2", "√2", "3√2", "π", "e".
static func de(x) -> Vector3i:
	if x is Vector3i: return x
	if x is int: return fazer(x)
	if x is float: return fazer(int(x))
	var t := str(x).replace("−", "-").strip_edges()
	var r := 1
	for s in [["π", PI_], ["e", E_]]:
		if t.contains(s[0]):
			t = t.replace(s[0], ""); r = s[1]
	var d := 1
	if t.contains("/"):
		d = int(t.get_slice("/", 1)); t = t.get_slice("/", 0)
	if t.contains("√"):
		r = int(t.get_slice("√", 1)); t = t.get_slice("√", 0)
	var n := 1
	if t == "-": n = -1
	elif t != "": n = int(t)
	return fazer(n, d, r)

static func chave(v) -> String:
	v = de(v)
	var raiz: String = "" if v.z == 1 else ("π" if v.z == PI_ else ("e" if v.z == E_ else "√%d" % v.z))
	var s := str(v.x)
	if raiz != "":
		s = ("" if v.x == 1 else ("-" if v.x == -1 else s)) + raiz
	return s if v.y == 1 else "%s/%d" % [s, v.y]

static func texto(v) -> String: return chave(v).replace("-", "−")

static func real(v) -> float:
	v = de(v)
	var k := 1.0
	if v.z == PI_: k = PI
	elif v.z == E_: k = exp(1.0)
	elif v.z > 1: k = sqrt(float(v.z))
	return float(v.x) / v.y * k

static func inteiro(v) -> bool: v = de(v); return v.y == 1 and v.z == 1
static func racional(v) -> bool: return de(v).z == 1
static func par(v) -> bool: v = de(v); return inteiro(v) and absi(v.x) % 2 == 0
static func impar(v) -> bool: v = de(v); return inteiro(v) and absi(v.x) % 2 == 1
static func negativo(v) -> bool: return de(v).x < 0
static func zero(v) -> bool: return de(v).x == 0

static func primo(v) -> bool:
	v = de(v)
	if not inteiro(v) or v.x < 2: return false
	var i := 2
	while i * i <= v.x:
		if v.x % i == 0: return false
		i += 1
	return true

static func quadrado(v) -> bool:
	v = de(v)
	if not inteiro(v) or v.x < 1: return false
	var q := roundi(sqrt(float(v.x)))
	return q * q == v.x

static func fatores(v) -> Array[int]:
	var n := absi(de(v).x)
	var f: Array[int] = []
	var i := 2
	while i * i <= n:
		while n % i == 0:
			f.append(i); n = n / i
		i += 1
	if n > 1: f.append(n)
	return f

## Facções de um valor, da mais marcante para a mais comum.
static func faccoes(v) -> Array[String]:
	v = de(v)
	if v.x == 0: return ["zero"]
	var f: Array[String] = []
	if v.z != 1: f.append("irracionais")
	elif v.y != 1: f.append("partidos")
	if v.x < 0: f.append("negativos")
	if primo(v): f.append("primos")
	if v.x > 1 and quadrado(v): f.append("quadrados")
	if inteiro(v): f.append_array(["pares" if par(v) else "impares", "inteiros"])
	return f

static func _nao(m: String) -> Dictionary: return { "ok": false, "motivo": m }

## Faz a conta "a sinal b". Devolve { ok, valor, resto } ou { ok = false, motivo }.
## Divisão de inteiros que não fecha devolve quociente e resto, a menos que exata = true.
static func operar(a, sinal: String, b, exata := false) -> Dictionary:
	a = de(a); b = de(b)
	var n := 0; var d := 1; var r := 1
	var resto = null
	match sinal:
		"+", "−":
			if a.x != 0 and b.x != 0 and a.z != b.z:
				return _nao("Irracional não se mistura com os outros. Essa conta não termina.")
			r = b.z if a.x == 0 else a.z
			n = a.x * b.y + (b.x * a.y if sinal == "+" else -b.x * a.y)
			d = a.y * b.y
		"×":
			n = a.x * b.x; d = a.y * b.y
			if a.z == 1 or b.z == 1: r = a.z * b.z
			elif a.z > 1 and b.z > 1: r = a.z * b.z
			else: return _nao("Essa conta não termina nunca.")
		"÷":
			if b.x == 0: return _nao("Ninguém divide por zero. Foi assim que o mundo rasgou.")
			if not exata and inteiro(a) and inteiro(b) and a.x % b.x != 0:
				n = a.x / b.x
				resto = fazer(a.x - n * b.x)
			else:
				n = a.x * b.y; d = a.y * b.x
				if a.z == b.z: r = 1
				elif b.z == 1: r = a.z
				elif b.z > 1 and a.z >= 1:
					r = a.z * b.z; d *= b.z
				else: return _nao("Essa conta não termina nunca.")
		"^":
			if not inteiro(b) or absi(b.x) > 12: return _nao("Esse expoente não cabe aqui.")
			if a.x == 0 and b.x <= 0: return _nao("Zero não aguenta esse expoente.")
			var ac := fazer(1)
			for i in absi(b.x):
				var p := operar(ac, "×", a, true)
				if not p.ok: return p
				ac = p.valor
			if b.x < 0: return operar(1, "÷", ac, true)
			n = ac.x; d = ac.y; r = ac.z
		"√":
			if not inteiro(b) or b.x < 2 or b.x > 12: return _nao("O índice da raiz tem de ser 2 ou mais.")
			if a.z != 1: return _nao("Raiz de irracional? Nem eles se entendem.")
			if a.x < 0 and b.x % 2 == 0: return _nao("Raiz de negativo? Isso é imaginação sua.")
			var x := roundi(pow(absf(a.x), 1.0 / b.x)); var y := roundi(pow(a.y, 1.0 / b.x))
			if _pot(x, b.x) == absi(a.x) and _pot(y, b.x) == a.y:
				n = signi(a.x) * x; d = y
			elif b.x == 2:
				n = 1; d = a.y; r = a.x * a.y
			else: return _nao("Essa raiz não termina nunca.")
		_: return _nao("Sinal desconhecido.")
	if absi(n) > 2000000000 or absi(d) > 2000000000 or r > 2000000000: return _nao("Número grande demais para caber neste mundo.")
	var v := fazer(n, d, r)
	if absi(v.x) > LIMITE or v.y > LIMITE: return _nao("Número grande demais para caber neste mundo.")
	return { "ok": true, "valor": v, "resto": resto }

static func _pot(b: int, e: int) -> int:
	var p := 1
	for i in e: p *= b
	return p

const _U := ["zero", "um", "dois", "três", "quatro", "cinco", "seis", "sete", "oito", "nove", "dez", "onze", "doze", "treze", "catorze", "quinze", "dezesseis", "dezessete", "dezoito", "dezenove"]
const _D := ["", "", "vinte", "trinta", "quarenta", "cinquenta", "sessenta", "setenta", "oitenta", "noventa"]
const _C := ["", "cento", "duzentos", "trezentos", "quatrocentos", "quinhentos", "seiscentos", "setecentos", "oitocentos", "novecentos"]
const _P := { 2: ["meio", "meios"], 3: ["terço", "terços"], 4: ["quarto", "quartos"], 5: ["quinto", "quintos"], 6: ["sexto", "sextos"], 7: ["sétimo", "sétimos"], 8: ["oitavo", "oitavos"], 9: ["nono", "nonos"], 10: ["décimo", "décimos"] }

static func _ext(n: int) -> String:
	if n < 20: return _U[n]
	if n < 100: return _D[n / 10] + (" e " + _U[n % 10] if n % 10 else "")
	if n == 100: return "cem"
	if n < 1000: return _C[n / 100] + (" e " + _ext(n % 100) if n % 100 else "")
	var m := n / 1000; var r := n % 1000
	var liga := "" if r == 0 else (" e " if r < 100 or r % 100 == 0 else " ")
	return ("mil" if m == 1 else _ext(m) + " mil") + liga + (_ext(r) if r else "")

## O nome de um número é o seu valor por extenso: "Doze", "Menos Quatro", "Três Quartos".
static func nome(v) -> String:
	v = de(v)
	var s := _ext(absi(v.x))
	if v.z != 1:
		var raiz: String = "pi" if v.z == PI_ else ("é" if v.z == E_ else "raiz de " + _ext(v.z))
		s = raiz if absi(v.x) == 1 else s + " " + raiz
		if v.y != 1: s += " sobre " + _ext(v.y)
	elif v.y != 1:
		s += " " + (_P[v.y][0 if absi(v.x) == 1 else 1] if _P.has(v.y) else _ext(v.y) + " avos")
	if v.x < 0: s = "menos " + s
	var saida: Array[String] = []
	for p in s.split(" "): saida.append(p if p in ["e", "avos", "de", "sobre"] else p[0].to_upper() + p.substr(1))
	return " ".join(saida)

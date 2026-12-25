# confere salas de gelo: mesma regra de nucleo/gelo.gd. solidos = caracteres de chão que barram; coisas = posições ocupadas; segura = portas/gatilhos
SOLIDOS = set("#^~%| !&@/)(>$")
def passo(g, coisas, segura, a, d):
    b = (a[0]+d[0], a[1]+d[1])
    def livre(p): return 0 <= p[1] < len(g) and 0 <= p[0] < len(g[0]) and g[p[1]][p[0]] not in SOLIDOS and p not in coisas
    if not livre(b): return None
    a = b
    if a in segura: return a
    while g[a[1]][a[0]] == '-':
        b = (a[0]+d[0], a[1]+d[1])
        if not livre(b): break
        a = b
        if a in segura: break
    return a
def paradas(g, coisas, segura, de):
    visto = {de}; fila = [de]; k = 0
    while k < len(fila):
        a = fila[k]; k += 1
        if a != de and a in segura: continue
        for d in ((0,-1),(0,1),(-1,0),(1,0)):
            t = passo(g, coisas, segura, a, d)
            if t and t not in visto: visto.add(t); fila.append(t)
    return fila
def presos(g, coisas, segura, portas, de):
    r = []
    for a in paradas(g, coisas, segura, de):
        if not any(p in paradas(g, coisas, segura, a) for p in portas): r.append(a)
    return r
def caminho(g, coisas, segura, de, alvo):
    veio = {de: None}; fila = [de]; k = 0
    while k < len(fila):
        a = fila[k]; k += 1
        if a == alvo:
            r = []
            while veio[a]: r.insert(0, veio[a][1]); a = veio[a][0]
            return r
        if a != de and a in segura: continue
        for n, d in (("c",(0,-1)),("b",(0,1)),("e",(-1,0)),("d",(1,0))):
            t = passo(g, coisas, segura, a, d)
            if t and t not in veio: veio[t] = (a, n); fila.append(t)
    return None

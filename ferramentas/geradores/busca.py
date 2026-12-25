import sys, random
sys.path.insert(0,'/tmp/ger')
from gelo import *
def tenta(base, livres, n, de, alvo, portas, segura, bloco, minimo, maximo, sementes=4000, fixos=()):
    melhor=None
    for s in range(1,sementes):
        r=random.Random(s); g=[list(l) for l in base]
        for (x,y) in r.sample(livres,n): g[y][x]=bloco
        cs={(x,y) for y,l in enumerate(g) for x,c in enumerate(l) if c in fixos}
        cam=caminho(g,cs,segura,de,alvo)
        if not cam or not (minimo<=len(cam)<=maximo): continue
        if any(presos(g,cs,segura|set(portas),portas,p) for p in portas): continue
        if melhor is None or len(cam)>len(melhor[1]): melhor=(["".join(l) for l in g],cam,s)
        if len(cam)==maximo: break
    return melhor
# frigorífico
F=[
"!!!!!!!!!!!!!!!",
"!@@__V___w__@@!",
"!_____!!!!!!!!!",
"!!!!!-!!!!!!!!!",
"!-------------!",
"!-------------!",
"!-------------!",
"!-------------!",
"!-------------!",
"!-------------!",
"!-------------!",
"!!!!!!_t_!!!!!!",
"!!!!!!!s!!!!!!!",
]
liv=[(x,y) for y in range(4,11) for x in range(1,14) if not (y==10 and 6<=x<=8)]
m=tenta(F,liv,9,(7,11),(5,2),[(7,12)],{(7,12),(7,11)},'>',7,9,fixos="Vw")
print("\n".join(m[0])); print(m[1], m[2])
C=[
"!!!!!!!!!!!!!!!!!",
"!@@@__C_K_T__@@@!",
"!!!!!___z___!!!!!",
"!!!!!!!!-!!!!!!!!",
"!---------------!",
"!---------------!",
"!---------------!",
"!---------------!",
"!---------------!",
"!---------------!",
"s_--------------!",
"!!!!!!!!!!!!!!!!!",
]
liv=[(x,y) for y in range(4,11) for x in range(1,16) if not (y==10 and x<=2)]
m=tenta(C,liv,8,(1,10),(8,2),[(0,10)],{(0,10),(8,2)},'@',6,8,fixos="CKT")
print("\n".join(m[0])); print(m[1], m[2])
print("--- nevasca")
Nv=["%"*40]+["%"+"."*12+"-"*9+"."*6+"-"*7+"."*4+"%" for _ in range(10)]+["%"*40]
g=[list(l) for l in Nv]
g[5][0]='W'
for (x,y),c in {(3,2):'a',(10,8):'b',(17,3):'c',(16,8):'d',(24,5):'e',(31,6):'f',(36,2):'h',(35,5):'Z',(37,5):'7',(6,7):'u',(25,2):'x',(24,9):'y',(37,9):'v',(23,7):'i',(7,4):'%',(8,4):'%',(2,9):'%',(26,4):'%'}.items(): g[y][x]=c
base=["".join(l) for l in g]
liv=[(x,y) for y in range(1,11) for x in list(range(13,22))+list(range(28,35)) if base[y][x]=='-']
best=None
for s in range(1,6000):
    r=random.Random(s); gg=[list(l) for l in base]
    for (x0,x1) in ((13,22),(28,35)):
        for y in range(1,11):
            if any(base[y][x]!='-' for x in range(x0,x1)): continue
            gg[y][r.randrange(x0,x1)]='%'
        for k in range(2):
            x=r.randrange(x0,x1); y=r.randrange(1,11)
            if gg[y][x]=='-': gg[y][x]='%'
    cs={(x,y) for y,l in enumerate(gg) for x,c in enumerate(l) if c in "abcdefh7uxyvi"}
    seg={(0,5),(35,5)}
    cam=caminho(gg,cs,seg,(1,5),(35,5))
    if not cam: continue
    if presos(gg,cs,seg,[(0,5)],(1,5)): continue
    gelo=sum(1 for _ in cam)
    if best is None or len(cam)>len(best[1]): best=(["".join(l) for l in gg],cam,s)
print("\n".join(best[0])); print("".join(best[1]), best[2])

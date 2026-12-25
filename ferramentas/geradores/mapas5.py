import sys, random
sys.path.insert(0,'/tmp/ger')
from gelo import *
saida=["// Ato 4: Abaixo de Zero. O lago é o zero; o Vermelho, a cidade de quem deve; a Vila do Avesso, a Vila da Unidade ao contrário."]
def mapa(cab, linhas, coisas, gelo=None):
    w=len(linhas[0])
    for i,l in enumerate(linhas): assert len(l)==w, (cab[0], i, len(l), w)
    usados={c for l in linhas for c in l if c.isalnum() or ord(c)>127}
    ditos={l.split(" ",1)[0] for l in coisas.strip().split("\n")}
    assert usados==ditos, (cab[0], "na grade e sem linha:", usados-ditos, "com linha e fora da grade:", ditos-usados)
    saida.append("\n".join(["mapa "+cab[0]]+cab[1:]+["grade"]+linhas+["coisas"]+coisas.strip().split("\n")))
    if gelo:
        g=[list(l) for l in linhas]; cs={(x,y) for y,l in enumerate(g) for x,c in enumerate(l) if (c.isalnum() or ord(c)>127) and c not in gelo.get("passa","")}
        seg={(x,y) for y,l in enumerate(g) for x,c in enumerate(l) if c in gelo.get("segura","")}
        pos=lambda ch: [(x,y) for y,l in enumerate(g) for x,c in enumerate(l) if c==ch][0]
        portas=[pos(c) for c in gelo["portas"]]
        for de,para in gelo.get("prova",[]):
            a=pos(de) if isinstance(de,str) else de; b=pos(para) if isinstance(para,str) else para
            cam=caminho(g,cs,seg,a,b); assert cam, (cab[0],"sem caminho",de,para); print(cab[0],de,"->",para,"".join(cam))
        for p in portas:
            pr=presos(g,cs,seg|set(portas),portas,p); assert not pr,(cab[0],"presos",p,pr)

# ---------- Lago Zero ----------
W=38
L=['%'*W for _ in range(30)]
def ln(y,s):
    assert len(s)==W,(y,len(s)); L[y]=s
ln(1, "%%%%.........%%%%%%%%%%%%%%%%%%%%%%%%%")
ln(2, "%%....q.......%%%%%%%%%%%%%%%%%%%%%%%%")
ln(3, "%%......4.....%%%%%%%%%%%%%%%%%%%%%%%%")
for y in range(4,9): ln(y, "%%%%%%-%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%")
ln(9, "%%....g...5.....L..................c.%")
ln(10,"%%....................,..............%")
ln(11,"%%%%%%.%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%")
for y in range(12,22): ln(y, "%%"+"-"*34+"%%")
ln(22,"%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%.%%%%%%%")
ln(23,"%%.......................r....f..O.,.%")
ln(24,"%%......-------..................l...%")
ln(25,"%%......---i---.......m..............%")
ln(26,"%%......-------..p...................%")
ln(27,"%%%%%%%%%%%%%%%%%%%G%%%%%%%%%%%%%%%%%%")
ln(28,"%%%%%%%%%%%%%%%%%.....%%%%%%%%%%%%%%%%")
ln(29,"%%%%%%%%%%%%%%%%%%%S%%%%%%%%%%%%%%%%%%")
g=[list(l) for l in L]
for (x,y),c in {(6,18):'A',(19,17):'B',(31,12):'C',(12,14):'D',(26,21):'E',(9,21):'F',(32,16):'H',(18,13):'I',(3,15):'J',(28,14):'K',(15,21):'M'}.items(): g[y][x]=c
mapa(["lagoZero","nome Lago Zero","regiao abaixo","musica lago","entrar chegadaLago","base ."],["".join(l) for l in g],'''
q marca
r marca
O objeto zeradoGelo v=1 cena=zeradoOito se="abracou"
S porta vermelho N:b trilha
4 npc "Menos Quatro" cena=quatroChegada parado=1 dir=b se="!quatroDesceu"
5 npc "Menos Quatro" cena=quatroMargem parado=1 dir=b se="quatroDesceu e !tem.menosQuatro"
g gatilho cena=lagoVista se="!visto.lagoVista"
f gatilho cena=primeiraBaixa se="!visto.primeiraBaixa"
L objeto posteEscuro
l objeto posteEscuro
c item cinza item=cinza texto="Cinza de carta, com um pedaço de palavra ainda inteiro: “…*querida*…”."
i item vestigio vestigio=9 texto="Um vestígio de *9*, preso no gelo pela metade. Alguém deixou cair, ou alguém deixou aqui."
m mesa
p placa cena=placaVermelho
G portao negativo cena=portaoVermelho
A objeto zeradoGelo v=0 cena=zeradoSobrante
B objeto zeradoGelo v=1 cena=zeradoDividido
C objeto zeradoGelo v=2 cena=zeradoMadrinha
D objeto zeradoGelo v=0
E objeto zeradoGelo v=1
F objeto zeradoGelo v=2 cena=zeradoQualquer
H objeto zeradoGelo v=0
I objeto zeradoGelo v=1 cena=zeradoCama
J objeto zeradoGelo v=2
K objeto zeradoGelo v=0
M objeto zeradoGelo v=1
''', gelo={"portas":"gf","segura":"gfS","passa":"qgfS","prova":[((6,11),(30,22)),((7,25),(10,25))]})

# ---------- Vermelho ----------
W=44
L=['.'*W for _ in range(30)]
def R(x,y,w,h,c):
    for j in range(y,y+h): L[j]=L[j][:x]+c*w+L[j][x+w:]
def P(x,y,c): L[y]=L[y][:x]+c+L[y][x+1:]
R(0,0,W,1,'#'); R(0,29,W,1,'#'); R(0,0,1,30,'#'); R(W-1,0,1,30,'#')
P(22,0,'N'); R(22,1,1,1,':')
P(17,2,'P'); P(22,7,'p')
P(4,3,'H'); P(7,7,'h')
P(33,3,'F'); P(36,7,'f')
R(2,8,40,2,';')
R(14,10,17,8,';')
P(4,12,'V'); P(7,15,'v'); R(7,16,1,2,':')
P(34,12,'A'); P(36,15,'a'); R(36,16,1,2,':')
R(2,18,40,2,';')
P(43,19,'E')
R(22,20,1,9,':'); P(22,29,'S')
# casas de baixo
P(5,22,'B'); P(7,25,'b'); P(13,22,'C'); P(15,25,'c'); P(28,22,'D'); P(30,25,'d'); P(36,22,'G'); P(38,25,'g')
# praça
P(22,13,'M'); P(20,12,'(');P(24,12,'(')
P(17,11,'1'); P(27,11,'2'); P(16,15,'3'); P(28,15,'4'); P(19,16,'5'); P(25,16,'6'); P(22,16,'7')
P(15,10,'/'); P(29,10,'/'); P(15,17,'/'); P(29,17,'/')
P(31,8,'8'); P(32,8,'9')   # carrinho e sorveteiro
P(12,9,'0'); P(37,17,'k'); P(9,9,'j')
# bichos e achados
P(3,20,'w'); P(40,21,'x'); P(10,27,'y'); P(33,27,'z'); P(40,10,'u')
P(2,27,'i'); P(41,2,'o'); P(2,2,'r')
P(23,1,'n')
mapa(["vermelho","nome Vermelho","regiao vermelho","musica vermelho","entrar entrarVermelho","abrigo","juros 2","base ."],L,'''
N porta lagoZero S:c trilha chao=:
S porta vilaAvesso S:c trilha trancada=avessoAinda chao=:
E porta nevasca W:d trilha trancada=nevascaAinda chao=;
P casa 11x6 cor1 placa="PENHORES E LEILÕES"
p porta casaPenhor s:c
H casa 7x5 cor3 placa=PENSÃO
h porta pensaoVermelho s:c
F casa 7x5 cor2 placa=SORVETE
f porta frigorifico s:c trancada=frigorificoAinda
V casa 6x4 cor3 placa=-36
v porta casaViuva s:c trancada=viuvaAinda
A casa 6x4 cor2 placa=FIADO
a loja "Menos Trinta do Armazém" cena=armazem vende=pao,cafe,rapadura,gorro fiado=fiadoVermelho parado=1 chao=:
B casa 5x4 cor2 velha=1
b porta vermelho b:b trancada=casaVermelho1
C casa 5x4 cor1 velha=1
c porta vermelho c:b trancada=casaVermelho2
D casa 5x4 cor3 velha=1
d porta vermelho d:b trancada=casaVermelho3
G casa 5x4 cor1 velha=1
g porta vermelho g:b trancada=casaVermelho4
M objeto fonte cena=fonteVermelho chao=;
1 npc "Menos Mil" cena=menosMil chao=; parado=1 dir=b
2 npc "Menos Cinco" cena=menosCinco chao=; parado=1 dir=b
3 npc "Menos Treze" cena=menosTreze chao=;
4 npc "Menos Meio" cena=menosMeio chao=; parado=1 dir=e
5 npc "Menos Zero" cena=menosZero chao=;
6 npc "Menos Sessenta" cena=menosSessenta chao=;
7 objeto banco chao=;
8 objeto carrinhoSorvete cena=carrinho chao=;
9 npc "Menos Vinte" cena=menosVinteRua chao=; parado=1 dir=b se="cobrou1"
0 cartaz texto="“DEVO, NÃO NEGO. NEGO É QUEM NÃO DEVE.” Associação Comercial do Vermelho." chao=;
j cartaz texto="“PROCURA-SE QUEM PAGOU.” Embaixo, nenhum retrato. Ninguém nunca foi visto." chao=;
k placa cena=placaNevasca
n placa cena=placaLago chao=:
w bicho cobrador@-12 bolaNeve@-6 raio=3
x bicho bolaNeve@-14 cobrador@-26 cobrador@-38 raio=3
y bicho frenteFria@-34 cobrador@-38 cobrador@-26 raio=3
z bicho fiador@-70 devedor@-45 devedor@-53 raio=3
u bicho boleto@-58 avaliador@-66 cobrador@-47 raio=3
i item cinza item=cinza texto="Cinza de carta: “…*não esquece o casaco*…”."
o item vestigio vestigio=12 texto="Um vestígio de *12*, dentro de um envelope de cobrança que ninguém abriu."
r item vestigio virgulas=-7 texto="Uma conta de *sete vírgulas* no chão, em nome de ninguém. Você pegou. Agora é sua. Aqui funciona assim."
''')

# ---------- Casa de Penhores ----------
mapa(["casaPenhor","nome Casa de Penhores e Leilões Menos Cem","regiao penhor_dentro","musica vermelho","dentro","base _","tapete 12 6 6 3 cor1"],[
"!!!!!!!!L!!!!!!!!!!!!",
"!@@__O________@_w_@@!",
"!&&&&&&&&&__________!",
"!_____________P__C__K",
"!_e__________________!"[:21],
"!____)__)__)________!",
"!______1_____2______!",
"!_____________T_____!",
"!(__________________!",
"!!!!!!!!!!s!!!!!!!!!!",
],'''
s porta vermelho p:b saida
L porta salaoLeilao s:c trancada=leilaoAinda
K porta cofrePenhor s:d trancada=cofreAinda
O npc "Oito do Guichê" cena=oitoGuiche parado=1 dir=b
e objeto senha cena=senha
w objeto prego cena=pregoParede
P objeto poltrona
C npc "Menos Cem" cena=menosCem parado=1 dir=b se="!leilaoAberto ou venceuCem"
T objeto mesa cena=chaMenosCem
1 npc "Menos Quarenta e Dois" cena=filaPenhor1 parado=1 dir=c
2 npc "Menos Dezessete" cena=filaPenhor2 parado=1 dir=c
''')

# ---------- Salão do leilão ----------
mapa(["salaoLeilao","nome Salão dos Leilões","regiao penhor_dentro","musica leilao","dentro","base _","entrar entrarLeilao"],[
"!!!!!!!!!!!!!!!!!",
"!@_a_b_T_c_d_e_@!",
"!_______U_______!",
"!_______________!",
"!__)_)_)___)_)_)!",
"!_______________!",
"!__)_)_)___)_)_)!",
"!_______________!",
"!!!!!!!!s!!!!!!!!",
],'''
s porta casaPenhor L:b saida
T npc "Menos Um Terço" cena=leiloeiro parado=1 dir=b
U objeto pulpito
a objeto caixote cena=lote1
b objeto retratoVirado cena=lote2
c objeto caixaSapato cena=lote3
d objeto gaveteiro cena=lote4
e objeto pilhaPapel cena=lote5
''')

# ---------- Pensão ----------
mapa(["pensaoVermelho","nome Pensão Saldo Devedor","regiao vermelho_dentro","musica pensao","dentro","abrigo","base _","refugio s:c"],[
"!!!!!!!!!!!!!!!!!!!!!",
"!@C_c_!@_8_R_o_@!@D_!",
"!_____!____R____!___!",
"!_____!____R____!___!",
"!!!_!!!!!_!!!_!!!!_!!",
"!___________________!",
"!_&&&_______)__)____!",
"!_6_&________5___m__!",
"!!!!!!!!!!s!!!!!!!!!!",
],'''
s porta vermelho h:b saida
C cama cama cor=cor1 cena=camaPensao batente="no batente do quarto da pensão"
c objeto cama cor=cor2
D objeto cama cor=cor3 cena=camaDoAndar
8 npc "Menos Oito" cena=menosOito parado=1 dir=d se="!abracou"
o npc "Oito do Guichê" cena=oitoQuarto parado=1 dir=e se="pensaoNoite e !abracou"
R objeto riscoGiz cena=riscoGiz
6 npc "Dona Menos Sessenta e Seis" cena=donaPensao parado=1 dir=d
5 npc "Menos Cinco" cena=menosCincoPensao se="pensaoNoite"
m mesa
''')

# ---------- Frigorífico ----------
mapa(["frigorifico","nome Frigorífico do Menos Vinte","regiao abaixo_dentro","musica sorvete","dentro","base _"],[
"!!!!!!!!!!!!!!!",
"!@@__V______@@!",
"!w____!!!!!!!!!",
"!!!!!-!!!!!!!!!",
"!------>-->-->!",
"!------>------!",
"!-------------!",
"!-->---->--->-!",
"!-------------!",
"!--->---------!",
"!-------->----!",
"!!!!!!_t_!!!!!!",
"!!!!!!!s!!!!!!!",
],'''
s porta vermelho f:b saida
V npc "Menos Vinte" cena=menosVinte parado=1 dir=b
w objeto caixote cena=sorveteEstoque
t gatilho cena=frigorificoEntra se="!visto.frigorificoEntra"
''', gelo={"portas":"s","segura":"st","passa":"st","prova":[((7,11),(5,2))]})

# ---------- Casa da viúva ----------
mapa(["casaViuva","nome Casa da Dona Menos Trinta e Seis","regiao vermelho_dentro","musica pensao","dentro","base _","tapete 3 3 5 2 cor1"],[
"!!!!!!!!!!!",
"!@@_K__r_(!",
"!_________!",
"!___t_V___!",
"!_________!",
"!)_______c!",
"!!!!!s!!!!!",
],'''
s porta vermelho v:b saida
K objeto fogao cena=fogaoViuva
r objeto retratoVirado cena=retratoViuva
t objeto mesa cena=mesaViuva
V npc "Dona Menos Trinta e Seis" cena=viuva parado=1 dir=e
c objeto cadeira
''')

# ---------- A nevasca ----------
N=[
"%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%",
"%............-%----%--......%------....%",
"%..a.........%--------...x..%------.h..%",
"%............----c----......-%-----....%",
"%......%%....----%----....%.-%-%---....%",
"W............---%-----..e...----%--Z.7.%",
"%............---%-----......---f---....%",
"%.....u......--%------.i....----%--....%",
"%.........b..---d-----......%------....%",
"%.%..........-%-------..y...----%%-..v.%",
"%............-%------%......-%-----....%",
"%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%",
]
mapa(["nevasca","nome A nevasca","regiao nevasca","musica nevasca","clarao","juros 2","entrar entrarNevasca","base ."],N,'''
W porta vermelho E:e trilha
a objeto posteEscuro escuro=3
b objeto posteEscuro escuro=3
c objeto posteEscuro escuro=3
d objeto posteEscuro escuro=3
e objeto posteEscuro escuro=3
f objeto posteEscuro escuro=3
h objeto posteEscuro escuro=3
Z gatilho cena=aConta se="!cobrou3"
7 npc "Vinte e Sete da Nevasca" cena=vinteSete parado=1 dir=e se="!tracoDevolvido"
u bicho bolaNeve@-14 bolaNeve@-9 raio=3
x bicho frenteFria@-34 cobrador@-26 raio=3
y bicho cobrador@-47 boleto@-58 raio=3
v item cinza item=cinza texto="Cinza de carta: “…*três vírgulas*…”. O resto queimou."
i item vestigio vestigio=27 texto="Um vestígio de *27*, sem sombra nenhuma embaixo."
''', gelo={"portas":"W","segura":"WZ","passa":"WZ","prova":[("W",(35,3))]})

# ---------- Vila do Avesso ----------
vila=open('/home/user/mundo-dos-numeros/jogo/dados/mapas/1_vila.txt').read().split("mapa vila\n")[1].split("grade\n")[1].split("coisas\n")[0].strip().split("\n")
av=[]
for l in vila:
    l="".join(c if not (c.isalnum()) else ('.' if c not in 'q746f' else ';') for c in l)[::-1]
    av.append(l)
A=[list(l) for l in av]
def pa(x,y,c): A[y][x]=c
Wv=len(av[0])
# espelho: x -> Wv-1-x. Casas: o símbolo é o canto de cima à esquerda, então casa em x de largura w vai para Wv-x-w
pa(Wv-1-15,0,'N'); pa(Wv-1-15,23,'S'); pa(Wv-1-15,22,':')
pa(Wv-4-5,3,'A'); pa(Wv-1-6,6,'a')          # a casa 1, agora à direita
pa(Wv-21-5,3,'B'); pa(Wv-1-23,6,'b')        # a casa da Vó, agora à esquerda
pa(Wv-3-6,11,'C'); pa(Wv-1-6,14,'c')        # padaria
pa(Wv-25-6,11,'D'); pa(Wv-1-27,14,'d')      # correio
pa(Wv-1-15,11,'M'); pa(Wv-1-6,10,'w')
pa(Wv-1-13,10,'7'); pa(Wv-1-13,13,'4'); pa(Wv-1-30,16,'2'); pa(Wv-1-3,16,'3')
pa(Wv-1-12,5,'P'); pa(Wv-1-28,2,'i')
mapa(["vilaAvesso","nome Vila do Avesso","regiao avesso","musica avesso","entrar entrarAvesso","abrigo","base ."],["".join(l) for l in A],'''
N porta escolaAvesso s:c trilha trancada=escolaAvessoAinda chao=:
S porta vermelho S:c trilha chao=:
A casa 5x4 cor1 placa=-1
a porta vilaAvesso a:b trancada=casaMenosUm
B casa 5x4 cor2 placa=-9
b porta casaMenosNove s:c
C casa 6x4 cor2 placa=OÃP
c porta vilaAvesso c:b trancada=padariaAvesso
D casa 6x4 cor1 placa=OIERROC
d porta vilaAvesso d:b trancada=correioAvesso
M objeto mesaQuebrada cena=mesaAvesso chao=;
w objeto corda cena=pocoAvesso
7 npc "Menos Sete" cena=menosSete chao=;
4 npc "Menos Um do Correio" cena=menosUmCorreio chao=;
2 npc "Menos Dois" cena=menosDois
3 npc "Menos Três" cena=menosTres
P cartaz texto="“CADA FALTA NO SEU LUGAR.” Embaixo, um retrato: um oito deitado, de olhos *abertos*. Alguém escreveu a lápis: “dorme, homem”."
i item cinza item=cinza texto="Cinza de carta: “…*sua, sempre,*…”. A assinatura queimou primeiro."
''')

# ---------- Casa do Menos Nove ----------
mapa(["casaMenosNove","nome Embaixo do assoalho","regiao avesso_dentro","musica menosNove","dentro","abrigo","base _","refugio s:c"],[
"!!!!!!!!!!!!",
"!@@K__9__@@!",
"!__________!",
"!______t___!",
"!c_________!",
"!l________(!",
"!_____m____!",
"!!!!!!s!!!!!",
],'''
s porta vilaAvesso b:b saida
K objeto cartasColadas cena=cartasColadas
9 npc "Menos Nove" cena=menosNove parado=1 dir=b
t objeto mesa cena=mesaMenosNove
c objeto cartasColadas cena=cartasColadas
l cama poltrona batente="no batente de baixo, o que a Vó nunca viu"
m marca
''')

# ---------- Escola do avesso ----------
mapa(["escolaAvesso","nome Escola do Avesso","regiao avesso_dentro","musica avesso","dentro","base _","entrar entrarEscolaAvesso"],[
"!!!!!!!!!!!!!!!",
"!@___LLLLL___@!",
"!_____________!",
"!_____________!",
"!______X______!",
"!_____________!",
"!__c__c_k__c__!",
"!_____________!",
"!__c__c_c__c__!",
"!_____________!",
"!!!!!!!s!!!!!!!",
],'''
s porta vilaAvesso N:b saida
L objeto lousa cena=lousaAvesso
c objeto carteira cena=carteiraAvesso
k objeto carteira cena=carteiraCartas
X mesa
''')

# ---------- O cofre ----------
mapa(["cofrePenhor","nome O cofre","regiao penhor_dentro","musica menoscem","dentro","base _"],[
"!!!!!!!!!!!!!!!!!",
"!@@@__C_K_T__@@@!",
"!!!!!___z___!!!!!",
"!!!!!!!!-!!!!!!!!",
"!--@@-----------!",
"!---------------!",
"!-----@--------@!",
"!---------------!",
"!-@--------@----!",
"!--------@------!",
"s_---@----------!",
"!!!!!!!!!!!!!!!!!",
],'''
s porta casaPenhor K:e saida
C npc "Menos Cem" cena=menosCemCofre parado=1 dir=b se="!venceuCem"
K objeto cofre cena=cofre
T objeto mesa cena=chaCofre
z gatilho cena=cofreChega se="!venceuCem"
''', gelo={"portas":"s","segura":"sz","passa":"sz","prova":[((1,10),(8,2))]})

open('/home/user/mundo-dos-numeros/jogo/dados/mapas/5_abaixo.txt','w').write("\n\n".join(saida)+"\n")
print("ok", len(saida)-1, "mapas")

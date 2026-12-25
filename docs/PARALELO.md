# O que existe fora do caminho

O mundo de lado: gente, portas e histórias que não são da trama principal. Tudo aqui é opcional para quem joga e nada aparece como marcador ou aviso. Quem escreve a história não precisa ler este arquivo para trabalhar, só para não pisar em cima.

Arquivos: `jogo/dados/cenas/lado_*.txt`, `jogo/dados/mapas/lado_*.txt`, teste em `jogo/testes/lados.gd` (`gd lados`, com `diario` para ler tudo que foi dito).

## Como uma história de lado começa
Nunca por menu. Começa por uma destas três portas, todas já usadas pelo jogo:
- **a segunda conversa**: a pessoa diz as falas de sempre e, na vez seguinte, pede (o Emprestado);
- **uma coisa do cenário que responde** de um jeito novo quando você volta (o olho mágico da casa do bolo);
- **um objeto que passa de mão** (a carta).

O prêmio principal é uma cena. Vírgula e vestígio vêm junto, pequenos.

## Carta para “Um” (missão `carta`, item-chave `cartaUm`)
O Um do Correio entrega na primeira conversa (ele já falava da carta). Sem rua, sem remetente, só a marca redonda de um copo. Cada Um do caminho lê uma vez, diz que não é dele e fica mexido. Quem já lê: Um da Padaria, Sobrante, Unzinho, o Um de dentro da Dezesseis, os dois Uns que eram o Onze.

Combinado com a frente da história, que fecha a carta no ato 8:
- **o item `cartaUm` fica no bolso** até lá; nenhuma cena de lado tira;
- ninguém, em fala nenhuma, diz de quem é nem para quem;
- o texto não fala de divisão, de Rasgo nem de zero;
- não ligar os pontos com a história do Arquivo do Crivo;
- **Vó Nove e Fiscal Oito não leem a carta.**

Para dar a carta a mais alguém: uma cena `ladoFulano` que chama a original, confere `item.cartaUm` e uma marca `cartaFulano`, e uma linha de troca no bloco `em mapa`.

## Desparelha
| História | Onde começa | Marcas | Notas |
|---|---|---|---|
| **Meia dúzia** (`duzia`) | segunda conversa com o Emprestado, no portão | `virouSeis`, `duziaFora`, `goleSete`, `goleUm` | Ele era Seis e tomava um gole de um para morar como Sete na casa da horta. Vira “Seis do Acampamento”, não curado. Trinta e Sete e o cachorro Sobra saem da casa para o acampamento |
| **Cheiro de bolo** (`bolo`) | segunda batida na casa trancada do sul | `dezenoveSoube` | Só abre para quem vale 19. Dona Noventa e Cinco toma você pela filha. O retrato na parede é de alguém que ninguém lembra, e fica assim |
| **Zerinho ou um** | Unzinho ao lado do Sobrante, depois da derivada | `zerinho` | Uma escolha, sem prêmio |
| Os dois Uns na praça | depois da torre | `cartaUns`, `unsCulpa` | Ficam na praça aprendendo a se olhar |

# Estado atual

- Etapa em foco: 5, Abaixo de Zero
- Etapas prontas: 1, motor e prólogo; 2, Desparelha e a ação nas lutas; 3, Parelha, o espelho e a fuga; 4, O Crivo e o Pátio
- Última atualização: 2026-12-25, ato 4 escrito e jogado pelo robô no ramo `claude/historia`; dez frentes paralelas (veja `docs/FRENTES.md`)

## Próxima ação
O ato 4 (Abaixo de Zero) está escrito e o robô joga ele inteiro, do buraco do Pátio até “É a minha”, com as quatro missões de lado. O trabalho está no ramo `claude/historia`, e entra na main por pull request com a etiqueta `fila` (regra em `docs/FRENTES.md`). Ninguém retoma sozinho: a tarefa agendada foi desligada a pedido do Pedro. Quem retomar à mão segue esta lista, na ordem, e risca o que fizer.

1. **Telas das duas cenas de ação.** A regra já roda (`nucleo/corrida.gd`, temas `queda` e `lago`), mas a tela (`cena/carreira.gd`) ainda desenha as duas como a fuga da cama. Falta: a queda de pé (cair em colunas, virar no zero) e o carrinho de sorvete no gelo.
2. **Pistas no prólogo**, três linhas em `1_vila.txt`: a vassoura da Vó (“Rato.”), o bilhete das três vírgulas de terça, e a Dona Quatro achando o fiscal magro.
3. **Revisão de tom** de `jogo/dados/cenas/5_abaixo.txt` contra `docs/TOM.md`, lendo o diário do robô (`godot --headless --path jogo -s testes/trecho.gd -- lago /tmp/r_agulha.json 1 diario`, e depois `vermelho`, `leilao`, `avesso`, `cofre`).
4. **Dificuldade**: `eq` com as formações do ato; A Conta ainda acaba na primeira rodada (o combate ficou de reforçar).
5. **Conferir tudo**: `tj` com três sementes, `gd compila`, `jgtudo`, `gd antigos`, fotos com `tela`.
6. **Entregar 0.5.0**: nota em `docs/VERSOES.md`, número em `jogo/project.godot`, `docs/PLANO.md` e `docs/MUNDO.md` em dia, pull request com a etiqueta `fila`. Quando entra, a versão sai sozinha em Releases.

Onde está cada coisa do ato: desenho em `docs/atos/4_abaixo.md`; mapas em `jogo/dados/mapas/5_abaixo.txt`, gerados por `ferramentas/geradores/mapas5.py` (que confere os quebra-cabeças de gelo: mude o gerador, não o arquivo); falas em `jogo/dados/cenas/5_abaixo.txt`; inimigos e os dois chefes em `dados/bichos.gd`; baixa, juros e dívida em `nucleo/batalha.gd`; trechos do robô `lago`, `vermelho`, `leilao`, `avesso` e `cofre` em `testes/percurso.gd`. Marcas que o ato usa: `noAbaixo` (com você negativo a Una fala ao contrário, palavra `unaMente`), `sabeNegativo`, `noVermelho`, `semCorreio`, `cobrou1..3` e `perdoou1..3`, `leilaoFeito`, `pertenceCasa`, `unaCalada`, `pensaoNoite`, `leuCartas`, `venceuCem`, `fugiuLago`, `abracou`, `deuNove`, `fimEtapa5`.

Depois da etapa 5 vem a 6, Entremeio (a cidade da Meia, entre o zero e o um). O ato 4 termina no mapa `casaMenosNove`, na cena `paraCima`, que chama o fim provisório `fimEtapaCinco`.

Fios soltos do ato 3, para não esquecer: a Inspetora Cem e o lugar vazio na conta (25 primos + 73 da Baixa + o Lote um = 99, "Falta a senhora"), que se paga no ato 8; o Um expulso dos primos e deixado a crescer; o fiscal Oito sumido desde o ato 2.

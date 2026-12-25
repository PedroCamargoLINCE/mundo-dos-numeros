# Estado atual

- Etapa em foco: 6, Entremeio (ainda não começada)
- Etapas prontas: 1, motor e prólogo; 2, Desparelha e a ação nas lutas; 3, Parelha, o espelho e a fuga; 4, O Crivo e o Pátio; 5, Abaixo de Zero
- Última atualização: 2026-12-25, versão 0.5.0 entregue pela fila a partir do ramo `claude/historia`; dez frentes paralelas (veja `docs/FRENTES.md`)

## Próxima ação
**Parado em 25/12/2026, 09h35 (UTC), no fim do limite de uso.** Duas coisas ficaram a meio caminho:
- **O pull request 48 (versão 0.5.0) saiu da fila** por mexer nas mesmas linhas que a main em `docs/ROTEIRO.md` e `jogo/cena/principal.gd`. Falta: no ramo `claude/historia`, rodar `ferramentas/bin/junta`, resolver os dois arquivos (em `principal.gd`, manter `Queda.new() if c.tema == "queda" else Carreira.new()` com o que a main trouxer), rodar `tj`, enviar e pôr a etiqueta `fila` de novo.
- **O desenho do ato 5 está escrito** em `docs/atos/5_entremeio.md`, só neste ramo (`claude/entremeio`). As outras frentes ainda **não** foram avisadas dos pedidos da tabela no fim dele. Nada do ato foi construído.

**O trabalho não retoma sozinho.** O Pedro pediu que, gasto o limite de uso, ninguém recomece por conta própria: a tarefa agendada da história está desligada, e quem retomar faz isso à mão, a pedido dele.

A etapa 5 (ato 4, Abaixo de Zero) está pronta e conferida: `tj` com três sementes, `jgtudo` nos 16 trechos, `gd antigos`, e `eq` nos trechos `5 lago`, `5 cobranças` e `5 cofre`. Se o pull request da 0.5.0 ainda estiver aberto, é só acompanhar a fila: se ele sair dela, o comentário diz por quê; rode `ferramentas/bin/junta`, resolva, envie e ponha a etiqueta `fila` de novo.

O que falta, em ordem:
1. **Depois que a 0.5.0 sair em Releases:** gravar o jogo salvo dela, `godot --headless --path jogo -s testes/guardar_salvos.gd -- "$PWD/jogo/testes/salvos/0.5.0.jsonl"`, e enviar por pull request (regra em `docs/FRENTES.md`).
2. **Etapa 6, Entremeio.** A cidade da Meia, entre o zero e o um: frações, denominadores, um mercado sem fim. Começa por escrever `docs/atos/5_entremeio.md`, como foi feito com o ato 4. A porta de entrada é a cena `paraCima`, e o fim provisório é `fimEtapaCinco` (as duas em `5_abaixo.txt`).
3. **Pontas do ato 4 para os próximos:** quem tira a neve do rosto dos zerados (pegadas redondas, ato 8); o poço sem fundo; a Vó zerada (“Deu nove”); o Oito e o Menos Oito num zero só, no lago; a Inspetora Cem do outro lado da água; o Menos Quatro, que só volta para casa quando souber que menos com menos dá mais.

Onde está cada coisa do ato: desenho em `docs/atos/4_abaixo.md`; mapas em `jogo/dados/mapas/5_abaixo.txt`, gerados por `ferramentas/geradores/mapas5.py` (que confere os quebra-cabeças de gelo: mude o gerador, não o arquivo); falas em `jogo/dados/cenas/5_abaixo.txt`; inimigos e os dois chefes em `dados/bichos.gd`; baixa, juros e dívida em `nucleo/batalha.gd`; trechos do robô `lago`, `vermelho`, `leilao`, `avesso` e `cofre` em `testes/percurso.gd`. Marcas que o ato usa: `noAbaixo` (com você negativo a Una fala ao contrário, palavra `unaMente`), `sabeNegativo`, `noVermelho`, `semCorreio`, `cobrou1..3` e `perdoou1..3`, `leilaoFeito`, `pertenceCasa`, `unaCalada`, `pensaoNoite`, `leuCartas`, `venceuCem`, `fugiuLago`, `abracou`, `deuNove`, `fimEtapa5`.

Depois da etapa 5 vem a 6, Entremeio (a cidade da Meia, entre o zero e o um). O ato 4 termina no mapa `casaMenosNove`, na cena `paraCima`, que chama o fim provisório `fimEtapaCinco`.

Fios soltos do ato 3, para não esquecer: a Inspetora Cem e o lugar vazio na conta (25 primos + 73 da Baixa + o Lote um = 99, "Falta a senhora"), que se paga no ato 8; o Um expulso dos primos e deixado a crescer. (O fiscal Oito, sumido desde o ato 2, reaparece e se paga no ato 4.)

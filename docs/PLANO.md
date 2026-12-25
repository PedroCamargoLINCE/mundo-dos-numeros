# Plano do jogo: O Crime de Somar

RPG de navegador, em português, para celular primeiro. Sem servidor, sem bibliotecas externas, sem gastos.

## Como retomar sem conversa anterior
1. Leia `docs/STATUS.md` (onde parou), este plano, `docs/MUNDO.md` (enredo) e `docs/DECISIONS.md`.
2. Rode os testes: `node --test testes/*.test.mjs`.
3. Abra: `python3 -m http.server -d app 8000`.
4. Continue da primeira etapa que não esteja marcada como feita. Ao fim de cada uma: testes, jogar no navegador do começo ao fim do trecho novo, `docs/STATUS.md`, commit, push.

## Regras do combate
- O inimigo é um número. O valor dele é a vida, a força e a identidade ao mesmo tempo.
- Cada herói tem um valor, e só opera com esse valor (ou com um vestígio do bolso). Uma ação por rodada cada um. Sinais custam tinta.
- Vence-se de dois jeitos: **zerar** (levar a exatamente 0) ou **igualar** (deixar o inimigo com o valor de um herói e usar o sinal =). Zerar rende vírgulas e chama atenção. Igualar rende um vestígio e acalma.
- Passou de zero, o inimigo vira do avesso: fica negativo e continua lutando.
- Divisão com resto cria um inimigo Resto com o valor que sobrou.
- Número primo não se divide.
- Na primeira vez que o inimigo troca de paridade, perde a vez: crise de identidade. É a troca de facção do cânone virando tática.
- Conluio: dois heróis juntam os valores numa conta e usam o resultado como um operando só.

## Regras do mundo
- Portões leem o seu valor: só ímpares, só pares, só primos, só múltiplos de 3.
- Mesa de conta: gasta um vestígio para mudar o seu valor. Como as contas são de verdade, com dois pares nunca se chega a um ímpar, e isso é o quebra-cabeça.
- Vigilância sobe com operações e desce com descanso, cartazes arrancados e inimigos igualados. Alta demais, vem blitz.

## Etapas
- [ ] **1. Motor e prólogo.** Aritmética, combate, mapa, diálogo, som, salvar; Vila da Unidade até a fuga.
- [ ] **2. Desparelha (ímpares).** Cinco entra; mesas de conta; portões; missões; chefe.
- [ ] **3. Parelha (pares).** Meia entra; × e ÷ em tudo; quebra-cabeças de simetria; chefe.
- [ ] **4. O Crivo (primos).** Treze entra; labirinto do crivo; o impostor 91; chefe 97.
- [ ] **5. Abaixo de Zero (negativos).** Menos Quatro entra; dívidas; chefe.
- [ ] **6. Entremeio (frações).** Mercado sem fim; denominadores; chefe.
- [ ] **7. Mar Sem Casas (irracionais).** Raiz entra; potência e raiz; Pi; chefe.
- [ ] **8. Capital e Ponta da Reta.** Derivada, Integral, Zero, Infinito, finais.
- [ ] **9. Acabamento.** Equilíbrio, missões extras, códice, conquistas, chefe secreto, novo jogo mais.

## Fora do escopo
Contas de usuário, multijogador, loja de aplicativos, dinheiro real.

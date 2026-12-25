// passos: o que aparece no caderno em cada ponto da missão.
export const MISSOES = {
  una: {
    nome: 'Onde está a Una?', principal: true,
    passos: {
      falarVo: 'Fale com a Vó Nove, na casa ao lado do pomar.',
      procurar: 'A Una não apareceu para a Contagem. Procure no pomar, ao norte da vila.',
      escola: 'Siga a Una até a escola velha, no fundo do pomar.',
      voltar: 'Volte à vila e conte à Vó Nove o que aconteceu.',
      ponte: 'Saia da vila pela ponte, ao sul. O portão só abre para pares.',
      estrada: 'Siga a estrada até Desparelha e procure quem saiba da Integral.',
    },
  },
  fila: {
    nome: 'A fila do Seu Sete', passos: { achar: 'Seu Sete perdeu a dentadura postiça de tracinho. Ele acha que foi no pomar.', entregar: 'Devolva o tracinho ao Seu Sete.' },
    premio: { virgulas: 12, vestigio: 7, xp: 6 },
  },
  cartazes: {
    nome: 'Parede limpa', passos: { arrancar: 'O Três quer ver a vila sem cartazes da Régua. Arranque os três.' },
    premio: { virgulas: 9, vestigio: 3, xp: 6 },
  },
};

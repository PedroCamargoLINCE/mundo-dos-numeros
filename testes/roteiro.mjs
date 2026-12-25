// O caminho da história, trecho por trecho, para o robô.
export async function prologo(r, { completo = true } = {}) {
  const { j, ir } = r;
  j.por('i'); j.montar(); await j.rodar(() => j.mapa.aoEntrar(j));
  await ir('m', 's');
  if (completo) await ir('7', '3', 'P', 'Q', 'R', '3', 'M', 'f', '4', '6', 'q', '8', 'x');
  await ir('G');
  if (j.e.mapa !== 'vila') throw new Error('o portão abriu para um ímpar');
  await ir('b', '9', 's', 'N');
  await ir('g');
  if (completo) await ir('2', 'o', 't', '3', 'm');
  await ir('e', 'k', 'X', 's', 'S');
  if (completo) await ir('7');
  await ir('b', '9', 'l', 's', 'S', 'G');
  await ir('S');
}

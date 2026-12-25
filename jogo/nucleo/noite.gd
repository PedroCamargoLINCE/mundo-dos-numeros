class_name Noite
## O que acontece quando se dorme, e em que ordem. Tudo o que cresce neste jogo cresce de noite.

static func passar(m: Mundo, onde := "") -> void:
	if not await Receitas.noite(m) and not await Duplas.noite(m): await Botoes.noite(m) # uma conversa por noite
	await Reserva.noite(m)
	await Colcha.noite(m)
	await Fiado.noite(m)
	await Batente.noite(m, onde)

## Tem alguma coisa boa esperando a próxima noite? A cama mostra (cena/sono.gd).
static func espera(m: Mundo) -> bool:
	var e := m.e
	return bool(m.v("somou")) and (e.riscos_livres() > 0 or e.retalhos < e.poupados.size() or Duplas.vez(e) != "" or m.v("vale") and not m.v("semCorreio"))

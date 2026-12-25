class_name Noite
## O que acontece quando se dorme, e em que ordem. Tudo o que cresce neste jogo cresce de noite.

static func passar(m: Mundo, onde := "") -> void:
	# coisa nova entra sozinha: na noite do primeiro retalho ninguém conversa, e os botões esperam uma noite sem nada disso.
	# O retalho passa na frente porque quem dorme pouco (umas cinco vezes no jogo) nunca chegaria a ver a colcha.
	var teve := false
	if m.e.retalhos > 0 or m.e.poupados.is_empty(): teve = await _conversa(m)
	teve = await Colcha.noite(m) or teve
	if not teve and (m.v("mediuJunto") or not "cinco" in m.e.grupo): await Botoes.noite(m)
	await Reserva.noite(m)
	await Fiado.noite(m)
	await Batente.noite(m, onde)
	if Receitas.tem(m.e, "cafe"): m.e.bandeiras.cafe = 1

## Uma conversa comprida por noite: carta da Vó ou dupla. Quando as duas esperam, elas se revezam.
static func _conversa(m: Mundo) -> bool:
	if m.v("noiteDeCarta") and Duplas.vez(m.e) != "": m.e.bandeiras.erase("noiteDeCarta"); return await Duplas.noite(m)
	if await Receitas.noite(m): m.e.bandeiras.noiteDeCarta = 1; return true
	return await Duplas.noite(m)

## Tem alguma coisa boa esperando a próxima noite? A cama mostra (cena/sono.gd).
static func espera(m: Mundo) -> bool:
	var e := m.e
	return bool(m.v("somou")) and (e.riscos_livres() > 0 or e.retalhos < e.poupados.size() or Duplas.vez(e) != "" or m.v("vale") and not m.v("semCorreio"))

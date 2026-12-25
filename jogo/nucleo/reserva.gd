class_name Reserva
## Quem não cabe no grupo de quatro não fica parado: arruma um bico, e de noite volta com alguma coisa.
## Uma cena `bico_<id>` por pessoa, em dados/cenas/x_progressao_reserva.txt, que já traz a paga. Dormir de novo sem ter feito nada não rende.

const CONTAS := 6 ## contas feitas entre um bico e outro

static func noite(m: Mundo) -> void:
	var e := m.e
	if e.reserva.is_empty() or e.contas - e.bandeiras.get("bicoContas", -CONTAS) < CONTAS: return
	e.bandeiras.bicoContas = e.contas
	for id in e.reserva: if Roteiro.cenas.has("bico_" + id): await Roteiro.rodar("bico_" + id, m)

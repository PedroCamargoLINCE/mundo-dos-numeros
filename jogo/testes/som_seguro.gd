class_name SomSeguro
## O fio do som da Godot copia o volume de cada tocador sem trava, e a memória do volume velho é solta dois quadros depois (AudioServer::update).
## Num jogo a 60 quadros por segundo isso são 33 ms, e a cópia leva muito menos que um milésimo. Com o robô fazendo milhares de quadros por segundo, às vezes
## não dá tempo, e o programa cai (saída 134) sem culpa de ninguém. Por isso, nos testes acelerados, o som só anda num instante de cada quadro.
static var _k := 0
static func ligar(arvore: SceneTree) -> void: AudioServer.lock(); arvore.process_frame.connect(_passo)
static func _passo() -> void:
	_k += 1; AudioServer.unlock()
	if _k % 60 == 0: OS.delay_usec(200) # o fio do som está esperando a vez, e precisa de um respiro para pegar
	AudioServer.lock()
## Antes de sair: o programa espera o fio do som terminar, e ele não termina travado.
static func soltar(arvore: SceneTree) -> void: arvore.process_frame.disconnect(_passo); AudioServer.unlock()

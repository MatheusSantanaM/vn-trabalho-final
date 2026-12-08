extends Node
## Autoload "Volume": guarda e aplica o volume das trilhas e dos efeitos.
## Os buses "Musica" e "Efeitos" estão em res://default_bus_layout.tres.

const ARQUIVO := "user://opcoes.cfg"
const BUS_MASTER := "Master"
const BUS_MUSICA := "Musica"
const BUS_EFEITOS := "Efeitos"


func _ready() -> void:
	var cfg := ConfigFile.new()
	cfg.load(ARQUIVO)  # se ainda não existir, usa o volume máximo
	definir(BUS_MASTER, cfg.get_value("audio", BUS_MASTER, 1.0), false)
	definir(BUS_MUSICA, cfg.get_value("audio", BUS_MUSICA, 1.0), false)
	definir(BUS_EFEITOS, cfg.get_value("audio", BUS_EFEITOS, 1.0), false)


## valor de 0.0 (mudo) a 1.0 (volume máximo)
func definir(bus: String, valor: float, salvar := true) -> void:
	var indice := AudioServer.get_bus_index(bus)
	if indice == -1:
		push_warning("Volume: bus não encontrado: " + bus)
		return
	AudioServer.set_bus_mute(indice, valor <= 0.0)
	AudioServer.set_bus_volume_db(indice, linear_to_db(maxf(valor, 0.0001)))
	if salvar:
		_salvar()


func obter(bus: String) -> float:
	var indice := AudioServer.get_bus_index(bus)
	if indice == -1 or AudioServer.is_bus_mute(indice):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(indice))


func _salvar() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", BUS_MASTER, obter(BUS_MASTER))
	cfg.set_value("audio", BUS_MUSICA, obter(BUS_MUSICA))
	cfg.set_value("audio", BUS_EFEITOS, obter(BUS_EFEITOS))
	cfg.save(ARQUIVO)

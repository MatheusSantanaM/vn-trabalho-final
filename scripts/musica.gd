extends Node
## Autoload "Musica" (cena res://scenes/musica.tscn).
## Toca músicas fora dos diálogos (menu, tela final...).
## Durante os diálogos, use o evento "audio" do Dialogic.
## O bus de áudio se escolhe no nó "player", pelo Inspector.

@onready var _player: AudioStreamPlayer = $player
var _atual := ""
var _tween: Tween


## Toca a música com fade-in. Se já for essa faixa, não reinicia
## (menu -> créditos -> menu continua a mesma música sem cortar).
func tocar(caminho: String, volume_db := 0.0, fade := 1.0) -> void:
	if caminho == _atual and _player.playing:
		return
	if not ResourceLoader.exists(caminho):
		push_warning("Musica: arquivo não encontrado: " + caminho)
		return
	_atual = caminho
	_player.stream = load(caminho)
	if "loop" in _player.stream:
		_player.stream.loop = true
	_player.volume_db = -80.0
	_player.play()
	_fade(volume_db, fade)


## Para a música com fade-out.
func parar(fade := 1.0) -> void:
	_atual = ""
	if _player.playing:
		_fade(-80.0, fade, true)


func _fade(db: float, tempo: float, parar_no_fim := false) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_player, "volume_db", db, tempo)
	if parar_no_fim:
		_tween.tween_callback(_player.stop)

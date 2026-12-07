extends Control


func _ready() -> void:
	Musica.tocar("res://audios/menu_theme.mp3", -4.0)


func _on_jogar_pressed() -> void:
	Musica.parar(1.5)
	get_tree().change_scene_to_file("res://scenes/introducao.tscn")


func _on_controles_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/controles.tscn")


func _on_creditos_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/creditos.tscn")


func _on_opcoes_pressed() -> void:
	add_child(preload("res://scenes/opcoes_audio.tscn").instantiate())


func _on_sair_pressed() -> void:
	get_tree().quit()

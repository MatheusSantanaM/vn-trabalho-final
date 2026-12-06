extends Control


func _ready() -> void:
	$Centro/Caixa/voltar.grab_focus()


func _on_voltar_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

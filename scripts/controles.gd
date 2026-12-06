extends Control


func _ready() -> void:
	$Centro/Painel/Margem/Caixa/voltar.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_voltar_pressed()


func _on_voltar_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

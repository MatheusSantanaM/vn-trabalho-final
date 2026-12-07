extends CanvasLayer
## Menu de pausa. Aberto e fechado pelo autoload GerenciadorInput.

signal continuar_pedido
signal menu_principal_pedido


func _ready() -> void:
	$Centro/Painel/Margem/Caixa/continuar.grab_focus()


func _on_continuar_pressed() -> void:
	continuar_pedido.emit()


func _on_opcoes_pressed() -> void:
	var opcoes := preload("res://scenes/opcoes_audio.tscn").instantiate()
	opcoes.fechado.connect($Centro/Painel/Margem/Caixa/opcoes.grab_focus)
	add_child(opcoes)


func _on_menu_pressed() -> void:
	menu_principal_pedido.emit()

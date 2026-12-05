extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Dialogic.timeline_ended.connect(_ao_terminar_timeline, CONNECT_ONE_SHOT)
	Dialogic.start("res://timelines/timeline.dtl") # Replace with function body.


func _ao_terminar_timeline() -> void:
	# Saiu pelo menu de pausa: vai para o menu, não para a tela final
	if GerenciadorInput.saindo_para_menu:
		return
	get_tree().change_scene_to_file("res://scenes/fim.tscn")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

extends Control

## Nome de cada final. O número vem da variável final_alcancado, definida em cada FinalN.dtl.
const FINAIS := {
	1: "Mãos que não soltam",
	2: "De Volta à Rotina",
	3: "Não olha pra trás",
	4: "O Hóspede fica",
}
const FINAL_RUIM := 4


func _ready() -> void:
	var numero := int(Dialogic.VAR.get_variable("final_alcancado", 0))
	if FINAIS.has(numero):
		$Centro/Caixa/final.text = "Final %d  ·  %s" % [numero, FINAIS[numero]]
		$Centro/Caixa/bad_ending.visible = (numero == FINAL_RUIM)
	else:
		$Centro/Caixa/final.hide()
	$Centro/Caixa/voltar.grab_focus()


func _on_voltar_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

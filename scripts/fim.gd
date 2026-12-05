extends Control
## Tela final do jogo. Aparece quando a timeline termina.

const CENA_MENU := "res://scenes/menu.tscn"

func _ready() -> void:
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 24)
	centro.add_child(caixa)

	var titulo := Label.new()
	titulo.text = "Fim"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 50)
	titulo.add_theme_color_override("font_color", Color(0.9254902, 0.09019608, 0.11372549, 1))
	caixa.add_child(titulo)

	var subtitulo := Label.new()
	subtitulo.text = "Obrigado por jogar!"
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitulo.add_theme_font_size_override("font_size", 24)
	caixa.add_child(subtitulo)

	var voltar := Button.new()
	voltar.text = "Voltar ao menu"
	voltar.custom_minimum_size = Vector2(260, 56)
	voltar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	voltar.pressed.connect(_voltar_ao_menu)
	caixa.add_child(voltar)
	voltar.grab_focus()

func _voltar_ao_menu() -> void:
	get_tree().change_scene_to_file(CENA_MENU)

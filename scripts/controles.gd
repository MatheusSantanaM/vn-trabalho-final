extends Control
## Tela de controles. Monta a interface por código a partir da lista CONTROLES.
## Pode ser usada como cena separada (defina cena_voltar) ou instanciada
## por cima do menu/jogo (ela dá queue_free ao fechar e emite "fechado").

signal fechado

## Cena para onde voltar. Deixe vazio se for instanciada como overlay.
@export_file("*.tscn") var cena_voltar: String = "res://scenes/menu.tscn"

## [ação, teclas/botões]  -> EDITE AQUI conforme o seu jogo
const CONTROLES := [
	["Avançar diálogo", "Enter  /  Espaço  /  Clique esquerdo"],
	["Pular texto (segurar)", "Ctrl"],
	["Avanço automático", "A"],
	["Histórico de diálogos", "H  /  Roda do mouse para cima"],
	["Esconder caixa de texto", "Clique direito"],
	["Salvar / Carregar", "F5  /  F9"],
	["Tela cheia", "F11"],
	["Menu de pausa", "Esc"],
]

func _ready() -> void:
	_construir_ui()

func _construir_ui() -> void:
	# Fundo escurecido
	var fundo := ColorRect.new()
	fundo.color = Color(0.05, 0.05, 0.09, 0.92)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(720, 0)
	centro.add_child(painel)

	var margem := MarginContainer.new()
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 32)
	painel.add_child(margem)

	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 16)
	margem.add_child(caixa)

	var titulo := Label.new()
	titulo.text = "CONTROLES"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 36)
	caixa.add_child(titulo)

	caixa.add_child(HSeparator.new())

	var grade := GridContainer.new()
	grade.columns = 2
	grade.add_theme_constant_override("h_separation", 48)
	grade.add_theme_constant_override("v_separation", 12)
	caixa.add_child(grade)

	for item in CONTROLES:
		var acao := Label.new()
		acao.text = item[0]
		acao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grade.add_child(acao)

		var tecla := Label.new()
		tecla.text = item[1]
		tecla.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		tecla.modulate = Color(1.0, 0.85, 0.5)
		grade.add_child(tecla)

	caixa.add_child(HSeparator.new())

	var voltar := Button.new()
	voltar.text = "Voltar"
	voltar.custom_minimum_size = Vector2(160, 44)
	voltar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	voltar.pressed.connect(_voltar)
	caixa.add_child(voltar)
	voltar.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_voltar()

func _voltar() -> void:
	fechado.emit()
	if cena_voltar != "":
		get_tree().change_scene_to_file(cena_voltar)
	else:
		queue_free()

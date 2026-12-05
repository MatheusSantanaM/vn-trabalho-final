extends CanvasLayer
## Menu de pausa. Criado e controlado pelo autoload GerenciadorInput.

signal continuar_pedido
signal menu_principal_pedido

func _ready() -> void:
	layer = 100

	var fundo := ColorRect.new()
	fundo.color = Color(0.05, 0.05, 0.09, 0.85)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(fundo)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(420, 0)
	centro.add_child(painel)

	var margem := MarginContainer.new()
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 32)
	painel.add_child(margem)

	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 16)
	margem.add_child(caixa)

	var titulo := Label.new()
	titulo.text = "PAUSA"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 36)
	caixa.add_child(titulo)

	caixa.add_child(HSeparator.new())

	var continuar := _botao("Continuar")
	continuar.pressed.connect(func(): continuar_pedido.emit())
	caixa.add_child(continuar)

	var menu := _botao("Menu principal")
	menu.pressed.connect(func(): menu_principal_pedido.emit())
	caixa.add_child(menu)

	continuar.grab_focus()

func _botao(texto: String) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(0, 48)
	return b

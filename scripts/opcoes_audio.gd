extends CanvasLayer
## Opções de áudio (volume das trilhas e dos efeitos).
## Para abrir:  add_child(preload("res://scenes/opcoes_audio.tscn").instantiate())

signal fechado


func _ready() -> void:
	%slider_master.set_value_no_signal(Volume.obter(Volume.BUS_MASTER))
	%slider_musica.set_value_no_signal(Volume.obter(Volume.BUS_MUSICA))
	%slider_efeitos.set_value_no_signal(Volume.obter(Volume.BUS_EFEITOS))
	%valor_master.text = _percentual(%slider_master.value)
	%valor_musica.text = _percentual(%slider_musica.value)
	%valor_efeitos.text = _percentual(%slider_efeitos.value)
	%slider_master.grab_focus()


# _input (e não _unhandled_input) para o Esc fechar só esta tela e não a pausa por baixo
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_voltar_pressed()

func _on_slider_master_value_changed(valor: float) -> void:
	Volume.definir(Volume.BUS_MASTER, valor)
	%valor_master.text = _percentual(valor)

func _on_slider_musica_value_changed(valor: float) -> void:
	Volume.definir(Volume.BUS_MUSICA, valor)
	%valor_musica.text = _percentual(valor)


func _on_slider_efeitos_value_changed(valor: float) -> void:
	Volume.definir(Volume.BUS_EFEITOS, valor)
	%valor_efeitos.text = _percentual(valor)
	# Com o teclado, toca o som de teste a cada passo; com o mouse, só ao soltar
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		$teste_efeitos.play()


func _on_slider_efeitos_drag_ended(_mudou: bool) -> void:
	$teste_efeitos.play()


func _on_voltar_pressed() -> void:
	fechado.emit()
	queue_free()


func _percentual(valor: float) -> String:
	return "%d%%" % roundi(valor * 100.0)

extends Node
## Autoload: registra as ações de input do jogo e liga cada uma ao Dialogic 2.
## Os atalhos abaixo correspondem à lista exibida em scripts/controles.gd.

const MenuPausa := preload("res://scripts/menu_pausa.gd")

## Se a ação já existir em Project Settings > Input Map, a sua é respeitada.
const ACOES := {
	"auto_avanco":     {"teclas": [KEY_A]},
	"pular_texto":     {"teclas": [KEY_CTRL]},
	"esconder_caixa":  {"mouse":  [MOUSE_BUTTON_RIGHT]},
	"historico":       {"teclas": [KEY_H]},
	"pausa":           {"teclas": [KEY_ESCAPE]},
	"salvar_rapido":   {"teclas": [KEY_F5]},
	"carregar_rapido": {"teclas": [KEY_F9]},
	"tela_cheia":      {"teclas": [KEY_F11]},
}

const SLOT_RAPIDO := "rapido"
const CENA_MENU := "res://scenes/menu.tscn"

## true enquanto o jogador sai para o menu pelo menu de pausa
## (a cena do jogo usa isto para não abrir a tela final nesse caso)
var saindo_para_menu := false

var _menu_pausa: CanvasLayer = null
## true somente quando foi ESTE script que escondeu a caixa de texto
var _caixa_escondida := false

func _ready() -> void:
	_registrar_acoes()
	# Antes de qualquer avanço de diálogo, o Dialogic avisa por este sinal
	Dialogic.Inputs.dialogic_action_priority.connect(_ao_tentar_avancar)
	Dialogic.timeline_ended.connect(func(): _caixa_escondida = false)

func _registrar_acoes() -> void:
	for acao in ACOES:
		if InputMap.has_action(acao):
			continue
		InputMap.add_action(acao)
		var dados: Dictionary = ACOES[acao]
		for tecla in dados.get("teclas", []):
			var e := InputEventKey.new()
			e.keycode = tecla
			InputMap.action_add_event(acao, e)
		for botao in dados.get("mouse", []):
			var m := InputEventMouseButton.new()
			m.button_index = botao
			InputMap.action_add_event(acao, m)

func _pausado() -> bool:
	return _menu_pausa != null

## O histórico do Dialogic pausa o diálogo; o menu de pausa também.
## Então "pausado, mas sem menu de pausa" significa histórico aberto.
func _historico_aberto() -> bool:
	return Dialogic.paused and not _pausado()

func _input(event: InputEvent) -> void:
	# Funciona em qualquer cena, inclusive no menu
	if event.is_action_pressed("tela_cheia"):
		_alternar_tela_cheia()

	# Soltar a tecla sempre desliga o skip, mesmo se o diálogo acabou
	if event.is_action_released("pular_texto"):
		Dialogic.Inputs.auto_skip.enabled = false

	# O resto só faz sentido durante um diálogo
	if Dialogic.current_timeline == null:
		return

	# Esc: fecha o histórico, ou fecha/abre a pausa
	if event.is_action_pressed("pausa"):
		get_viewport().set_input_as_handled()
		if _historico_aberto():
			Dialogic.History.close_history()
		elif _pausado():
			_fechar_pausa()
		else:
			_abrir_pausa()
		return

	# Com a pausa aberta, nenhum outro atalho funciona
	if _pausado():
		return

	if event.is_action_pressed("historico"):
		if _historico_aberto():
			Dialogic.History.close_history()
		else:
			Dialogic.History.open_history()
		return

	# Com o histórico aberto, só ele e Esc funcionam
	if _historico_aberto():
		return

	if event.is_action_pressed("pular_texto"):
		Dialogic.Inputs.auto_skip.enabled = true
	elif event.is_action_pressed("auto_avanco"):
		Dialogic.Inputs.auto_advance.enabled_forced = not Dialogic.Inputs.auto_advance.enabled_forced
	elif event.is_action_pressed("esconder_caixa"):
		_alternar_caixa()
	elif event.is_action_pressed("salvar_rapido"):
		Dialogic.Save.save(SLOT_RAPIDO)
	elif event.is_action_pressed("carregar_rapido"):
		if Dialogic.Save.has_slot(SLOT_RAPIDO):
			Dialogic.Save.load(SLOT_RAPIDO)

#region CAIXA DE TEXTO
func _alternar_caixa() -> void:
	if Dialogic.Text.is_textbox_visible():
		_caixa_escondida = true
		Dialogic.Text.hide_textbox()
	else:
		_caixa_escondida = false
		Dialogic.Text.show_textbox()

## Chamado pelo Dialogic quando o jogador tenta avançar o diálogo.
## Se a caixa foi escondida por nós, o clique só a traz de volta, sem avançar.
func _ao_tentar_avancar() -> void:
	if not _caixa_escondida:
		return
	_caixa_escondida = false
	if not Dialogic.Text.is_textbox_visible():
		Dialogic.Inputs.action_was_consumed = true
		Dialogic.Text.show_textbox()
#endregion

#region PAUSA
func _abrir_pausa() -> void:
	Dialogic.paused = true
	_menu_pausa = MenuPausa.new()
	_menu_pausa.continuar_pedido.connect(_fechar_pausa)
	_menu_pausa.menu_principal_pedido.connect(_voltar_ao_menu)
	add_child(_menu_pausa)

func _fechar_pausa() -> void:
	if _menu_pausa:
		_menu_pausa.queue_free()
		_menu_pausa = null
	Dialogic.paused = false

func _voltar_ao_menu() -> void:
	_fechar_pausa()
	_desligar_skip_e_auto()
	saindo_para_menu = true
	await Dialogic.end_timeline(true)
	saindo_para_menu = false
	get_tree().change_scene_to_file(CENA_MENU)

func _desligar_skip_e_auto() -> void:
	Dialogic.Inputs.auto_skip.enabled = false
	Dialogic.Inputs.auto_advance.enabled_forced = false
#endregion

func _alternar_tela_cheia() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

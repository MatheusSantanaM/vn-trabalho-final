extends Node
## Autoload: registra as ações de input do jogo e liga cada uma ao Dialogic 2.
## Os atalhos abaixo correspondem à lista exibida em scripts/controles.gd.

const MenuPausa := preload("res://scenes/menu_pausa.tscn")

const CENA_MENU := "res://scenes/menu.tscn"

## true enquanto o jogador sai para o menu pelo menu de pausa
## (a cena do jogo usa isto para não abrir a tela final nesse caso)
var saindo_para_menu := false

var _menu_pausa: CanvasLayer = null
## true somente quando foi ESTE script que escondeu a caixa de texto
var _caixa_escondida := false

func _ready() -> void:
	# Antes de qualquer avanço de diálogo, o Dialogic avisa por este sinal
	Dialogic.Inputs.dialogic_action_priority.connect(_ao_tentar_avancar)
	Dialogic.timeline_ended.connect(func(): _caixa_escondida = false)
	Dialogic.Choices.question_shown.connect(_ao_mostrar_escolhas)

func _pausado() -> bool:
	return _menu_pausa != null

## O histórico do Dialogic pausa o diálogo; o menu de pausa também.
## Então "pausado, mas sem menu de pausa" significa histórico aberto.
func _historico_aberto() -> bool:
	return Dialogic.paused and not _pausado()

func _input(event: InputEvent) -> void:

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
	elif event.is_action_pressed("esconder_dialogo"):
		_alternar_caixa()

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

#region ESCOLHAS
## Pinta o texto de cada escolha com a cor do personagem dono dela
## (a cor definida no editor de personagens do Dialogic, a mesma do nome na caixa de texto).
## Sem "quem" no .dtl, a escolha é da Mikaely (a protagonista).
## No .dtl, para uma escolha do Roberto:   - Texto da escolha | [quem="roberto"]
const DONO_PADRAO := "mikaely"

func _ao_mostrar_escolhas(info: Dictionary) -> void:
	for escolha in info.choices:
		if not escolha.visible:
			continue
		var botao = Dialogic.Choices.get_choice_button(escolha.button_index)
		var personagem = DialogicResourceUtil.get_character_resource(escolha.get("quem", DONO_PADRAO))
		if botao == null or personagem == null:
			continue
		var cor: Color = personagem.color
		botao.add_theme_color_override("font_color", cor)
		# Ao passar o mouse, focar ou clicar, o texto clareia um pouco para dar retorno visual
		for estado in ["font_hover_color", "font_focus_color", "font_pressed_color"]:
			botao.add_theme_color_override(estado, cor.lightened(0.45))
#endregion

#region PAUSA
func _abrir_pausa() -> void:
	Dialogic.paused = true
	_menu_pausa = MenuPausa.instantiate()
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

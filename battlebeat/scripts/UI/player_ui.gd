extends Control

signal turn_submitted(submission)

const Action = preload("res://scripts/Resources/Action.gd")
const TurnSubmission = preload("res://scripts/Resources/TurnSubmission.gd")

@onready var health_value_label: Label = find_child("HealthValueLabel")
@onready var stamina_value_label: Label = find_child("StaminaValueLabel")
@onready var selected_actions_label: Label = find_child("SelectedActionsLabel")
@onready var confirm_button: Button = find_child("ConfirmButton")
@onready var action_buttons_container = find_child("AttackButton").get_parent()
@onready var finta_check_box: CheckBox = find_child("FintaCheckBox")


var player_id: int
var selected_actions: Array[Action] = []
const MAX_ACTIONS = 3

func _ready():
	confirm_button.disabled = true

# Chamada para adicionar uma ação à nossa lista.
func _add_action(action_type: Action.ActionType):
	if selected_actions.size() < MAX_ACTIONS:
		selected_actions.append(Action.new(action_type))
		_update_selected_actions_display()
	
	if selected_actions.size() == MAX_ACTIONS:
		# Desabilita os botões de ação e habilita o de confirmação.
		for button in action_buttons_container.get_children():
			button.disabled = true
		confirm_button.disabled = false

# Atualiza o texto que mostra as ações selecionadas.
func _update_selected_actions_display():
	var display_text = "Ações: "
	for action in selected_actions:
		display_text += "[%s] " % Action.ActionType.keys()[action.type]
	# Preenche os espaços vazios
	for i in range(MAX_ACTIONS - selected_actions.size()):
		display_text += "[ ] "
	selected_actions_label.text = display_text

# --- Funções conectadas aos sinais dos botões ---

func _on_attack_button_pressed():
	_add_action(Action.ActionType.ATTACK)

func _on_defend_button_pressed():
	_add_action(Action.ActionType.DEFEND)

func _on_move_left_button_pressed():
	_add_action(Action.ActionType.MOVE_LEFT)

func _on_move_right_button_pressed():
	_add_action(Action.ActionType.MOVE_RIGHT)

func _on_confirm_button_pressed():
	if selected_actions.size() == MAX_ACTIONS:
		# MUDANÇA AQUI: Capturamos o estado do CheckBox
		var finta_is_active = finta_check_box.button_pressed
		var submission = TurnSubmission.new(player_id, selected_actions, finta_is_active) 
		emit_signal("turn_submitted", submission)
		self.hide()
		
func update_display(player_state: PlayerState, advantage_level: float):
	if not player_state:
		return

	# Atualiza o texto de vida e vigor
	health_value_label.text = "Vida: %d" % player_state.health
	stamina_value_label.text = "Vigor: %.1f" % player_state.stamina
	
	# Atualiza a exibição da base atual, convertendo o enum para texto
	var base_name = Constants.Base.keys()[player_state.current_base]
	# Podemos adicionar aqui um label para a Base no futuro, por enquanto vamos usar o de ações
	selected_actions_label.text = "Base: %s" % base_name
	
	var can_use_finta = (player_id == 1 and advantage_level > 0) or (player_id == 2 and advantage_level < 0)
	finta_check_box.disabled = not can_use_finta
	if not can_use_finta:
		finta_check_box.button_pressed = false # Desmarca se não puder usar

func reset_for_new_turn():
	selected_actions.clear()
	confirm_button.disabled = true
	# Habilita os botões de ação novamente
	for button in action_buttons_container.get_children():
		button.disabled = false
	_update_selected_actions_display()
	finta_check_box.button_pressed = false
	self.show()

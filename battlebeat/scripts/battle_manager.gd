extends Node2D

const BattleState = preload("res://scripts/Resources/BattleState.gd")
const TurnSubmission = preload("res://scripts/Resources/TurnSubmission.gd")
const Action = preload("res://scripts/Resources/Action.gd")
const TurnResolver = preload("res://scripts/TurnResolver.gd")
const PlayerUI = preload("res://player_ui.tscn") # Carregamos a cena da UI

# --- Variáveis de Estado ---
var battle_state: BattleState
var turn_resolver: TurnResolver

# --- Referências aos Nós da Cena ---
@onready var player1_node = $"/root/BattleScene/Player1"
@onready var player2_node = $"/root/BattleScene/Player2"
@onready var hud_layer = $"/root/BattleScene/HUD"
@onready var advantage_bar = hud_layer.find_child("AdvantageBar")

# --- Variáveis para o fluxo do turno ---
var player1_ui: Control
var player2_ui: Control
var p1_submission: TurnSubmission = null
var p2_submission: TurnSubmission = null

func _ready():
	battle_state = BattleState.new()
	turn_resolver = TurnResolver.new()
	
	battle_state.initialize_new_battle()
	battle_state.player_1_state.id = 1
	battle_state.player_2_state.id = 2
	
	player1_node.set_state(battle_state.player_1_state)
	player2_node.set_state(battle_state.player_2_state)
	
	_setup_player_uis()
	
	start_turn_sequence()

func _setup_player_uis():
	# CORREÇÃO REAL APLICADA AQUI:
	# O método correto é .instantiate()
	player1_ui = PlayerUI.instantiate()
	player1_ui.player_id = 1
	player1_ui.name = "Player1_UI"
	player1_ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	hud_layer.add_child(player1_ui)
	
	# CORREÇÃO REAL APLICADA AQUI:
	player2_ui = PlayerUI.instantiate()
	player2_ui.player_id = 2
	player2_ui.name = "Player2_UI"
	player2_ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	hud_layer.add_child(player2_ui)

	player1_ui.turn_submitted.connect(_on_turn_submitted)
	player2_ui.turn_submitted.connect(_on_turn_submitted)

func start_turn_sequence():
	p1_submission = null
	p2_submission = null
	
	_update_visuals()
	
	# Precisamos adicionar uma função de reset na PlayerUI para isso funcionar perfeitamente
	# Por enquanto, apenas mostramos.
	player1_ui.show()
	player2_ui.show()
	print("\n--- TURNO %d: ESPERANDO INPUT DOS JOGADORES ---" % (battle_state.turn_count + 1))

func _on_turn_submitted(submission: TurnSubmission):
	if submission.player_id == 1:
		p1_submission = submission
		print("BattleManager: Submissão do Jogador 1 recebida.")
	else:
		p2_submission = submission
		print("BattleManager: Submissão do Jogador 2 recebida.")
	
	if p1_submission != null and p2_submission != null:
		print("Ambas as submissões recebidas. Resolvendo o turno...")
		resolve_current_turn()

func resolve_current_turn():
	var results = turn_resolver.resolve_turn(battle_state, p1_submission, p2_submission)
	self.battle_state = results["new_state"]
	
	var timer = get_tree().create_timer(1.5)
	await timer.timeout
	
	start_turn_sequence()

func _update_visuals():
	player1_node.update_visuals(true)
	player2_node.update_visuals(true)
	advantage_bar.value = battle_state.advantage_level

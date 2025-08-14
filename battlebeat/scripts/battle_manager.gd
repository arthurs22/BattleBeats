extends Node2D

const BattleState = preload("res://scripts/Resources/BattleState.gd")
const TurnSubmission = preload("res://scripts/Resources/TurnSubmission.gd")
const Action = preload("res://scripts/Resources/Action.gd")
const TurnResolver = preload("res://scripts/TurnResolver.gd")
const PlayerUI = preload("res://player_ui.tscn") # Carregamos a cena da UI



# --- Variáveis de Estado ---
var battle_state: BattleState
var turn_resolver: TurnResolver

@export var hud_layer: CanvasLayer
@export var world_node: Node2D

@export var player_scene: PackedScene
var player1_node: Node2D 
var player2_node: Node2D




@onready var advantage_bar = hud_layer.find_child("AdvantageBar")
@onready var feedback_label: Label = hud_layer.find_child("FeedbackLabel")
# --- Variáveis para o fluxo do turno ---
var player1_ui: Control
var player2_ui: Control
var p1_submission: TurnSubmission = null
var p2_submission: TurnSubmission = null



func _ready():
	# Validação dos nós essenciais
	if not world_node:
		push_error("Nó 'World' não encontrado como irmão do BattleManager!")
		return
	if not hud_layer:
		push_error("Nó 'HUD' (CanvasLayer) não encontrado como irmão do BattleManager!")
		return
	if not player_scene:
		push_error("A cena do jogador (Player Scene) não foi definida no BattleManager!")
		return

	# Instancia os jogadores e os adiciona ao NÓ CORRETO (World)
	player1_node = player_scene.instantiate()
	player1_node.name = "Player1"
	world_node.add_child(player1_node) # MUDANÇA CRÍTICA
	
	player2_node = player_scene.instantiate()
	player2_node.name = "Player2"
	world_node.add_child(player2_node) # MUDANÇA CRÍTICA

	# O resto da função continua exatamente o mesmo
	battle_state = BattleState.new()
	turn_resolver = TurnResolver.new()
	
	battle_state.initialize_new_battle()
	battle_state.player_1_state.id = 1
	battle_state.player_2_state.id = 2
	
	player1_node.set_state(battle_state.player_1_state)
	player2_node.set_state(battle_state.player_2_state)
	
	player1_node.update_visuals(false)
	player2_node.update_visuals(false)
	
	_setup_player_uis()
	
	start_turn_sequence()


func _setup_player_uis():
	# --- Constante para a margem ---
	var margin = 20.0

	# --- Jogador 1 ---
	player1_ui = PlayerUI.instantiate()
	player1_ui.player_id = 1
	player1_ui.name = "Player1_UI"
	hud_layer.add_child(player1_ui)
	
	# MUDANÇA AQUI: Posicionamento manual com margens
	player1_ui.set_anchor(SIDE_LEFT, 0.0)  # Âncora esquerda em 0% da tela
	player1_ui.set_anchor(SIDE_TOP, 0.0)   # Âncora superior em 0% da tela
	player1_ui.set_anchor(SIDE_RIGHT, 0.0) # Âncora direita em 0% da tela
	player1_ui.set_anchor(SIDE_BOTTOM, 0.0)# Âncora inferior em 0% da tela
	player1_ui.set_offset(SIDE_LEFT, margin) # Offset esquerdo = margem
	player1_ui.set_offset(SIDE_TOP, margin)  # Offset superior = margem
	
	# --- Jogador 2 ---
	player2_ui = PlayerUI.instantiate()
	player2_ui.player_id = 2
	player2_ui.name = "Player2_UI"
	hud_layer.add_child(player2_ui)

	# MUDANÇA AQUI: Posicionamento manual com margens
	player2_ui.set_anchor(SIDE_LEFT, 1.0)   # Âncora esquerda em 100% da tela
	player2_ui.set_anchor(SIDE_TOP, 0.0)    # Âncora superior em 0% da tela
	player2_ui.set_anchor(SIDE_RIGHT, 1.0)  # Âncora direita em 100% da tela
	player2_ui.set_anchor(SIDE_BOTTOM, 0.0) # Âncora inferior em 0% da tela
	
	# Para alinhar à direita, o offset esquerdo precisa ser negativo
	# (o tamanho do próprio elemento) menos a margem.
	var p2_width = player2_ui.get_custom_minimum_size().x
	player2_ui.set_offset(SIDE_LEFT, -p2_width - margin)
	player2_ui.set_offset(SIDE_TOP, margin)

	# --- Sinais ---
	player1_ui.turn_submitted.connect(_on_turn_submitted)
	player2_ui.turn_submitted.connect(_on_turn_submitted)
	
func start_turn_sequence():
	p1_submission = null
	p2_submission = null
	
	_update_visuals()
	
	
		# Reseta as UIs para o novo turno
	player1_ui.reset_for_new_turn()
	player2_ui.reset_for_new_turn()
	
	print("\n--- TURNO %d: ESPERANDO INPUT DOS JOGADORES ---" % (battle_state.turn_count + 1))
	print("P1 Base: %s | P2 Base: %s" % [Constants.Base.keys()[battle_state.player_1_state.current_base], Constants.Base.keys()[battle_state.player_2_state.current_base]])
	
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
	player1_ui.hide()
	player2_ui.hide()
	feedback_label.hide()
	
	var results = turn_resolver.resolve_turn(battle_state, p1_submission, p2_submission)
	var event_log_for_debug = results["event_log"]
	var feedback_log = results["feedback_log"] # PEGAMOS NOSSA NOVA LISTA
	
	print("Event Log do Turno (Lógica): ", event_log_for_debug)
	
	await _play_event_sequence(feedback_log) # PASSAMOS A LISTA DE FEEDBACK
	
	self.battle_state = results["new_state"]
	
	await get_tree().create_timer(1.0).timeout
	
	start_turn_sequence()
	
func _play_event_sequence(feedback_log: Array): # Agora recebe feedback_log
	for event in feedback_log: # Itera sobre os objetos de FeedbackEvent
		var message = event.get_message() # Chama a função que sabemos que existe
		
		if not message.is_empty():
			feedback_label.text = message
			feedback_label.show()
			
			await get_tree().create_timer(event.wait_time).timeout
			feedback_label.hide()

	print("Sequência de feedback concluída.")


func _get_feedback_message_for_event(event: Dictionary) -> String:
	# Placeholder para o Passo 2. O Passo 3 vai dar vida a isto.
	match event.type:
		"turn_start", "beat_end", "maintenance_start", "maintenance_end", "base_changed", "stamina_change", "pushback", "dodge_success", "pressure_bonus_activated", "counter_stance_activated":
			return "" # Ignoramos eventos "silenciosos" ou puramente mecânicos por enquanto.
		_:
			# Retornamos uma versão legível do nome do evento.
			var event_name = event.type.replace("_", " ").capitalize()
			return event_name
func _update_visuals():
	player1_node.update_visuals(true)
	player2_node.update_visuals(true)
	
	if player1_ui:
		# MUDANÇA AQUI: Não passamos mais a vantagem.
		player1_ui.update_display(battle_state.player_1_state, 0.0) # O segundo argumento é ignorado.
	if player2_ui:
		player2_ui.update_display(battle_state.player_2_state, 0.0)

	advantage_bar.value = battle_state.advantage_level

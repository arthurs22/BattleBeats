extends Node

const BattleState = preload("res://scripts/Resources/BattleState.gd")
const TurnSubmission = preload("res://scripts/Resources/TurnSubmission.gd")
const Action = preload("res://scripts/Resources/Action.gd")
const PlayerState = preload("res://scripts/Resources/PlayerState.gd")
const Constants = preload("res://scripts/global/Constants.gd")
const PriorityCalculator = preload("res://scripts/PriorityCalculator.gd")


const NeutroStrategy = preload("res://scripts/Strategy/NeutroStrategy.gd")
const PressaoStrategy = preload("res://scripts/Strategy/PressaoStrategy.gd")
const DancaStrategy = preload("res://scripts/Strategy/DancaStrategy.gd")
const PunicaoStrategy = preload("res://scripts/Strategy/PunicaoStrategy.gd")
func _ready():
	print("--- INICIANDO TESTE DE ESTRATÉGIA (BASE DANÇA) ---")
	
	var turn_resolver = TurnResolver.new()
	var battle_state = BattleState.new()
	battle_state.initialize_new_battle()
	
	# Cenário:
	# P1 (Neutro) na pos 1.
	# P2 (Dança) na pos 7, quer usar o "Passo Rápido" para se mover 2 casas.
	battle_state.player_1_state.id = 1
	battle_state.player_2_state.id = 2
	battle_state.player_2_state.position = 7
	battle_state.player_2_state.current_base = Constants.Base.DANCA

	# Ações: P2 se move para a esquerda (deve mover 2 casas). P1 não faz nada.
	var p1_actions: Array[Action] = [Action.new(Action.ActionType.DEFEND), Action.new(Action.ActionType.DEFEND), Action.new(Action.ActionType.DEFEND)]
	var p2_actions: Array[Action] = [Action.new(Action.ActionType.MOVE_LEFT), Action.new(Action.ActionType.DEFEND), Action.new(Action.ActionType.DEFEND)]

	var p1_submission = TurnSubmission.new(1, p1_actions, false)
	var p2_submission = TurnSubmission.new(2, p2_actions, false)

	var results = turn_resolver.resolve_turn(battle_state, p1_submission, p2_submission)
	var new_battle_state: BattleState = results["new_state"]
	
	print("\n--- ESTADO FINAL DO TURNO ---")
	print("Posição P1: %d" % new_battle_state.player_1_state.position)
	print("Posição P2: %d" % new_battle_state.player_2_state.position)

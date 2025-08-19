# TurnResolver.gd
# O cérebro do jogo. Contém a lógica pura de resolução de turnos.
class_name TurnResolver
extends Object

# --- Pré-carregamentos de Estruturas de Dados e Lógica ---
const BattleState = preload("res://scripts/Resources/BattleState.gd")
const TurnSubmission = preload("res://scripts/Resources/TurnSubmission.gd")
const Action = preload("res://scripts/Resources/Action.gd")
const PlayerState = preload("res://scripts/Resources/PlayerState.gd")
const Constants = preload("res://scripts/global/Constants.gd")
const PriorityCalculator = preload("res://scripts/PriorityCalculator.gd")

# --- Pré-carregamentos de Estratégias de Base ---
const NeutroStrategy = preload("res://scripts/Strategy/NeutroStrategy.gd")
const PressaoStrategy = preload("res://scripts/Strategy/PressaoStrategy.gd")
const DancaStrategy = preload("res://scripts/Strategy/DancaStrategy.gd")
const PunicaoStrategy = preload("res://scripts/Strategy/PunicaoStrategy.gd")

# --- Pré-carregamentos das Classes de Feedback Visual ---
const FeedbackEvent = preload("res://scripts/FeedbackEvents/FeedbackEvent.gd")
const BeatStartEvent = preload("res://scripts/FeedbackEvents/BeatStartEvent.gd")
const PriorityWinEvent = preload("res://scripts/FeedbackEvents/PriorityWinEvent.gd")
const PriorityClashEvent = preload("res://scripts/FeedbackEvents/PriorityClashEvent.gd")
const DamageDealtEvent = preload("res://scripts/FeedbackEvents/DamageDealtEvent.gd")
const AttackBlockedEvent = preload("res://scripts/FeedbackEvents/AttackBlockedEvent.gd")
const AttackWhiffEvent = preload("res://scripts/FeedbackEvents/AttackWhiffEvent.gd")
const MoveFeedbackEvent = preload("res://scripts/FeedbackEvents/MoveFeedbackEvent.gd")


var _priority_calculator: PriorityCalculator
var _strategy_map: Dictionary = {}

# O Construtor: Prepara o TurnResolver para ser usado.
func _init():
	_strategy_map[Constants.Base.NEUTRA] = NeutroStrategy.new()
	_strategy_map[Constants.Base.PRESSAO] = PressaoStrategy.new()
	_strategy_map[Constants.Base.DANCA] = DancaStrategy.new()
	_strategy_map[Constants.Base.PUNICAO] = PunicaoStrategy.new()
	_priority_calculator = PriorityCalculator.new()

# A Função Principal: Orquestra a resolução do turno.
func resolve_turn(current_state: BattleState, p1_submission: TurnSubmission, p2_submission: TurnSubmission) -> Dictionary:
	var new_state: BattleState = current_state.duplicate(true)
	var event_log: Array[Dictionary] = []
	var feedback_log: Array[FeedbackEvent] = []

	new_state.turn_count += 1
	event_log.append({"type": "turn_start", "turn_number": new_state.turn_count})
	
	var p1_prev_action: Action = null
	var p2_prev_action: Action = null

	for i in range(3):
		var beat_number = i + 1
		event_log.append({"type": "beat_start", "beat": beat_number})
		feedback_log.append(BeatStartEvent.new(beat_number))
		
		var p1_action: Action = p1_submission.actions[i]
		var p2_action: Action = p2_submission.actions[i]
		var p1_state: PlayerState = new_state.player_1_state
		var p2_state: PlayerState = new_state.player_2_state
		
		if not _is_in_range(p1_state, p2_state):
			event_log.append({"type": "no_interaction", "reason": "out_of_range", "beat": beat_number})
			_execute_solo_action(1, p1_action, new_state, event_log, feedback_log, beat_number)
			_execute_solo_action(2, p2_action, new_state, event_log, feedback_log, beat_number)
		else:
			event_log.append({"type": "interaction", "reason": "in_range", "beat": beat_number})
			var p1_strategy = _get_strategy_for_base(p1_state.current_base)
			var p2_strategy = _get_strategy_for_base(p2_state.current_base)
			
			var p1_priority = _priority_calculator.calculate(p1_action, p1_state, p2_state.current_base, new_state.advantage_level, p1_strategy, beat_number)
			var p2_priority = _priority_calculator.calculate(p2_action, p2_state, p1_state.current_base, -new_state.advantage_level, p2_strategy, beat_number)
			event_log.append({"type": "priority_calculated", "p1_priority": p1_priority, "p2_priority": p2_priority})
			
			if p1_priority > p2_priority:
				_execute_winner_action(1, p1_action, p2_action, p1_prev_action, p2_prev_action, new_state, event_log, feedback_log, beat_number)
			elif p2_priority > p1_priority:
				_execute_winner_action(2, p2_action, p1_action, p2_prev_action, p1_prev_action, new_state, event_log, feedback_log, beat_number)
			else:
				event_log.append({"type": "priority_clash", "beat": beat_number})
				feedback_log.append(PriorityClashEvent.new())
				_apply_stamina_cost(p1_state, p2_state, p1_action, new_state, event_log, beat_number)
				_apply_stamina_cost(p2_state, p1_state, p2_action, new_state, event_log, beat_number)
			
		p1_prev_action = p1_action
		p2_prev_action = p2_action
		event_log.append({"type": "beat_end", "beat": beat_number})

	_apply_maintenance_phase(new_state, p1_submission, p2_submission, event_log)
	
	return {"new_state": new_state, "event_log": event_log, "feedback_log": feedback_log}

# --- FUNÇÕES AUXILIARES DE EXECUÇÃO ---
func _execute_winner_action(winner_id: int, winner_action: Action, loser_action: Action, winner_prev_action: Action, loser_prev_action: Action, state: BattleState, event_log: Array, feedback_log: Array, beat_number: int):
	event_log.append({"type": "priority_win", "winner_id": winner_id, "beat": beat_number})
	feedback_log.append(PriorityWinEvent.new(winner_id))
	
	var winner_state = state.player_1_state if winner_id == 1 else state.player_2_state
	var loser_state = state.player_2_state if winner_id == 1 else state.player_1_state

	_apply_stamina_cost(winner_state, loser_state, winner_action, state, event_log, beat_number)
	_apply_stamina_cost(loser_state, winner_state, loser_action, state, event_log, beat_number)
	
	match winner_action.type:
		Action.ActionType.ATTACK:
			_apply_attack(winner_id, loser_action, loser_prev_action, state, event_log, feedback_log, beat_number)
		Action.ActionType.MOVE_LEFT:
			_apply_move(winner_id, -1, state, event_log, feedback_log) # A correção está aqui
		Action.ActionType.MOVE_RIGHT:
			_apply_move(winner_id, 1, state, event_log, feedback_log) # E aqui
		Action.ActionType.DEFEND:
			_apply_defend(winner_id, loser_action, state, event_log, feedback_log, beat_number)
func _execute_solo_action(player_id: int, action: Action, state: BattleState, event_log: Array, feedback_log: Array, beat_number: int):
	var player_state = state.player_1_state if player_id == 1 else state.player_2_state
	var opponent_state = state.player_2_state if player_id == 1 else state.player_1_state
	
	_apply_stamina_cost(player_state, opponent_state, action, state, event_log, beat_number)
	
	match action.type:
		Action.ActionType.MOVE_LEFT:
			_apply_move(player_id, -1, state, event_log, feedback_log)
		Action.ActionType.MOVE_RIGHT:
			_apply_move(player_id, 1, state, event_log, feedback_log)
		Action.ActionType.ATTACK:
			event_log.append({"type": "attack_whiff", "attacker_id": player_id, "reason": "out_of_range"})
			feedback_log.append(AttackWhiffEvent.new(player_id))
			# Lógica de mudança de Vantagem
			var advantage_gain = 0.5 if player_id == 2 else -0.5
			state.advantage_level = clamp(state.advantage_level + advantage_gain, -5.0, 5.0)
			event_log.append({"type": "advantage_changed", "new_level": state.advantage_level, "reason": "whiff"})
		Action.ActionType.DEFEND:
			event_log.append({"type": "defense_stance", "player_id": player_id})

# --- FUNÇÕES DE APLICAÇÃO DE EFEITO ---

func _apply_move(player_id: int, direction: int, state: BattleState, event_log: Array, feedback_log: Array):
	var player_state = state.player_1_state if player_id == 1 else state.player_2_state
	var opponent_state = state.player_2_state if player_id == 1 else state.player_1_state
	var strategy = _get_strategy_for_base(player_state.current_base)
	var move_distance = strategy.get_move_distance(player_state)
	var target_pos = player_state.position + (direction * move_distance)
	
	if move_distance > 1:
		var intermediate_pos = player_state.position + direction
		if intermediate_pos == opponent_state.position:
			target_pos = intermediate_pos
	
	if target_pos == opponent_state.position:
		event_log.append({"type": "move_blocked", "player_id": player_id, "target_pos": target_pos})
		feedback_log.append(MoveFeedbackEvent.new(player_id, player_state.position)) # LINHA ADICIONADA
		return
		
	player_state.position = clamp(target_pos, 1, state.grid_size)
	event_log.append({"type": "move_success", "player_id": player_id, "new_position": player_state.position, "distance": move_distance})

func _apply_attack(attacker_id: int, opponent_action: Action, opponent_previous_action: Action, state: BattleState, event_log: Array, feedback_log: Array, beat_number: int):
	var attacker_state = state.player_1_state if attacker_id == 1 else state.player_2_state
	var defender_state = state.player_2_state if attacker_id == 1 else state.player_1_state
	var defender_id = 2 if attacker_id == 1 else 1
	
	if not _is_in_range(attacker_state, defender_state):
		event_log.append({"type": "attack_whiff", "attacker_id": attacker_id, "reason": "out_of_range"})
		feedback_log.append(AttackWhiffEvent.new(attacker_id))
		# Lógica de Vantagem aqui
		return

	var attacker_strategy = _get_strategy_for_base(attacker_state.current_base)
	var damage_dealt = float(attacker_state.base_damage)
	
	var was_blocked = (opponent_action.type == Action.ActionType.DEFEND)
	if was_blocked:
		damage_dealt = 0 # Dano é zerado se bloqueado
		event_log.append({"type": "attack_blocked", "defender_id": defender_id})
		# NOTE: Não adicionamos feedback de bloqueio aqui porque a DEFESA vencedora já cuida disso.
	
	# Modificador de dano é aplicado DEPOIS de verificar o bloqueio
	damage_dealt = attacker_strategy.modify_attack_damage(damage_dealt, attacker_state, opponent_previous_action)

	attacker_strategy.on_successful_attack(attacker_state, state, event_log)

	if damage_dealt > 0:
		defender_state.health -= int(damage_dealt)
		event_log.append({"type": "damage_dealt", "attacker_id": attacker_id, "defender_id": defender_id, "damage": int(damage_dealt), "new_health": defender_state.health})
		feedback_log.append(DamageDealtEvent.new(attacker_id, int(damage_dealt)))

func _apply_defend(winner_id: int, loser_action: Action, state: BattleState, event_log: Array, feedback_log: Array, beat_number: int):
	event_log.append({"type": "defense_stance", "player_id": winner_id})
	
	if loser_action.type == Action.ActionType.ATTACK:
		event_log.append({"type": "attack_blocked", "defender_id": winner_id, "beat": beat_number})
		feedback_log.append(AttackBlockedEvent.new(winner_id))
		
		var defender_state = state.player_1_state if winner_id == 1 else state.player_2_state
		var attacker_state = state.player_2_state if winner_id == 1 else state.player_1_state
		var defender_strategy = _get_strategy_for_base(defender_state.current_base)
		
		# Lógica de "Defesa Sólida"
		if beat_number == 1:
			defender_state.stamina = min(defender_state.stamina + 1.0, defender_state.max_stamina)
			event_log.append({"type": "stamina_change", "player_id": winner_id, "cost": -1.0, "new_stamina": defender_state.stamina, "reason": "solid_defense_bonus"})
		
		defender_strategy.on_successful_block(defender_state, attacker_state, state, event_log)

# --- FUNÇÕES DE CUSTO E MANUTENÇÃO ---

func _apply_stamina_cost(player_state: PlayerState, opponent_state: PlayerState, action: Action, state: BattleState, event_log: Array, beat_number: int):
	var base_cost = 0.0
	match action.type:
		Action.ActionType.ATTACK:
			base_cost = 1.5
			if beat_number == 1: base_cost -= 0.5
		Action.ActionType.MOVE_LEFT, Action.ActionType.MOVE_RIGHT:
			base_cost = 1.0
	
	if base_cost == 0.0: return

	var strategy = _get_strategy_for_base(player_state.current_base)
	var final_cost = strategy.modify_stamina_cost(base_cost, action, player_state, opponent_state)

	player_state.stamina = max(0.0, player_state.stamina - final_cost)

	event_log.append({"type": "stamina_change", "player_id": player_state.id, "cost": final_cost, "new_stamina": player_state.stamina, "reason": "action_cost", "beat": beat_number})

func _apply_maintenance_phase(state: BattleState, p1_sub: TurnSubmission, p2_sub: TurnSubmission, event_log: Array):
	event_log.append({"type": "maintenance_start"})
	
	# Lógica de Custo de Finta
	if p1_sub.finta_activated:
		state.player_1_state.stamina -= 3.0 # Custo da Finta
		event_log.append({"type": "stamina_change", "player_id": 1, "cost": 3.0, "reason": "finta_cost"})
	if p2_sub.finta_activated:
		state.player_2_state.stamina -= 3.0
		event_log.append({"type": "stamina_change", "player_id": 2, "cost": 3.0, "reason": "finta_cost"})
	
	# Lógica de Mudança de Base
	state.player_1_state.current_base = _get_base_from_action(p1_sub.actions[2], p1_sub.finta_activated)
	state.player_2_state.current_base = _get_base_from_action(p2_sub.actions[2], p2_sub.finta_activated)
	event_log.append({"type": "base_changed", "player_id": 1, "new_base": Constants.Base.keys()[state.player_1_state.current_base]})
	event_log.append({"type": "base_changed", "player_id": 2, "new_base": Constants.Base.keys()[state.player_2_state.current_base]})
	
	# Lógica de Recuperação de Vigor
	var p1_had_attack = p1_sub.actions.any(func(a): return a.type == Action.ActionType.ATTACK)
	var p2_had_attack = p2_sub.actions.any(func(a): return a.type == Action.ActionType.ATTACK)
	var p1_recovery = 2.0 if p1_had_attack else 4.0
	var p2_recovery = 2.0 if p2_had_attack else 4.0
	state.player_1_state.stamina += p1_recovery
	state.player_2_state.stamina += p2_recovery
	event_log.append({"type": "stamina_change", "player_id": 1, "cost": -p1_recovery, "reason": "turn_recovery"})
	event_log.append({"type": "stamina_change", "player_id": 2, "cost": -p2_recovery, "reason": "turn_recovery"})
	
	# Clamp do Vigor
	state.player_1_state.stamina = min(state.player_1_state.stamina, state.player_1_state.max_stamina)
	state.player_2_state.stamina = min(state.player_2_state.stamina, state.player_2_state.max_stamina)
	
	event_log.append({"type": "maintenance_end"})

# --- FUNÇÕES DE UTILIDADE ---

func _get_base_from_action(action: Action, finta_active: bool) -> Constants.Base:
	var base_map = {
		Action.ActionType.ATTACK: Constants.Base.PRESSAO,
		Action.ActionType.MOVE_LEFT: Constants.Base.DANCA,
		Action.ActionType.MOVE_RIGHT: Constants.Base.DANCA,
		Action.ActionType.DEFEND: Constants.Base.PUNICAO
	}
	var resulting_base = base_map.get(action.type, Constants.Base.NEUTRA)
	
	if finta_active:
		match resulting_base:
			Constants.Base.PRESSAO: return Constants.Base.PUNICAO
			Constants.Base.DANCA: return Constants.Base.PRESSAO
			Constants.Base.PUNICAO: return Constants.Base.DANCA
	
	return resulting_base

func _get_strategy_for_base(base: Constants.Base) -> BaseStrategy:
	return _strategy_map.get(base, _strategy_map[Constants.Base.NEUTRA])

func _is_in_range(p1_state: PlayerState, p2_state: PlayerState) -> bool:
	return abs(p1_state.position - p2_state.position) <= 1

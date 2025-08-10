# TurnResolver.gd
# O cérebro do jogo. Esta classe contém a lógica pura de resolução de turnos.
# Ela é "sem estado": recebe um estado, calcula e retorna um novo estado.
class_name TurnResolver
extends Object

# -- Pré-carregando nossas estruturas de dados e classes auxiliares --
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

# -- Variáveis de classe --
var _priority_calculator: PriorityCalculator
var _strategy_map: Dictionary = {}

# A função principal que orquestra todo o processo de resolução de um turno.
func resolve_turn(current_state: BattleState, p1_submission: TurnSubmission, p2_submission: TurnSubmission) -> Dictionary:
	# 1. PREPARAÇÃO
	var new_state: BattleState = current_state.duplicate(true)
	var event_log: Array[Dictionary] = []
	
	new_state.turn_count += 1
	event_log.append({"type": "turn_start", "turn_number": new_state.turn_count})
	
	# DIVIDA TÉCNICA: Precisamos rastrear as ações anteriores. Por enquanto, inicializamos como null.
	var p1_prev_action: Action = null
	var p2_prev_action: Action = null

	# 2. FASE DE RESOLUÇÃO (As 3 Batidas)
	for i in range(3):
		var beat_number = i + 1
		event_log.append({"type": "beat_start", "beat": beat_number})
		
		var p1_action: Action = p1_submission.actions[i]
		var p2_action: Action = p2_submission.actions[i]
		var p1_state: PlayerState = new_state.player_1_state
		var p2_state: PlayerState = new_state.player_2_state
		
		var p1_strategy = _get_strategy_for_base(p1_state.current_base)
		var p2_strategy = _get_strategy_for_base(p2_state.current_base)
		
		var p1_priority = _priority_calculator.calculate(p1_action, p1_state, p2_state.current_base, new_state.advantage_level, p1_strategy)
		var p2_priority = _priority_calculator.calculate(p2_action, p2_state, p1_state.current_base, -new_state.advantage_level, p2_strategy)
		
		event_log.append({
			"type": "priority_calculated", 
			"p1_priority": p1_priority, "p1_action": Action.ActionType.keys()[p1_action.type],
			"p2_priority": p2_priority, "p2_action": Action.ActionType.keys()[p2_action.type]
		})
		
		# Compara as prioridades para determinar o vencedor da batida.
		if p1_priority > p2_priority:
			_execute_winner_action(1, p1_action, p2_action, p1_prev_action, p2_prev_action, new_state, event_log)
		elif p2_priority > p1_priority:
			_execute_winner_action(2, p2_action, p1_action, p2_prev_action, p1_prev_action, new_state, event_log)
		else: # CLASH - Prioridades são iguais
			event_log.append({"type": "priority_clash", "beat": beat_number})
			# (Lógica de Clash a ser implementada)
		
		p1_prev_action = p1_action
		p2_prev_action = p2_action
		
		event_log.append({"type": "beat_end", "beat": beat_number})

	# 3. FASE DE MANUTENÇÃO (Pós-Turno)
	_apply_maintenance_phase(new_state, p1_submission, p2_submission, event_log)
	
	# 4. RETORNO
	return { "new_state": new_state, "event_log": event_log }

# --- FUNÇÕES AUXILIARES DE EXECUÇÃO ---

# Função organizadora que chama o efeito correto para a ação vencedora.
func _execute_winner_action(winner_id: int, winner_action: Action, loser_action: Action, winner_prev_action: Action, loser_prev_action: Action, state: BattleState, event_log: Array):
	event_log.append({"type": "priority_win", "winner_id": winner_id})
	
	match winner_action.type:
		Action.ActionType.ATTACK:
			_apply_attack(winner_id, loser_action, loser_prev_action, state, event_log)
		Action.ActionType.MOVE_LEFT:
			_apply_move(winner_id, -1, state, event_log)
		Action.ActionType.MOVE_RIGHT:
			_apply_move(winner_id, 1, state, event_log)
		Action.ActionType.DEFEND:
			_apply_defend(winner_id, state, event_log)

# --- FUNÇÕES DE APLICAÇÃO DE EFEITO ---

# Aplica o movimento a um jogador, consultando a estratégia.
func _apply_move(player_id: int, direction: int, state: BattleState, event_log: Array):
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
		return
		
	player_state.position = clamp(target_pos, 1, state.grid_size)
	event_log.append({"type": "move_success", "player_id": player_id, "new_position": player_state.position, "distance": move_distance})

# Aplica um ataque, consultando a estratégia.
func _apply_attack(attacker_id: int, opponent_action: Action, opponent_previous_action: Action, state: BattleState, event_log: Array):
	var attacker_state = state.player_1_state if attacker_id == 1 else state.player_2_state
	var defender_state = state.player_2_state if attacker_id == 1 else state.player_1_state
	var defender_id = 2 if attacker_id == 1 else 1

	if not _is_in_range(attacker_state, defender_state):
		event_log.append({"type": "attack_whiff", "attacker_id": attacker_id, "reason": "out_of_range"})
		return

	var attacker_strategy = _get_strategy_for_base(attacker_state.current_base)
	var damage_dealt = attacker_strategy.modify_attack_damage(float(attacker_state.base_damage), attacker_state, opponent_previous_action)
	
	var was_blocked = false
	if opponent_action.type == Action.ActionType.DEFEND:
		was_blocked = true
		event_log.append({"type": "attack_blocked", "defender_id": defender_id})
		var defender_strategy = _get_strategy_for_base(defender_state.current_base)
		defender_strategy.on_successful_block(defender_state, attacker_state, state, event_log)
	
	attacker_strategy.on_successful_attack(attacker_state, state, event_log)

	if was_blocked: damage_dealt = 0
	
	if damage_dealt > 0:
		defender_state.health -= int(damage_dealt)
		event_log.append({
			"type": "damage_dealt",
			"attacker_id": attacker_id,
			"defender_id": defender_id,
			"damage": int(damage_dealt),
			"new_health": defender_state.health
		})

func _apply_defend(player_id: int, _state: BattleState, event_log: Array):
	event_log.append({"type": "defense_stance", "player_id": player_id})

# Verifica se dois jogadores estão em alcance de ataque.
func _is_in_range(p1_state: PlayerState, p2_state: PlayerState) -> bool:
	return abs(p1_state.position - p2_state.position) <= 1

# --- FUNÇÕES DE MANUTENÇÃO ---
func _apply_maintenance_phase(state: BattleState, p1_sub: TurnSubmission, p2_sub: TurnSubmission, event_log: Array):
	event_log.append({"type": "maintenance_start"})
	
	var p1_had_attack = p1_sub.actions.any(func(a): return a.type == Action.ActionType.ATTACK)
	var p2_had_attack = p2_sub.actions.any(func(a): return a.type == Action.ActionType.ATTACK)
	
	var p1_recovery = 4.0 if not p1_had_attack else 2.0
	var p2_recovery = 4.0 if not p2_had_attack else 2.0
	
	state.player_1_state.stamina = min(state.player_1_state.max_stamina, state.player_1_state.stamina + p1_recovery)
	state.player_2_state.stamina = min(state.player_2_state.max_stamina, state.player_2_state.stamina + p2_recovery)
	event_log.append({"type": "stamina_change", "player_id": 1, "new_stamina": state.player_1_state.stamina, "reason": "turn_recovery"})
	event_log.append({"type": "stamina_change", "player_id": 2, "new_stamina": state.player_2_state.stamina, "reason": "turn_recovery"})

	var p1_final_action = p1_sub.actions[2]
	var p2_final_action = p2_sub.actions[2]
	
	state.player_1_state.current_base = _get_base_from_action(p1_final_action)
	state.player_2_state.current_base = _get_base_from_action(p2_final_action)
	event_log.append({"type": "base_changed", "player_id": 1, "new_base": Constants.Base.keys()[state.player_1_state.current_base]})
	event_log.append({"type": "base_changed", "player_id": 2, "new_base": Constants.Base.keys()[state.player_2_state.current_base]})

	event_log.append({"type": "maintenance_end"})

func _get_base_from_action(action: Action) -> Constants.Base:
	match action.type:
		Action.ActionType.ATTACK: return Constants.Base.PRESSAO
		Action.ActionType.MOVE_LEFT, Action.ActionType.MOVE_RIGHT: return Constants.Base.DANCA
		Action.ActionType.DEFEND: return Constants.Base.PUNICAO
	return Constants.Base.NEUTRA

# --- FUNÇÕES DE UTILIDADE ---

# Consulta o mapa e retorna a estratégia correspondente para uma Base.
func _get_strategy_for_base(base: Constants.Base) -> BaseStrategy:
	return _strategy_map.get(base, _strategy_map[Constants.Base.NEUTRA])

# O construtor, onde inicializamos nossas dependências.
func _init():
	_strategy_map[Constants.Base.NEUTRA] = NeutroStrategy.new()
	_strategy_map[Constants.Base.PRESSAO] = PressaoStrategy.new()
	_strategy_map[Constants.Base.DANCA] = DancaStrategy.new()
	_strategy_map[Constants.Base.PUNICAO] = PunicaoStrategy.new()
	
	_priority_calculator = PriorityCalculator.new()

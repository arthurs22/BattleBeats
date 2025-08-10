class_name PunicaoStrategy
extends "res://scripts/Strategy/BaseStrategy.gd"
# PunicaoStrategy.gd
# Contém toda a lógica específica da Base PUNIÇÃO.



# Especial: "Contra-Ataque Devastador" tem alta prioridade.
func get_priority_bonus(action: Action, player_state: PlayerState) -> int:
	if action.type == Action.ActionType.ATTACK and player_state.is_punish_bonus_active_this_turn:
		return 50 # Bônus massivo para garantir a punição.
	return 0

# Especial: "Postura de Contra-ataque". Sobrescreve o on_successful_block.
func on_successful_block(blocker_state: PlayerState, _attacker_state: PlayerState, _state: BattleState, event_log: Array):
	blocker_state.is_punish_bonus_active_this_turn = true
	event_log.append({"type": "counter_stance_activated", "player_id": blocker_state.id})
	# Propositalmente não faz nada (não empurra), "absorvendo" o golpe para preparar o contra-ataque.

# Especial: "Contra-Ataque Devastador" e Bônus "Golpe Punitivo"
func modify_attack_damage(current_damage: float, attacker_state: PlayerState, opponent_previous_action: Action) -> float:
	var final_damage = current_damage

	# Bônus do Golpe Punitivo
	if opponent_previous_action and opponent_previous_action.type == Action.ActionType.ATTACK:
		final_damage += 2.0

	# Bônus do Contra-Ataque Devastador
	if attacker_state.is_punish_bonus_active_this_turn:
		attacker_state.is_punish_bonus_active_this_turn = false # Consome o bônus
		final_damage *= 2.5
	
	return final_damage

# Desvantagem: "Passo Pesado"
func modify_stamina_cost(current_cost: float, action: Action, _player_state: PlayerState, _opponent_state: PlayerState) -> float:
	if action.type in [Action.ActionType.MOVE_LEFT, Action.ActionType.MOVE_RIGHT]:
		return current_cost * 2.0
	return current_cost

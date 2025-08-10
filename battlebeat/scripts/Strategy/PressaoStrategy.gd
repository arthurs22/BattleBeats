class_name PressaoStrategy
extends "res://scripts/Strategy/BaseStrategy.gd"

# Bônus: "Pressão Contínua" (Bônus de Prioridade)
func get_priority_bonus(action: Action, player_state: PlayerState) -> int:
	if action.type == Action.ActionType.ATTACK and player_state.is_pressure_bonus_active_this_turn:
		return 5
	return 0

# Bônus: Ativa o bônus de "Pressão Contínua" para o próximo ataque no turno.
func on_successful_attack(attacker_state: PlayerState, _state: BattleState, event_log: Array):
	attacker_state.is_pressure_bonus_active_this_turn = true
	event_log.append({"type": "pressure_bonus_activated", "player_id": attacker_state.id})

# Modificadores de Custo de Vigor
func modify_stamina_cost(current_cost: float, action: Action, player_state: PlayerState, opponent_state: PlayerState) -> float:
	var modified_cost = current_cost
	match action.type:
		Action.ActionType.ATTACK:
			# "Pressão Contínua" (redução de custo)
			if player_state.is_pressure_bonus_active_this_turn:
				modified_cost *= 0.5
				# O bônus é consumido ao ser usado.
				player_state.is_pressure_bonus_active_this_turn = false
		Action.ActionType.DEFEND:
			# Desvantagem: "Bloqueio Frágil"
			modified_cost *= 1.5
		Action.ActionType.MOVE_LEFT, Action.ActionType.MOVE_RIGHT:
			# Bônus: "Aproximação Agressiva"
			var direction = 1 if action.type == Action.ActionType.MOVE_RIGHT else -1
			# Verifica se o jogador está se movendo em direção ao oponente.
			var is_moving_towards = (player_state.id == 1 and direction > 0 and player_state.position < opponent_state.position) or \
								   (player_state.id == 2 and direction < 0 and player_state.position > opponent_state.position)
			if is_moving_towards:
				modified_cost *= 0.5
	return modified_cost

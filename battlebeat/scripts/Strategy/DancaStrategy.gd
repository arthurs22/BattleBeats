# DancaStrategy.gd
# Contém toda a lógica específica da Base DANÇA.
class_name DancaStrategy
extends "res://scripts/Strategy/BaseStrategy.gd"

func get_priority_bonus(action: Action, player_state: PlayerState) -> int:
	if action.type in [Action.ActionType.MOVE_LEFT, Action.ActionType.MOVE_RIGHT]:
		return 15 # Bônus suficiente para vencer uma defesa normal (20 + 15 > 30)
	return 0
	
# Especial: "Passo Rápido"
func get_move_distance(_player_state: PlayerState) -> int:
	return 2

# Desvantagem: "Golpe de Oportunidade"
func modify_attack_damage(current_damage: float, _attacker_state: PlayerState, _opponent_previous_action: Action) -> float:
	return current_damage * 0.75

# Bônus: "Esquiva" - Sobrescreve o comportamento padrão de on_successful_block.
func on_successful_block(blocker_state: PlayerState, _attacker_state: PlayerState, state: BattleState, event_log: Array):
	# Em vez de empurrar o atacante, o jogador da Dança se move para trás.
	var dodge_dir = 1 if blocker_state.id == 2 else -1 # Move para longe do centro
	blocker_state.position = clamp(blocker_state.position + dodge_dir, 1, state.grid_size)
	event_log.append({"type": "dodge_success", "player_id": blocker_state.id, "new_pos": blocker_state.position})

# Bônus: "Esquiva" não custa Vigor.
func modify_stamina_cost(current_cost: float, action: Action, _player_state: PlayerState, _opponent_state: PlayerState) -> float:
	# Se a ação for de defesa, o custo é zero.
	if action.type == Action.ActionType.DEFEND:
		return 0.0
	
	# Para todas as outras ações, o custo permanece o mesmo.
	return current_cost

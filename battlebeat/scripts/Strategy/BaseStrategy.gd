# BaseStrategy.gd
# Esta é a classe base para o Padrão de Projeto Strategy.
# Ela define a "interface" ou o "contrato" que todas as estratégias de Base
# devem seguir. O TurnResolver irá interagir com objetos que herdam desta classe.
class_name BaseStrategy
extends Resource

# --- FUNÇÕES DE MODIFICAÇÃO DE VALORES ---
# Estas funções recebem um valor e retornam ele modificado.

# Modifica a distância de movimento. Usado pelo "Passo Rápido" da Dança.
func get_move_distance(player_state: PlayerState) -> int:
	return 1 # Por padrão, o movimento é de 1 casa.

# Modifica o dano de um ataque.
func modify_attack_damage(current_damage: float, attacker_state: PlayerState, opponent_previous_action: Action) -> float:
	return current_damage # Por padrão, não modifica o dano.

# Modifica o custo de vigor de uma ação.
func modify_stamina_cost(current_cost: float, action: Action, player_state: PlayerState, opponent_state: PlayerState) -> float:
	return current_cost # Por padrão, não modifica o custo.

# Retorna um bônus de prioridade específico da Base.
func get_priority_bonus(action: Action, player_state: PlayerState) -> int:
	return 0 # Por padrão, não há bônus de prioridade.

# --- FUNÇÕES DE EVENTOS (Hooks) ---
# Estas funções são chamadas em momentos específicos para que a estratégia possa reagir.

# Chamada quando um ataque é bloqueado com sucesso pelo jogador desta Base.
func on_successful_block(blocker_state: PlayerState, attacker_state: PlayerState, state: BattleState, event_log: Array):
	# Comportamento padrão de um bloqueio: empurra o atacante.
	# A Base Punição irá sobrescrever isso para NÃO empurrar.
	var push_dir = 1 if attacker_state.id == 1 else -1
	attacker_state.position = clamp(attacker_state.position + push_dir, 1, state.grid_size)
	event_log.append({"type": "pushback", "player_id": attacker_state.id, "new_pos": attacker_state.position, "reason": "blocked_attack"})
	
# Chamada quando um ataque (acertando ou bloqueado) é bem sucedido.
func on_successful_attack(attacker_state: PlayerState, state: BattleState, event_log: Array):
	pass # Por padrão, não faz nada.

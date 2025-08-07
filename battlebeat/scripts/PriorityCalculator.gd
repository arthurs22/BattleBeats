# PriorityCalculator.gd
# Uma classe dedicada com uma única responsabilidade: calcular a prioridade
# total de uma ação com base no estado do jogo.
class_name PriorityCalculator
extends Object # Usamos Object em vez de Node, pois não precisa estar na cena.

# -- Pré-carregamentos de dependências que usaremos --

@warning_ignore("shadowed_global_identifier")
const Action = preload("res://scripts/Resources/Action.gd")

# A única função pública. Recebe todo o contexto necessário.
# Por enquanto, algumas partes estão simplificadas. Vamos completá-las depois.
func calculate(action: Action, player_base: Constants.Base, opponent_base: Constants.Base, advantage_level: float) -> int:
	var base_hierarchy_bonus = _get_base_hierarchy_bonus(player_base, opponent_base)
	var action_priority = _get_base_action_priority(action)
	var advantage_priority_bonus = roundi(advantage_level * 4.0) # Conforme GDD
	
	# Somamos todos os bônus para obter a prioridade final.
	# Mais bônus (das Bases específicas) serão adicionados aqui no futuro.
	return base_hierarchy_bonus + action_priority + advantage_priority_bonus

# --- Funções Auxiliares Privadas (só são chamadas por esta classe) ---

# Calcula o bônus massivo da hierarquia de Bases (Pedra-Papel-Tesoura).
# Conforme GDD: PUNIÇÃO > PRESSÃO > DANÇA > PUNIÇÃO
func _get_base_hierarchy_bonus(player_base: Constants.Base, opponent_base: Constants.Base) -> int:
	if (player_base == Constants.Base.PUNICAO and opponent_base == Constants.Base.PRESSAO) or \
	   (player_base == Constants.Base.PRESSAO and opponent_base == Constants.Base.DANCA) or \
	   (player_base == Constants.Base.DANCA and opponent_base == Constants.Base.PUNICAO):
		return 100 # Um valor massivo que garante a vitória na prioridade.
	
	return 0 # Nenhum bônus se não houver vantagem de Base.

# Retorna a prioridade inerente de cada tipo de ação, usada para desempates.
# Conforme GDD: DEFEND > ATTACK = MOVE
func _get_base_action_priority(action: Action) -> int:
	match action.type:
		Action.ActionType.DEFEND:
			return 30
		Action.ActionType.ATTACK:
			return 20
		Action.ActionType.MOVE_LEFT, Action.ActionType.MOVE_RIGHT:
			return 20
	
	return 0 # Valor padrão seguro.

# Action.gd
# Um objeto de dados que representa uma única ação escolhida pelo jogador.
class_name Action
extends Resource

# Usamos um enum interno para definir os tipos de ação possíveis,
# conforme o nosso GDD Técnico. Estes são os "verbos" do nosso jogo.
enum ActionType {
	ATTACK,
	DEFEND,
	MOVE_LEFT,
	MOVE_RIGHT
}

# A variável que armazena o tipo desta ação específica.
# @export permite que vejamos e editemos isso no Inspector, o que é útil para debug.
@export var type: ActionType

# O construtor. É uma função especial chamada quando criamos um novo objeto.
# Permite criar uma nova ação facilmente a partir do código.
# Ex: var nova_acao = Action.new(Action.ActionType.ATTACK)
func _init(p_action_type: ActionType = ActionType.ATTACK):
	# "p_action_type" é o parâmetro que recebemos (o tipo de ação que queremos).
	# O "= ActionType.ATTACK" define um valor padrão caso nenhum seja fornecido.
	type = p_action_type
	
	
	

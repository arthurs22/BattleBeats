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

# Uma variável para guardar nossa instância da calculadora.
var _priority_calculator: PriorityCalculator

# O construtor é chamado quando criamos um 'new()' TurnResolver.
# Perfeito para preparar suas dependências.
func _init():
	# Criamos uma instância da nossa calculadora e a guardamos.
	# Assim, o TurnResolver tem sua própria ferramenta de cálculo de prioridade.
	_priority_calculator = PriorityCalculator.new()


# A função principal que orquestra todo o processo de resolução de um turno.
# Ela retorna um Dicionário contendo o novo estado e o log de eventos.
func resolve_turn(current_state: BattleState, p1_submission: TurnSubmission, p2_submission: TurnSubmission) -> Dictionary:
	# 1. PREPARAÇÃO
	# Criamos uma cópia profunda do estado atual. Isso é CRUCIAL.
	# Nunca modificamos o estado que recebemos, apenas sua cópia.
	var new_state: BattleState = current_state.duplicate(true)
	
	# O event_log será um array de dicionários que descreve passo a passo
	# tudo o que aconteceu no turno. Extremamente útil para debug e replays.
	var event_log: Array[Dictionary] = []
	
	new_state.turn_count += 1
	event_log.append({"type": "turn_start", "turn_number": new_state.turn_count})
	
	# 2. FASE DE RESOLUÇÃO (As 3 Batidas)
	# ... (Implementaremos nos próximos passos) ...

	# 3. FASE DE MANUTENÇÃO (Pós-Turno)
	# ... (Implementaremos nos próximos passos) ...
	
	# 4. RETORNO
	# Retornamos o novo estado e o log com tudo que aconteceu.
	return { "new_state": new_state, "event_log": event_log }

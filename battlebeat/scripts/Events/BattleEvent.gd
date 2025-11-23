# scripts/Events/BattleEvent.gd
class_name BattleEvent
extends Resource

# Todo evento precisa de uma duração para sabermos quanto tempo esperar na tela.
@export var wait_time: float = 0.8

# A função principal que toda classe filha DEVE implementar.
# Ela recebe o estado da batalha para ter mais contexto, se necessário.
func get_feedback_message(state: BattleState) -> String:
	# Esta função base não faz nada. As classes filhas farão o trabalho.
	return ""

# Uma função de utilidade para ajudar a obter o nome de um jogador.
func _get_player_name(player_id: int) -> String:
	return "Jogador %d" % player_id

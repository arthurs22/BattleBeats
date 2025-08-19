# Player.gd
# Controla a representação visual e comportamental de um jogador na cena.
class_name Player
extends Node2D

# A "fonte da verdade" para este jogador. Será fornecido pelo BattleManager.
var player_state: PlayerState

# Função de configuração inicial, chamada uma vez pelo BattleManager.
func set_state(initial_state: PlayerState):
	self.player_state = initial_state
	print("Player %d state object assigned." % player_state.id)
	
# A nova função principal que atualiza a posição do fantoche.
# Ela recebe a posição X do grid e anima a movimentação até lá.
func update_display(grid_x_position: int, world_y_position: float, animated: bool, grid_cell_width: float):
	if not player_state:
		return
		
	# 1. Calcular a posição X alvo no mundo.
	var target_x = grid_x_position * grid_cell_width # Usa o parâmetro em vez da constante

	# 2. Aplicar a posição.
	if animated:
		var tween = create_tween()
		tween.set_parallel(true)
		tween.set_trans(Tween.TRANS_QUINT)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "position", Vector2(target_x, world_y_position), 0.4)
		await tween.finished 
	else:
		self.position = Vector2(target_x, world_y_position)

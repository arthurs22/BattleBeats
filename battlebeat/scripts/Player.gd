# Player.gd
# Controla a representação visual e comportamental de um jogador na cena.
# Ele lê os dados do seu PlayerState e atualiza a si mesmo.
class_name Player
extends Node2D

# Largura em pixels de cada célula do nosso grid de 7 posições.
# Você pode ajustar este valor para fazer o campo de batalha maior ou menor.
const GRID_CELL_WIDTH = 150

# A "fonte da verdade" para este jogador. Será fornecido pelo BattleManager.
var player_state: PlayerState

# Referência ao nosso nó visual para fácil acesso.
#@onready var visual_representation: ColorRect = find_child("ColorRect")


#func _ready():
	## Adicionamos uma verificação de segurança. Se o ColorRect não foi encontrado,
	## o jogo irá travar com uma mensagem de erro clara.
	#if visual_representation == null:
		#assert(false, "Nó filho 'ColorRect' não encontrado no Player. Verifique a estrutura da cena e o nome do nó.")
# Função de configuração inicial, chamada uma vez pelo BattleManager.
# Ela recebe o objeto de dados que este nó deve representar.
func set_state(initial_state: PlayerState):
	self.player_state = initial_state
	print("Player %d state object assigned." % player_state.id)
	
# A função principal que sincroniza o visual com os dados.
# O parâmetro 'animated' nos permite escolher se o movimento será instantâneo ou suave.
func update_visuals(animated: bool = true):
	if not player_state:
		return
		
	# 1. Calcular a posição alvo
	var target_x = player_state.position * GRID_CELL_WIDTH
	var target_y = 300 # Um valor fixo para o centro vertical da tela. Ajuste se necessário.

	# 2. Aplicar a posição
	if animated:
		var tween = create_tween()
		tween.set_parallel(true) # Permite animar X e Y ao mesmo tempo se precisarmos no futuro
		tween.set_trans(Tween.TRANS_QUINT)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "position:x", target_x, 0.3)
		# Se a posição Y mudar, podemos animá-la também
		# tween.tween_property(self, "position:y", target_y, 0.3)
	else:
		# Define a posição X e Y
		position.x = target_x
		position.y = target_y

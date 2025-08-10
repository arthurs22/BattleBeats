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
		
	# 1. Atualizar Posição
	var target_x = player_state.position * GRID_CELL_WIDTH
	
	if animated:
		var tween = create_tween()
		tween.set_trans(Tween.TRANS_QUINT)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "position:x", target_x, 0.3)
	else:
		position.x = target_x

	# 2. Atualizar Aparência (Lógica de Cor Corrigida)
	var health_percent = float(player_state.health) / float(player_state.max_health)
	
	# Definimos uma cor base para o jogador (ex: azul para P1, vermelho para P2).
	var base_color = Color.CORNFLOWER_BLUE if player_state.id == 1 else Color.INDIAN_RED
	
	# O peso da interpolação é o percentual de dano sofrido.
	# Quando a vida é 100 (health_percent=1.0), o peso é 0.0 (cor base).
	# Quando a vida é 0 (health_percent=0.0), o peso é 1.0 (cor de dano).
	var damage_weight = 1.0 - health_percent
	
	var visual_node = find_child("ColorRect")
	if visual_node:
		# Interpolamos da cor base para uma cor de dano (vermelho escuro).
		visual_node.color = base_color.lerp(Color.DARK_RED, damage_weight)
	else:
		print("ERRO CRÍTICO: Nó 'ColorRect' não encontrado dentro de update_visuals() para o player %d" % player_state.id)
		

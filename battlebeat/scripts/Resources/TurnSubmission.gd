# TurnSubmission.gd
# Um objeto de dados que encapsula as decisões de um jogador para um único turno.
class_name TurnSubmission
extends Resource

# Para garantir que o Godot sempre entenda o que é um "Action" dentro do nosso Array,
# pré-carregamos o script. Isso evita problemas em certas situações.
@warning_ignore("shadowed_global_identifier")
const Action = preload("res://scripts/Resources/Action.gd")

# --- Variáveis de Submissão ---

# Identificador do jogador que fez esta submissão (1 ou 2).
@export var player_id: int = 0

# O array que conterá as 3 ações escolhidas.
# Usamos a sintaxe de tipo estrito do GDScript (Array[Action]) para garantir
# que só objetos do tipo Action possam ser colocados nesta lista.
@export var actions: Array[Action] = []

# Flag que indica se o jogador decidiu usar a Finta neste turno.
@export var finta_activated: bool = false


# --- Funções de Utilidade ---

# Um construtor, assim como no Action.gd, para criar uma submissão
# de forma fácil e limpa com uma única linha de código.
func _init(p_id: int = 0, p_actions: Array[Action] = [], p_finta: bool = false):
	self.player_id = p_id
	self.actions = p_actions
	self.finta_activated = p_finta # Esta linha é a mais importante.

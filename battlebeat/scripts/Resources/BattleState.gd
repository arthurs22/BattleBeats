# BattleState.gd
# O objeto de dados mestre que contém TODA a informação necessária
# para descrever o estado da batalha em qualquer momento.
class_name BattleState
extends Resource

# --- Variáveis de Estado Global da Batalha ---
# Conforme o GDD Técnico (GDD2.txt)

@export var advantage_level: float = 0.0 # Nível de Vantagem global (cabo de guerra de momentum)
@export var grid_size: int = 7           # O tamanho do grid de batalha (fixo em 7)
@export var turn_count: int = 0          # Contador de turnos

# --- Referências aos Estados dos Jogadores ---
# Pré-carregamos o PlayerState para garantir a tipagem correta.
@warning_ignore("shadowed_global_identifier")
const PlayerState = preload("res://scripts/Resources/PlayerState.gd")

# Criamos variáveis para os estados dos dois jogadores.
# Elas são exportadas para serem visíveis no Inspector.
@export var player_1_state: PlayerState
@export var player_2_state: PlayerState

# --- Funções de Utilidade ---

# Inicializa um novo BattleState para o início de uma nova partida.
func initialize_new_battle():
	# Zera a vantagem e o contador de turnos.
	advantage_level = 0.0
	turn_count = 0
	
	# Garante que os objetos PlayerState existem.
	# Se eles ainda não foram criados, criamos novas instâncias.
	if not player_1_state:
		player_1_state = PlayerState.new()
	if not player_2_state:
		player_2_state = PlayerState.new()
	
	# Inicializa cada PlayerState individualmente, usando a função que definimos lá.
	player_1_state.initialize()
	player_2_state.initialize()
	
	# Define as posições iniciais dos jogadores, conforme o GDD.
	player_1_state.position = 1
	player_2_state.position = grid_size # Ou seja, 7, se grid_size for 7

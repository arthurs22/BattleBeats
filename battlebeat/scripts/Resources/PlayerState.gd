# PlayerState.gd
# Um Resource que contém todas as informações de um jogador
# em um determinado momento. É a "ficha de personagem" da batalha.
class_name PlayerState
extends Resource

# --- Variáveis de Estado ---
# Baseadas diretamente no nosso GDD Técnico (GDD2.txt).
# Todas são exportadas para que possamos criar e modificar "personagens"
# base no Inspector do Godot.

@export var id: int = 0 # 1 para Player 1, 2 para Player 2

@export var health: int = 100
@export var max_health: int = 100

@export var stamina: float = 10.0
@export var max_stamina: float = 10.0

# Posição no grid de 1 a 7.
@export var position: int = 1

# A Base atual do jogador, usando nosso enum global de Constants.gd.
@export var current_base: Constants.Base = Constants.Base.NEUTRA

# Valor base de dano para um ataque normal.
@export var base_damage: int = 10

# Flags para mecânicas de turno que precisam ser "lembradas" entre as batidas.
# Serão resetadas a cada novo turno.
@export var is_finta_active_this_turn: bool = false
@export var is_pressure_bonus_active_this_turn: bool = false
@export var is_punish_bonus_active_this_turn: bool = false

# --- Funções de Utilidade ---

# Função para resetar o estado do jogador no início de uma nova batalha.
func initialize():
	health = max_health
	stamina = max_stamina
	current_base = Constants.Base.NEUTRA
	is_finta_active_this_turn = false
	is_pressure_bonus_active_this_turn = false
	is_punish_bonus_active_this_turn = false
	# A posição inicial (position) será definida pelo BattleManager.

# TestRunner.gd
extends Node

# --- Pré-carregando todas as dependências necessárias para os testes ---
const BattleState = preload("res://scripts/Resources/BattleState.gd")
const TurnSubmission = preload("res://scripts/Resources/TurnSubmission.gd")
const Action = preload("res://scripts/Resources/Action.gd")
const TurnResolver = preload("res://scripts/TurnResolver.gd")


# --- Ponto de Entrada ---
# Assim que a cena de teste é executada, esta função é chamada.
func _ready():
	run_all_tests()
	# Encerra a cena de teste automaticamente após a execução.
	get_tree().quit()


# Orquestra a execução de todos os os testes lógicos.
func run_all_tests():
	print("\n=====================================")
	print("  INICIANDO BATERIA DE TESTES LÓGICOS  ")
	print("=====================================\n")
	
	test_movimento_prioritario()
	test_ataque_de_teste()
	test_defesa_solida()
	test_finta() # NOVA LINHA
	
	print("\n=====================================")
	print("    BATERIA DE TESTES CONCLUÍDA    ")
	print("=====================================\n")


# --- Funções de Teste Específicas ---

# Testa se o bônus de +5 de prioridade do MOVE na Abertura funciona.
func test_movimento_prioritario():
	var test_name = "Ato 1: Movimento Prioritário"
	
	# 1. SETUP
	var turn_resolver = TurnResolver.new()
	var state = BattleState.new()
	state.initialize_new_battle()
	# MUDANÇA AQUI: Definimos os IDs.
	state.player_1_state.id = 1
	state.player_2_state.id = 2

	state.player_1_state.position = 3
	state.player_2_state.position = 4

	var p1_actions: Array[Action] = [Action.new(Action.ActionType.MOVE_LEFT), Action.new(Action.ActionType.ATTACK), Action.new(Action.ActionType.ATTACK)]
	var p2_actions: Array[Action] = [Action.new(Action.ActionType.ATTACK), Action.new(Action.ActionType.ATTACK), Action.new(Action.ActionType.ATTACK)]
	var p1_sub = TurnSubmission.new(1, p1_actions)
	var p2_sub = TurnSubmission.new(2, p2_actions)
	
	# 2. EXECUÇÃO
	var results = turn_resolver.resolve_turn(state, p1_sub, p2_sub)
	
	# 3. VERIFICAÇÃO
	var success = false
	var message = "O evento 'priority_win' para o Jogador 1 na Batida 1 não foi encontrado."
	for event in results.event_log:
		if event.type == "priority_win" and event.get("beat") == 1 and event.winner_id == 1:
			success = true
			message = ""
			break
			
	_print_result(test_name, success, message)


# Testa se o custo de um ATTACK na Abertura é reduzido.
func test_ataque_de_teste():
	var test_name = "Ato 1: Ataque de Teste"

	# 1. SETUP
	var turn_resolver = TurnResolver.new()
	var state = BattleState.new()
	state.initialize_new_battle()

	# MUDANÇA AQUI: Definimos os IDs.
	state.player_1_state.id = 1
	state.player_2_state.id = 2

	state.advantage_level = 1.0 

	# P1 ataca, P2 se move. Com a vantagem, P1 deve vencer.
	var p1_actions: Array[Action] = [Action.new(Action.ActionType.ATTACK), Action.new(Action.ActionType.ATTACK), Action.new(Action.ActionType.ATTACK)]
	var p2_actions: Array[Action] = [Action.new(Action.ActionType.MOVE_LEFT), Action.new(Action.ActionType.ATTACK), Action.new(Action.ActionType.ATTACK)]
	var p1_sub = TurnSubmission.new(1, p1_actions)
	var p2_sub = TurnSubmission.new(2, p2_actions)
	
	# 2. EXECUÇÃO
	var results = turn_resolver.resolve_turn(state, p1_sub, p2_sub)

	# 3. VERIFICAÇÃO
	var success = false
	var message = "Nenhum custo de vigor de 1.0 para o Jogador 1 foi encontrado na Batida 1."
	for event in results.event_log:
		# A verificação continua a mesma, procurando pelo custo correto na batida correta.
		if event.type == "stamina_change" and event.reason == "action_cost" and event.player_id == 1 and event.get("beat") == 1:
			if is_equal_approx(event.cost, 1.0):
				success = true
				message = ""
				break
			else:
				message = "O custo do ataque foi %.2f em vez de 1.0." % event.cost
				break
				
	_print_result(test_name, success, message)


# Testa se um DEFEND bem-sucedido na Abertura recupera vigor.
func test_defesa_solida():
	var test_name = "Ato 1: Defesa Sólida"

	# 1. SETUP
	var turn_resolver = TurnResolver.new()
	var state = BattleState.new()
	state.initialize_new_battle()

	# MUDANÇA AQUI: Definimos os IDs.
	state.player_1_state.id = 1
	state.player_2_state.id = 2
	
	state.player_1_state.position = 3
	state.player_2_state.position = 4 # Em alcance
	state.player_2_state.stamina = 8.0 # Reduz o vigor para podermos ver o ganho

	var p1_actions: Array[Action] = [Action.new(Action.ActionType.ATTACK), Action.new(Action.ActionType.ATTACK), Action.new(Action.ActionType.ATTACK)]
	var p2_actions: Array[Action] = [Action.new(Action.ActionType.DEFEND), Action.new(Action.ActionType.ATTACK), Action.new(Action.ActionType.ATTACK)]
	var p1_sub = TurnSubmission.new(1, p1_actions)
	var p2_sub = TurnSubmission.new(2, p2_actions)
	# 2. EXECUÇÃO
	var results = turn_resolver.resolve_turn(state, p1_sub, p2_sub)
	
	# 3. VERIFICAÇÃO
	var success = false
	var message = "O evento 'solid_defense_bonus' para o Jogador 2 não foi encontrado."
	for event in results.event_log:
		if event.type == "stamina_change" and event.reason == "solid_defense_bonus" and event.player_id == 2:
			success = true
			message = ""
			break
			
	_print_result(test_name, success, message)
func test_finta():
	var test_name = "Mecânica: Finta" # Voltamos ao nome original

	# 1. SETUP
	var turn_resolver = TurnResolver.new()
	var state = BattleState.new()
	state.initialize_new_battle()
	state.player_1_state.id = 1
	state.player_2_state.id = 2
	
	# MUDANÇA CRÍTICA: Colocamos os jogadores em alcance.
	state.player_1_state.position = 3
	state.player_2_state.position = 4
	
	state.advantage_level = 2.0 

	# Usamos ações de DEFEND para garantir que nada aconteça durante as batidas 1 e 2.
	# Na batida 3, o ATTACK do P1 está em alcance e não causará Whiff.
	var p1_actions: Array[Action] = [Action.new(Action.ActionType.DEFEND), Action.new(Action.ActionType.DEFEND), Action.new(Action.ActionType.ATTACK)]
	var p2_actions: Array[Action] = [Action.new(Action.ActionType.DEFEND), Action.new(Action.ActionType.DEFEND), Action.new(Action.ActionType.DEFEND)]
	
	var p1_sub = TurnSubmission.new(1, p1_actions, true)
	var p2_sub = TurnSubmission.new(2, p2_actions, false)

	# 2. EXECUÇÃO
	var results = turn_resolver.resolve_turn(state, p1_sub, p2_sub)
	var new_state = results.new_state

	# 3. VERIFICAÇÃO (permanece a mesma)
	var effect_success = false
	var cost_success = false
	
	if new_state.player_1_state.current_base == Constants.Base.PUNICAO:
		effect_success = true
	
	if is_equal_approx(new_state.advantage_level, 0.5):
		cost_success = true

	var final_success = effect_success and cost_success
	var message = ""
	if not final_success:
		if not effect_success:
			message += "Efeito falhou: a base final foi '%s' em vez de 'PUNICAO'. " % Constants.Base.keys()[new_state.player_1_state.current_base]
		if not cost_success:
			message += "Custo falhou: a vantagem final foi %.2f em vez de 0.5." % new_state.advantage_level
			
	_print_result(test_name, final_success, message)

# --- Função Auxiliar ---
# Imprime o resultado de um teste de forma padronizada.
func _print_result(test_name: String, p_success: bool, p_message: String = ""):
	if p_success:
		print("[PASS] Teste: %s" % test_name)
	else:
		print("[FAIL] Teste: %s - Motivo: %s" % [test_name, p_message])

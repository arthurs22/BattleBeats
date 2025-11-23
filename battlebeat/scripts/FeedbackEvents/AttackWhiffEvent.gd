extends FeedbackEvent

var attacker_id: int

func _init(p_attacker_id: int):
	self.attacker_id = p_attacker_id

func get_message() -> String:
	return "%s erra o ataque!" % _get_player_name(attacker_id)

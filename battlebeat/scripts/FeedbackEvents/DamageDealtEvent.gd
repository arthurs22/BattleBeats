# scripts/FeedbackEvents/DamageDealtEvent.gd
extends FeedbackEvent

var attacker_id: int
var damage: int

func _init(p_attacker_id: int, p_damage: int):
	self.attacker_id = p_attacker_id
	self.damage = p_damage
	self.wait_time = 1.5

func get_message() -> String:
	var attacker_name = _get_player_name(attacker_id)
	return "%s conecta! %d de dano!" % [attacker_name, damage]

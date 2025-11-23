# scripts/FeedbackEvents/AttackBlockedEvent.gd
extends FeedbackEvent

var defender_id: int

func _init(p_defender_id: int):
	self.defender_id = p_defender_id

func get_message() -> String:
	return "%s BLOQUEIA!" % _get_player_name(defender_id)

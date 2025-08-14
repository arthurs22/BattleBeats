# scripts/FeedbackEvents/PriorityWinEvent.gd
extends FeedbackEvent

var winner_id: int

func _init(p_winner_id: int):
	self.winner_id = p_winner_id

func get_message() -> String:
	var winner_name = _get_player_name(winner_id)
	return "%s vence a prioridade!" % winner_name

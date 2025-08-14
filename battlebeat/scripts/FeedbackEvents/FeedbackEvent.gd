# scripts/FeedbackEvents/FeedbackEvent.gd
class_name FeedbackEvent
extends Resource

@export var wait_time: float = 0.9

func get_message() -> String:
	return ""

func _get_player_name(player_id: int) -> String:
	return "Jogador %d" % player_id

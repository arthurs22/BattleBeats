# scripts/FeedbackEvents/MoveFeedbackEvent.gd
extends FeedbackEvent

var player_id: int
var new_grid_pos: int

func _init(p_player_id: int, p_new_grid_pos: int):
	self.player_id = p_player_id
	self.new_grid_pos = p_new_grid_pos

func get_message() -> String:
	return "%s se move..." % _get_player_name(player_id)

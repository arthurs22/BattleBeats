# scripts/FeedbackEvents/PriorityClashEvent.gd
extends FeedbackEvent

func _init():
	self.wait_time = 1.5 # Empates são dramáticos

func get_message() -> String:
	return "EMPATE!"

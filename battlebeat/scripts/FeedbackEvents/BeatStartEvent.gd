# scripts/FeedbackEvents/BeatStartEvent.gd
extends FeedbackEvent

var beat_number: int

func _init(p_beat_number: int):
	self.beat_number = p_beat_number
	self.wait_time = 1.2

func get_message() -> String:
	return "Batida %d" % beat_number

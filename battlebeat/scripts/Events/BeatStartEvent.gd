# scripts/Events/BeatStartEvent.gd
extends BattleEvent

var beat_number: int

func _init(p_beat_number: int):
	self.beat_number = p_beat_number
	self.wait_time = 1.2 # Este evento é mais importante, damos mais tempo.

func get_feedback_message(_state: BattleState) -> String:
	return "Batida %d" % beat_number

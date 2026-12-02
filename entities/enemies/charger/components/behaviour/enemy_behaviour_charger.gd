extends enemy_behaviour
class_name enemy_behaviour_charger

func _init() -> void:
	detect_state = enemy_state_detect_charger.new()
	close_state = enemy_state_close_charger.new()

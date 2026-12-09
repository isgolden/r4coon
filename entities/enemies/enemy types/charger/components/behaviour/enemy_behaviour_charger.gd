extends enemy_behaviour
class_name enemy_behaviour_charger

func _init() -> void:
	idle_state = enemy_state_idle_charger.new()
	detect_state = enemy_state_detect_charger.new()
	close_state = enemy_state_close_charger.new()

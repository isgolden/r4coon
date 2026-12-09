extends enemy_behaviour
class_name enemy_behaviour_ranger

func _init() -> void:
	idle_state = enemy_state_idle_ranger.new()
	detect_state = enemy_state_detect_ranger.new()
	close_state = enemy_state_close_ranger.new()

extends enemy_behaviour
class_name enemy_behaviour_runner

func _init() -> void:
	close_state = enemy_state_close_runner.new()

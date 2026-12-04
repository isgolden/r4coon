extends enemy_behaviour
class_name enemy_behaviour_ranger

func _init() -> void:
	close_state = enemy_state_close_ranger.new()

extends enemy_behaviour_controller
class_name runner_enemy_behaviour_controller


func _get_default_behaviour() -> enemy_behaviour:
	return enemy_behaviour_runner.new()

extends enemy_behaviour_controller
class_name ranger_enemy_behaviour_controller


func _get_default_behaviour() -> enemy_behaviour:
	return enemy_behaviour_ranger.new()

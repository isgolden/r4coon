extends enemy_behaviour_controller
class_name ranger_enemy_behaviour_controller

var attack_marker: Marker2D


func _get_default_behaviour() -> enemy_behaviour:
	return enemy_behaviour_ranger.new()


func _create_context(target: Node2D, delta: float) -> enemy_state_context:
	var valid_target := target if is_instance_valid(target) else null
	return enemy_state_context_ranger.new(
		_enemy_body,
		valid_target,
		delta,
		_stats.knockback_speed,
		_attack_animation_player,
		attack_marker,
		_state_machine.state_data
	)

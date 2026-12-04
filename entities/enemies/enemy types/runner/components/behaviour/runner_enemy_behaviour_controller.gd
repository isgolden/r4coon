extends enemy_behaviour_controller
class_name runner_enemy_behaviour_controller


func _get_default_behaviour() -> enemy_behaviour:
	return enemy_behaviour_runner.new()


func _create_context(target: Node2D, delta: float) -> enemy_state_context:
	var valid_target := target if is_instance_valid(target) else null
	return enemy_state_context_runner.new(
		_enemy_body,
		valid_target,
		delta,
		_stats.knockback_speed,
		_attack_animation_player,
		_state_machine.state_data
	)

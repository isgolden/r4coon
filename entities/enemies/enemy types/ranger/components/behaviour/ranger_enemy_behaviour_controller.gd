extends enemy_behaviour_controller
class_name ranger_enemy_behaviour_controller

var attack_marker: Marker2D
var _last_detected_direction: Vector2 = Vector2.ZERO


func _get_default_behaviour() -> enemy_behaviour:
	var ranger_stats := _stats as ranger_enemy_stats
	if ranger_stats == null:
		push_error("Ranger requires a ranger_enemy_stats resource.")
		return null

	var behaviour := enemy_behaviour_ranger.new()
	var detect_state := behaviour.detect_state as enemy_state_detect_ranger
	if detect_state == null:
		push_error("Ranger behavior requires an enemy_state_detect_ranger.")
		return null

	detect_state.projectile_scene = ranger_stats.projectile_scene
	detect_state.projectile_speed = ranger_stats.projectile_speed
	detect_state.projectile_damage = ranger_stats.projectile_damage
	detect_state.attack_cooldown = ranger_stats.attack_cooldown
	return behaviour


func _get_close_range() -> float:
	return _stats.detection_zone


func _get_detection_range() -> float:
	return _stats.attack_range


func _get_attack_direction_state() -> enemy_state:
	return _detect_state


func _create_context(target: Node2D, delta: float) -> enemy_state_context:
	var valid_target := target if is_instance_valid(target) else null
	if valid_target != null:
		var direction := _enemy_body.global_position.direction_to(valid_target.global_position)
		if direction.length_squared() > 0.0:
			_last_detected_direction = direction

	var ranger_context := enemy_state_context_ranger.new(
		_enemy_body,
		valid_target,
		delta,
		_stats.knockback_speed,
		_attack_animation_player,
		attack_marker,
		_state_machine.state_data
	)
	ranger_context.last_detected_direction = _last_detected_direction
	return ranger_context

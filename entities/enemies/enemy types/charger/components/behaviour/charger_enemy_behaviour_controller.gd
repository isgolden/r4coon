extends enemy_behaviour_controller
class_name charger_enemy_behaviour_controller

var charge_hitbox_shape: CollisionShape2D
var detection_shape: CollisionShape2D
var _last_known_player_position: Vector2
var _has_last_known_player_position: bool = false


func _get_default_behaviour() -> enemy_behaviour:
	var charger_stats := _stats as charger_enemy_stats
	if charger_stats == null:
		push_error("Charger requires a charger_enemy_stats resource.")
		return null

	var behaviour := enemy_behaviour_charger.new()
	var detect_state := behaviour.detect_state as enemy_state_detect_charger
	var close_state := behaviour.close_state as enemy_state_close_charger
	detect_state.windup_delay = charger_stats.windup_delay
	detect_state.charge_speed_multiplier = charger_stats.charge_speed_multiplier
	close_state.slam_range = charger_stats.slam_range
	return behaviour


func _get_close_range() -> float:
	return (_stats as charger_enemy_stats).charge_range


func _create_context(target: Node2D, delta: float) -> enemy_state_context:
	var valid_target := target if is_instance_valid(target) else null
	if valid_target != null:
		_last_known_player_position = valid_target.global_position
		_has_last_known_player_position = true

	return enemy_state_context_charger.new(
		_enemy_body,
		valid_target,
		delta,
		_stats.knockback_speed,
		_attack_animation_player,
		detection_shape,
		charge_hitbox_shape,
		_state_machine.state_data,
		_last_known_player_position,
		_has_last_known_player_position
	)

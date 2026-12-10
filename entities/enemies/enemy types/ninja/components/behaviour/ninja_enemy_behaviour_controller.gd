extends enemy_behaviour_controller
class_name ninja_enemy_behaviour_controller

const TELEPORT_INVULNERABILITY_DURATION := 0.2

var slash_hitbox_shape: CollisionShape2D
var _teleport_invulnerability_remaining: float = 0.0
var _roam_origin: Vector2


func setup(
	enemy_body: CharacterBody2D,
	stats: enemy_stats,
	behaviour: enemy_behaviour,
	debug_behaviour: bool,
	hurtbox: Area2D,
	attack_animation_player: AnimationPlayer
) -> enemy_behaviour:
	var configured_behaviour := super.setup(
		enemy_body,
		stats,
		behaviour,
		debug_behaviour,
		hurtbox,
		attack_animation_player
	)
	if _enemy_body != null:
		_roam_origin = _enemy_body.global_position
	return configured_behaviour


func _get_default_behaviour() -> enemy_behaviour:
	var ninja_stats := _stats as ninja_enemy_stats
	if ninja_stats == null:
		push_error("Ninja requires a ninja_enemy_stats resource.")
		return null

	var behaviour := ninja_enemy_behaviour.new()
	var close_state := behaviour.close_state as enemy_state_close_ninja
	close_state.teleport_range = ninja_stats.teleport_range
	close_state.teleport_spacing = ninja_stats.teleport_spacing
	close_state.charge_duration = ninja_stats.teleport_charge_duration
	close_state.retreat_delay = ninja_stats.retreat_delay

	var idle_state := behaviour.idle_state as enemy_state_idle_ninja
	idle_state.roam_radius = ninja_stats.roam_radius

	var hurt_state := behaviour.hurt_state as enemy_state_hurt_ninja
	hurt_state.teleport_range = ninja_stats.teleport_range
	return behaviour


func _get_close_range() -> float:
	var ninja_stats := _stats as ninja_enemy_stats
	return ninja_stats.teleport_range if ninja_stats != null else 0.0


func _get_detection_range() -> float:
	var ninja_stats := _stats as ninja_enemy_stats
	return ninja_stats.detection_zone if ninja_stats != null else 0.0


func _create_context(target: Node2D, delta: float) -> enemy_state_context:
	var valid_target := target if is_instance_valid(target) else null
	return enemy_state_context_ninja.new(
		_enemy_body,
		valid_target,
		delta,
		_stats.knockback_speed,
		_attack_animation_player,
		slash_hitbox_shape,
		self,
		_state_machine.state_data
	)


func _on_hurtbox_area_entered(area: Area2D) -> void:
	if _teleport_invulnerability_remaining > 0.0:
		return
	super._on_hurtbox_area_entered(area)


func _physics_process(delta: float) -> void:
	_teleport_invulnerability_remaining = maxf(
		_teleport_invulnerability_remaining - delta,
		0.0
	)
	super._physics_process(delta)


func begin_teleport() -> void:
	_teleport_invulnerability_remaining = TELEPORT_INVULNERABILITY_DURATION


func roam_origin() -> Vector2:
	return _roam_origin

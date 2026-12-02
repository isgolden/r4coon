extends Node
class_name enemy_behaviour_controller

var attack_direction: Vector2 = Vector2.ZERO

var _enemy_body: CharacterBody2D
var _stats: enemy_stats
var _behaviour: enemy_behaviour
var _debug_behaviour: bool
var _health_component: HealthPoints
var _hurtbox: Area2D
var _attack_animation_player: AnimationPlayer
var _detection_shape: CollisionShape2D
var _attack_range_shape: CollisionShape2D
var _attack_marker: Marker2D
var _state_machine: enemy_state_machine = enemy_state_machine.new()
var _idle_state: enemy_state
var _detect_state: enemy_state
var _close_state: enemy_state
var _hurt_state: enemy_state
var _hitstun_remaining: float = 0.0
var _hitstun_target: Node2D
var _last_debug_message: String = ""
var _is_configured: bool = false


func setup(
	enemy_body: CharacterBody2D,
	stats: enemy_stats,
	behaviour: enemy_behaviour,
	debug_behaviour: bool,
	health_component: HealthPoints,
	hurtbox: Area2D,
	attack_animation_player: AnimationPlayer,
	detection_shape: CollisionShape2D,
	attack_range_shape: CollisionShape2D,
	attack_marker: Marker2D,
	charge_hitbox_shape: CollisionShape2D
) -> enemy_behaviour:
	_enemy_body = enemy_body
	_stats = stats
	_behaviour = behaviour if behaviour != null else _get_default_behaviour()
	_debug_behaviour = debug_behaviour
	_health_component = health_component
	_hurtbox = hurtbox
	_attack_animation_player = attack_animation_player
	_detection_shape = detection_shape
	_attack_range_shape = attack_range_shape
	_attack_marker = attack_marker

	if _enemy_body == null or _stats == null or _health_component == null or _hurtbox == null:
		push_error("EnemyBehaviourController requires an enemy, stats, health component, and hurtbox.")
		return null

	_health_component.health = _stats.max_health
	_hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	_configure_enemy_specific_nodes(charge_hitbox_shape)
	_configure_states()
	_configure_detection_range()
	_configure_attack_range()
	_is_configured = true
	return _behaviour


func _configure_states() -> void:
	_idle_state = _resolve_state(
		_behaviour.idle_state if _behaviour != null else null,
		enemy_state_idle.new()
	)
	_detect_state = _resolve_state(
		_behaviour.detect_state if _behaviour != null else null,
		enemy_state_detect.new()
	)
	_close_state = _resolve_state(
		_behaviour.close_state if _behaviour != null else null,
		enemy_state.new()
	)
	_hurt_state = _resolve_state(
		_behaviour.hurt_state if _behaviour != null else null,
		enemy_state_hurt.new()
	)


func _resolve_state(configured_state: enemy_state, fallback_state: enemy_state) -> enemy_state:
	return configured_state if configured_state != null else fallback_state


func _get_default_behaviour() -> enemy_behaviour:
	return null


func _configure_enemy_specific_nodes(_charge_hitbox_shape: CollisionShape2D) -> void:
	pass


func _get_charge_hitbox_shape() -> CollisionShape2D:
	return null


func _get_close_range() -> float:
	return _stats.attack_range


func _get_detection_range() -> float:
	return _stats.detection_zone


func _configure_detection_range() -> void:
	var circle_shape := _detection_shape.shape as CircleShape2D
	if circle_shape == null:
		push_error("DetectionZone CollisionShape2D must use a CircleShape2D.")
		return

	circle_shape = circle_shape.duplicate() as CircleShape2D
	if circle_shape == null:
		push_error("Failed to duplicate the DetectionZone CircleShape2D.")
		return

	_detection_shape.shape = circle_shape
	circle_shape.radius = maxf(_get_detection_range(), 0.0)


func _configure_attack_range() -> void:
	var circle_shape := _attack_range_shape.shape as CircleShape2D
	if circle_shape == null:
		push_error("Attack Range CollisionShape2D must use a CircleShape2D.")
		return

	circle_shape = circle_shape.duplicate() as CircleShape2D
	if circle_shape == null:
		push_error("Failed to duplicate the Attack Range CircleShape2D.")
		return

	_attack_range_shape.shape = circle_shape
	circle_shape.radius = maxf(_get_close_range(), 0.0)


func _on_hurtbox_area_entered(area: Area2D) -> void:
	if not (area is HitBox):
		return

	var source: Node = area
	while source != null:
		if source.is_in_group(GroupNames.PLAYER):
			var attacker := source as Node2D
			if attacker == null:
				return
			if not _state_machine.can_be_interrupted(_create_context(attacker, 0.0)):
				return

			_hitstun_target = attacker
			_hitstun_remaining = maxf(_stats.hitstun_duration, 0.0)
			return
		source = source.get_parent()


func clear_hitstun() -> void:
	_hitstun_remaining = 0.0
	_hitstun_target = null
	_state_machine.reset(_idle_state, _create_context(null, 0.0))


func _physics_process(delta: float) -> void:
	if not _is_configured:
		return

	_enemy_body.velocity = Vector2.ZERO

	if _behaviour == null:
		_state_machine.reset(null, _create_context(null, delta))
		attack_direction = Vector2.ZERO
		_enemy_body.move_and_slide()
		return

	var next_state := _idle_state
	var target: Node2D
	var is_hitstunned := _hitstun_remaining > 0.0
	if is_hitstunned:
		_hitstun_remaining = maxf(_hitstun_remaining - delta, 0.0)
		if _hitstun_remaining > 0.0:
			next_state = _hurt_state
			target = _hitstun_target
		else:
			is_hitstunned = false
			_hitstun_target = null
	else:
		target = _find_target_in_range(_get_close_range())
		if target != null:
			next_state = _close_state
		else:
			target = _find_target_in_range(_get_detection_range())
			if target != null:
				next_state = _detect_state

	_state_machine.update(next_state, _create_context(target, delta))
	attack_direction = _enemy_body.global_position.direction_to(_state_machine.current_target.global_position) \
		if _state_machine.current_state == _close_state \
		and is_instance_valid(_state_machine.current_target) \
		else Vector2.ZERO

	if not is_hitstunned:
		_enemy_body.velocity *= _stats.movement_speed

	_log_behaviour()
	_enemy_body.move_and_slide()


func _create_context(target: Node2D, delta: float) -> enemy_state_context:
	var valid_target := target if is_instance_valid(target) else null
	return enemy_state_context.new(
		_enemy_body,
		valid_target,
		delta,
		_stats.knockback_speed,
		_attack_animation_player,
		_attack_marker,
		_get_detection_range(),
		_get_charge_hitbox_shape(),
		_state_machine.state_data
	)


func _log_behaviour() -> void:
	if not _debug_behaviour:
		return

	var target_name := str(_state_machine.current_target.name) \
		if is_instance_valid(_state_machine.current_target) \
		else "none"
	var movement := str(_enemy_body.velocity) if _enemy_body.velocity != Vector2.ZERO else "null"
	var attack := str(attack_direction) if attack_direction != Vector2.ZERO else "null"
	var message := "Enemy %s: state=%s target=%s movement=%s attack=%s" % [
		_enemy_body.name,
		_state_machine.get_state_name(),
		target_name,
		movement,
		attack,
	]
	if message != _last_debug_message:
		print(message)
		_last_debug_message = message


func _find_target_in_range(target_range: float) -> Node2D:
	var range_squared := maxf(target_range, 0.0) ** 2
	var closest_target: Node2D = null
	var closest_distance_squared := INF

	for node in _enemy_body.get_tree().get_nodes_in_group(GroupNames.PLAYER):
		var candidate := node as Node2D
		if candidate == null:
			continue

		var distance_squared := _enemy_body.global_position.distance_squared_to(candidate.global_position)
		if distance_squared <= range_squared and distance_squared < closest_distance_squared:
			closest_distance_squared = distance_squared
			closest_target = candidate

	return closest_target

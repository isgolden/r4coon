extends RefCounted
class_name enemy_state_context

var target: Node2D
var delta: float
var detection_range: float
var state_data: Dictionary
var _owner_body: CharacterBody2D
var _knockback_speed: float
var _animation_player: AnimationPlayer
var _attack_marker: Marker2D
var _charge_hitbox_shape: CollisionShape2D


func _init(
	body: CharacterBody2D,
	state_target: Node2D,
	frame_delta: float,
	body_knockback_speed: float,
	body_animation_player: AnimationPlayer,
	body_attack_marker: Marker2D,
	body_detection_range: float,
	body_charge_hitbox_shape: CollisionShape2D,
	enemy_state_data: Dictionary
) -> void:
	_owner_body = body
	target = state_target
	delta = frame_delta
	detection_range = body_detection_range
	state_data = enemy_state_data
	_knockback_speed = body_knockback_speed
	_animation_player = body_animation_player
	_attack_marker = body_attack_marker
	_charge_hitbox_shape = body_charge_hitbox_shape


func face_target() -> void:
	if _owner_body != null and target != null:
		_owner_body.look_at(target.global_position)


func move_toward_target() -> void:
	if _owner_body == null or target == null:
		return

	var direction := target.global_position - _owner_body.global_position
	if direction.length_squared() > 0.0:
		_owner_body.velocity = direction.normalized()


func stop_moving() -> void:
	if _owner_body != null:
		_owner_body.velocity = Vector2.ZERO


func owner_position() -> Vector2:
	return _owner_body.global_position if _owner_body != null else Vector2.ZERO


func direction_to_target() -> Vector2:
	if _owner_body == null or target == null:
		return Vector2.ZERO
	return _owner_body.global_position.direction_to(target.global_position)


func move_in_direction(direction: Vector2, speed_multiplier: float = 1.0) -> void:
	if _owner_body != null and direction.length_squared() > 0.0:
		_owner_body.velocity = direction.normalized() * maxf(speed_multiplier, 0.0)


func has_collided() -> bool:
	return _owner_body != null and _owner_body.get_slide_collision_count() > 0


func set_charge_hitbox_active(active: bool) -> void:
	if _charge_hitbox_shape == null:
		push_error("Charger requires a ChargeHitBox CollisionShape2D.")
		return
	_charge_hitbox_shape.set_deferred("disabled", not active)


func distance_squared_to_target() -> float:
	if _owner_body == null or target == null:
		return INF
	return _owner_body.global_position.distance_squared_to(target.global_position)


func play_animation(animation_name: StringName) -> void:
	if _animation_player != null:
		_animation_player.play(animation_name)


func is_animation_playing(animation_name: StringName) -> bool:
	return _animation_player != null \
		and _animation_player.is_playing() \
		and _animation_player.current_animation == animation_name


func knockback_from_target() -> void:
	if _owner_body == null or target == null:
		return

	var direction := _owner_body.global_position - target.global_position
	if direction.length_squared() > 0.0:
		_owner_body.velocity = direction.normalized() * maxf(_knockback_speed, 0.0)


func get_or_create_timer(timer_name: StringName) -> Timer:
	if _owner_body == null:
		return null

	var timer_node := _owner_body.get_node_or_null(NodePath(timer_name))
	if timer_node != null:
		var existing_timer := timer_node as Timer
		if existing_timer == null:
			push_error("%s must be a Timer node." % timer_name)
		return existing_timer

	var timer := Timer.new()
	timer.name = timer_name
	timer.one_shot = true
	_owner_body.add_child(timer)
	return timer


func fire_projectile(scene: PackedScene, speed: float, damage: float) -> bool:
	if _owner_body == null or target == null or _attack_marker == null:
		return false
	if scene == null:
		push_error("Enemy close state requires a projectile scene.")
		return false

	var direction := target.global_position - _attack_marker.global_position
	if direction.length_squared() == 0.0:
		return false

	var projectile_node := scene.instantiate()
	var projectile := projectile_node as enemy_projectile
	if projectile == null:
		projectile_node.free()
		push_error("Projectile scene must use the enemy_projectile script.")
		return false

	var projectile_parent := _owner_body.get_tree().current_scene
	if projectile_parent == null:
		projectile_parent = _owner_body.get_parent()
	if projectile_parent == null:
		projectile.free()
		push_error("Projectile requires a parent in the scene tree.")
		return false

	projectile_parent.add_child(projectile)
	projectile.global_position = _attack_marker.global_position
	projectile.launch(direction.normalized(), speed, damage)
	return true

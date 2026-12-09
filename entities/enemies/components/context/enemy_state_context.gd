extends RefCounted
class_name enemy_state_context

var target: Node2D
var delta: float
var state_data: Dictionary
var _owner_body: CharacterBody2D
var _knockback_speed: float
var _animation_player: AnimationPlayer


func _init(
	body: CharacterBody2D,
	state_target: Node2D,
	frame_delta: float,
	body_knockback_speed: float,
	body_animation_player: AnimationPlayer,
	enemy_state_data: Dictionary
) -> void:
	_owner_body = body
	target = state_target
	delta = frame_delta
	state_data = enemy_state_data
	_knockback_speed = body_knockback_speed
	_animation_player = body_animation_player


func face_target() -> void:
	if _owner_body != null and target != null:
		var enemy_body := _owner_body as enemy
		if enemy_body != null:
			enemy_body.rotate_toward_target(target, delta)
		else:
			_owner_body.look_at(target.global_position)


func face_direction(direction: Vector2) -> void:
	if _owner_body == null or direction.length_squared() == 0.0:
		return

	var enemy_body := _owner_body as enemy
	if enemy_body != null:
		enemy_body.rotate_toward_direction(direction, delta)
	else:
		_owner_body.global_rotation = direction.angle()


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


func has_animation(animation_name: StringName) -> bool:
	return _animation_player != null and _animation_player.has_animation(animation_name)


func knockback_from_target() -> void:
	if _owner_body == null or target == null:
		return

	var direction := _owner_body.global_position - target.global_position
	if direction.length_squared() > 0.0:
		_owner_body.velocity = direction.normalized() * maxf(_knockback_speed, 0.0)



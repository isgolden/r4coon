extends enemy_state_context
class_name enemy_state_context_ninja

var _slash_hitbox_shape: CollisionShape2D
var _ninja_controller: ninja_enemy_behaviour_controller


func _init(
	body: CharacterBody2D,
	state_target: Node2D,
	frame_delta: float,
	body_knockback_speed: float,
	body_animation_player: AnimationPlayer,
	body_slash_hitbox_shape: CollisionShape2D,
	controller: ninja_enemy_behaviour_controller,
	enemy_state_data: Dictionary
) -> void:
	super(
		body,
		state_target,
		frame_delta,
		body_knockback_speed,
		body_animation_player,
		enemy_state_data
	)
	_slash_hitbox_shape = body_slash_hitbox_shape
	_ninja_controller = controller


func teleport_near_target(max_distance: float, approach_distance: float) -> void:
	if _owner_body == null or target == null:
		return

	var away_from_target := target.global_position.direction_to(_owner_body.global_position)
	if away_from_target.length_squared() == 0.0:
		away_from_target = Vector2.RIGHT

	var destination := target.global_position + away_from_target * maxf(approach_distance, 0.0)
	var teleport_vector := destination - _owner_body.global_position
	var allowed_distance := maxf(max_distance, 0.0)
	if teleport_vector.length() > allowed_distance:
		destination = _owner_body.global_position + teleport_vector.normalized() * allowed_distance

	_teleport_to(destination)


func teleport_away_from_target(max_distance: float) -> void:
	if _owner_body == null:
		return

	var away_direction := Vector2.RIGHT
	if target != null:
		away_direction = target.global_position.direction_to(_owner_body.global_position)
		if away_direction.length_squared() == 0.0:
			away_direction = Vector2.RIGHT
	else:
		away_direction = Vector2.from_angle(randf() * TAU)

	_teleport_to(_owner_body.global_position + away_direction * maxf(max_distance, 0.0))


func set_slash_hitbox_active(active: bool) -> void:
	if _slash_hitbox_shape == null:
		push_error("Ninja requires an Attack/HitBox CollisionShape2D.")
		return
	_slash_hitbox_shape.set_deferred("disabled", not active)


func get_roam_origin() -> Vector2:
	return _ninja_controller.roam_origin() if _ninja_controller != null else owner_position()


func _teleport_to(destination: Vector2) -> void:
	_owner_body.global_position = destination
	_owner_body.velocity = Vector2.ZERO
	if _ninja_controller != null:
		_ninja_controller.begin_teleport()

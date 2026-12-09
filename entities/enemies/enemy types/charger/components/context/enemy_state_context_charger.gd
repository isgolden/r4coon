extends enemy_state_context
class_name enemy_state_context_charger

var detection_zone: CollisionShape2D
var detection_range: float
var last_known_player_position: Vector2
var has_last_known_player_position: bool
var _charge_hitbox_shape: CollisionShape2D


func _init(
	body: CharacterBody2D,
	state_target: Node2D,
	frame_delta: float,
	body_knockback_speed: float,
	body_animation_player: AnimationPlayer,
	body_detection_zone: CollisionShape2D,
	body_charge_hitbox_shape: CollisionShape2D,
	enemy_state_data: Dictionary,
	last_player_position: Vector2,
	has_last_player_position: bool
) -> void:
	super(
		body,
		state_target,
		frame_delta,
		body_knockback_speed,
		body_animation_player,
		enemy_state_data
	)
	detection_zone = body_detection_zone
	_charge_hitbox_shape = body_charge_hitbox_shape
	last_known_player_position = last_player_position
	has_last_known_player_position = has_last_player_position
	if detection_zone == null:
		push_error("Charger requires a DetectionZone CollisionShape2D.")
		return

	var detection_circle := detection_zone.shape as CircleShape2D
	if detection_circle == null:
		push_error("Charger DetectionZone must use a CircleShape2D.")
		return
	detection_range = detection_circle.radius


func has_collided() -> bool:
	return _owner_body != null and _owner_body.get_slide_collision_count() > 0


func set_charge_hitbox_active(active: bool) -> void:
	if _charge_hitbox_shape == null:
		push_error("Charger requires a ChargeHitBox CollisionShape2D.")
		return
	_charge_hitbox_shape.set_deferred("disabled", not active)

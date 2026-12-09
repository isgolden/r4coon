extends enemy_state_context
class_name enemy_state_context_ranger

var _attack_marker: Marker2D
var last_detected_direction: Vector2 = Vector2.ZERO


func _init(
	body: CharacterBody2D,
	state_target: Node2D,
	frame_delta: float,
	body_knockback_speed: float,
	body_animation_player: AnimationPlayer,
	body_attack_marker: Marker2D,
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
	_attack_marker = body_attack_marker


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
		push_error("Ranger state requires a projectile scene.")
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

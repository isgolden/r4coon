extends enemy_behaviour
class_name enemy_behaviour_ranger

const DEFAULT_PROJECTILE_SCENE: PackedScene = preload("res://entities/projectiles/ranger_projectile.tscn")

@export var projectile_scene: PackedScene = DEFAULT_PROJECTILE_SCENE
@export var projectile_speed: float = 240.0
@export var projectile_damage: float = 1.0
@export var attack_cooldown: float = 1.0


func attack(
	owner_body: CharacterBody2D,
	_attack_anim_player: AnimationPlayer,
	target: Node2D,
	_delta: float,
	attack_marker: Marker2D = null
) -> void:
	if owner_body == null or target == null or attack_marker == null:
		return

	var to_target := target.global_position - owner_body.global_position
	if to_target.length_squared() == 0.0:
		return
	owner_body.look_at(target.global_position)

	var shot_direction := target.global_position - attack_marker.global_position
	if shot_direction.length_squared() == 0.0:
		return

	var cooldown_timer := _get_cooldown_timer(owner_body)
	if cooldown_timer == null or not cooldown_timer.is_stopped():
		return

	if projectile_scene == null:
		push_error("Ranger behaviour requires a projectile scene.")
		return

	var projectile_node := projectile_scene.instantiate()
	var projectile := projectile_node as enemy_projectile
	if projectile == null:
		projectile_node.free()
		push_error("Ranger projectile scene must use the enemy_projectile script.")
		return

	var projectile_parent := owner_body.get_tree().current_scene
	if projectile_parent == null:
		projectile_parent = owner_body.get_parent()
	if projectile_parent == null:
		projectile.free()
		push_error("Ranger projectile requires a parent in the scene tree.")
		return

	projectile_parent.add_child(projectile)
	projectile.global_position = attack_marker.global_position
	projectile.launch(shot_direction.normalized(), projectile_speed, projectile_damage)

	cooldown_timer.wait_time = maxf(attack_cooldown, 0.01)
	cooldown_timer.start()


func detect(
	owner_body: CharacterBody2D,
	target: Node2D,
	_delta: float
) -> void:
	if owner_body == null or target == null:
		return

	var to_target := target.global_position - owner_body.global_position
	if to_target.length_squared() > 0.0:
		owner_body.look_at(target.global_position)
		owner_body.velocity = to_target.normalized()


func hurt(
	owner_body: CharacterBody2D,
	attacker: Node2D,
	_delta: float,
	knockback_speed: float
) -> void:
	if owner_body == null or attacker == null:
		return

	var knockback_direction := owner_body.global_position - attacker.global_position
	if knockback_direction.length_squared() > 0.0:
		owner_body.velocity = knockback_direction.normalized() * maxf(knockback_speed, 0.0)


func _get_cooldown_timer(owner_body: CharacterBody2D) -> Timer:
	var timer_node := owner_body.get_node_or_null("RangerAttackCooldown")
	if timer_node != null:
		var existing_timer := timer_node as Timer
		if existing_timer == null:
			push_error("RangerAttackCooldown must be a Timer node.")
		return existing_timer

	var timer := Timer.new()
	timer.name = "RangerAttackCooldown"
	timer.one_shot = true
	owner_body.add_child(timer)
	return timer

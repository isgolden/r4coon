extends enemy_state
class_name enemy_state_close_ranger

const DEFAULT_PROJECTILE_SCENE: PackedScene = preload("res://entities/projectiles/ranger_projectile.tscn")

@export var projectile_scene: PackedScene = DEFAULT_PROJECTILE_SCENE
@export var projectile_speed: float = 240.0
@export var projectile_damage: float = 1.0
@export var attack_cooldown: float = 1.0


func update(context: enemy_state_context) -> void:
	var target := context.target
	if target == null:
		return

	context.face_target()
	var cooldown_timer := context.get_or_create_timer("RangerAttackCooldown")
	if cooldown_timer == null or not cooldown_timer.is_stopped():
		return

	if not context.fire_projectile(projectile_scene, projectile_speed, projectile_damage):
		return

	cooldown_timer.wait_time = maxf(attack_cooldown, 0.01)
	cooldown_timer.start()

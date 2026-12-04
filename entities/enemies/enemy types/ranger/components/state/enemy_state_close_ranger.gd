extends enemy_state
class_name enemy_state_close_ranger

const DEFAULT_PROJECTILE_SCENE: PackedScene = preload("res://entities/projectiles/ranger_projectile.tscn")

@export var projectile_scene: PackedScene = DEFAULT_PROJECTILE_SCENE
@export var projectile_speed: float = 240.0
@export var projectile_damage: float = 1.0
@export var attack_cooldown: float = 1.0


func update(context: enemy_state_context) -> void:
	var ranger_context := context as enemy_state_context_ranger
	if ranger_context == null:
		push_error("Ranger close state requires an enemy_state_context_ranger.")
		return

	var target := ranger_context.target
	if target == null:
		return

	ranger_context.face_target()
	var cooldown_timer := ranger_context.get_or_create_timer("RangerAttackCooldown")
	if cooldown_timer == null or not cooldown_timer.is_stopped():
		return

	if not ranger_context.fire_projectile(projectile_scene, projectile_speed, projectile_damage):
		return

	cooldown_timer.wait_time = maxf(attack_cooldown, 0.01)
	cooldown_timer.start()

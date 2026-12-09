extends enemy_state
class_name enemy_state_detect_ranger

const ATTACK_ANIMATION: StringName = &"animations_ranger/ranger_attack"
const ATTACKING_KEY: StringName = &"ranger_attacking"

var projectile_scene: PackedScene
var projectile_speed: float
var projectile_damage: float
var attack_cooldown: float


func enter(context: enemy_state_context) -> void:
	if not context.has_animation(ATTACK_ANIMATION):
		push_error("Ranger AnimationPlayer requires animations_ranger/ranger_attack.")


func update(context: enemy_state_context) -> void:
	var ranger_context := context as enemy_state_context_ranger
	if ranger_context == null:
		push_error("Ranger detect state requires an enemy_state_context_ranger.")
		return

	var target := ranger_context.target
	if target == null:
		return

	ranger_context.face_target()
	if not ranger_context.has_animation(ATTACK_ANIMATION):
		return

	var cooldown_timer := ranger_context.get_or_create_timer("RangerAttackCooldown")
	if cooldown_timer == null:
		return

	if ranger_context.state_data.get(ATTACKING_KEY, false):
		if ranger_context.is_animation_playing(ATTACK_ANIMATION):
			return

		ranger_context.state_data.erase(ATTACKING_KEY)
		if not ranger_context.fire_projectile(projectile_scene, projectile_speed, projectile_damage):
			return

		cooldown_timer.wait_time = maxf(attack_cooldown, 0.01)
		cooldown_timer.start()
		return

	if cooldown_timer.is_stopped():
		ranger_context.play_animation(ATTACK_ANIMATION)
		ranger_context.state_data[ATTACKING_KEY] = true


func exit(context: enemy_state_context) -> void:
	if context.is_animation_playing(ATTACK_ANIMATION):
		context.play_animation(&"RESET")

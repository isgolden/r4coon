extends enemy_state_hurt
class_name enemy_state_hurt_ninja

var teleport_range: float


func enter(context: enemy_state_context) -> void:
	var ninja_context := context as enemy_state_context_ninja
	if ninja_context == null:
		push_error("Ninja hurt state requires an enemy_state_context_ninja.")
		return
	ninja_context.set_slash_hitbox_active(false)
	ninja_context.play_animation(&"RESET")


func exit(context: enemy_state_context) -> void:
	var ninja_context := context as enemy_state_context_ninja
	if ninja_context == null:
		push_error("Ninja hurt state requires an enemy_state_context_ninja.")
		return
	ninja_context.teleport_away_from_target(teleport_range)

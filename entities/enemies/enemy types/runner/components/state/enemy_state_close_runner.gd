extends enemy_state
class_name enemy_state_close_runner

const ATTACK_ANIMATION := &"animations_runner/ATTACK"


func update(context: enemy_state_context) -> void:
	if context.is_animation_playing(ATTACK_ANIMATION):
		context.stop_moving()
		return

	if context.target == null:
		return

	context.face_target()

	context.stop_moving()
	context.play_animation(ATTACK_ANIMATION)


func exit(context: enemy_state_context) -> void:
	if context.is_animation_playing(ATTACK_ANIMATION):
		context.play_animation("RESET")


func can_transition_from(context: enemy_state_context) -> bool:
	return not context.is_animation_playing(ATTACK_ANIMATION)

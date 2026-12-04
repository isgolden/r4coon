extends enemy_state
class_name enemy_state_close_runner


func update(context: enemy_state_context) -> void:
	if context.target == null:
		return

	context.face_target()

	if not context.is_animation_playing("attack"):
		context.play_animation("attack")

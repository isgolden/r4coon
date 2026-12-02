extends enemy_state
class_name enemy_state_detect


func update(context: enemy_state_context) -> void:
	if context.target == null:
		return

	context.face_target()
	context.move_toward_target()

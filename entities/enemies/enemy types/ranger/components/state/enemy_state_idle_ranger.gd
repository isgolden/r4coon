extends enemy_state
class_name enemy_state_idle_ranger


func update(context: enemy_state_context) -> void:
	var ranger_context := context as enemy_state_context_ranger
	if ranger_context == null:
		push_error("Ranger idle state requires an enemy_state_context_ranger.")
		return

	ranger_context.face_direction(ranger_context.last_detected_direction)
	ranger_context.move_in_direction(ranger_context.last_detected_direction, 0.5)

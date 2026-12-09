extends enemy_state
class_name enemy_state_close_ranger


func update(context: enemy_state_context) -> void:
	var ranger_context := context as enemy_state_context_ranger
	if ranger_context == null:
		push_error("Ranger close state requires an enemy_state_context_ranger.")
		return

	var target := ranger_context.target
	if target == null:
		return

	ranger_context.face_target()
	ranger_context.move_in_direction(-ranger_context.direction_to_target())

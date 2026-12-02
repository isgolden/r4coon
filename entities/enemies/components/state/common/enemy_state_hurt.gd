extends enemy_state
class_name enemy_state_hurt


func update(context: enemy_state_context) -> void:
	context.knockback_from_target()

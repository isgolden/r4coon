extends enemy_state
class_name enemy_state_close_charger

@export var slam_range: float = 80.0


func update(context: enemy_state_context) -> void:
	var target := context.target
	if target == null:
		return

	context.face_target()

	if context.is_animation_playing("attack"):
		context.stop_moving()
		return

	if context.distance_squared_to_target() <= maxf(slam_range, 0.0) ** 2:
		context.stop_moving()
		context.play_animation("attack")
	else:
		context.move_toward_target()


func can_be_interrupted(_context: enemy_state_context) -> bool:
	return false

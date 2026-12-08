extends enemy_state
class_name enemy_state_idle_ninja

const DESTINATION := &"ninja_roam_destination"

var roam_radius: float = 160.0


func enter(context: enemy_state_context) -> void:
	var ninja_context := _get_ninja_context(context)
	if ninja_context == null:
		return
	_choose_destination(ninja_context)


func update(context: enemy_state_context) -> void:
	var ninja_context := _get_ninja_context(context)
	if ninja_context == null:
		return

	var destination: Vector2 = ninja_context.state_data.get(DESTINATION, ninja_context.owner_position())
	if ninja_context.owner_position().distance_squared_to(destination) <= 16.0 ** 2:
		_choose_destination(ninja_context)
		destination = ninja_context.state_data[DESTINATION]
	ninja_context.move_in_direction(ninja_context.owner_position().direction_to(destination))


func _choose_destination(context: enemy_state_context_ninja) -> void:
	var angle := randf() * TAU
	var distance := sqrt(randf()) * maxf(roam_radius, 0.0)
	context.state_data[DESTINATION] = context.get_roam_origin() + Vector2.from_angle(angle) * distance


func _get_ninja_context(context: enemy_state_context) -> enemy_state_context_ninja:
	var ninja_context := context as enemy_state_context_ninja
	if ninja_context == null:
		push_error("Ninja idle state requires an enemy_state_context_ninja.")
	return ninja_context

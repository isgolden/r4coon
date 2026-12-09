extends enemy_state
class_name enemy_state_idle_charger

const ARRIVAL_DISTANCE := 16.0


func update(context: enemy_state_context) -> void:
	var charger_context := context as enemy_state_context_charger
	if charger_context == null:
		push_error("Charger idle state requires an enemy_state_context_charger.")
		return

	if not charger_context.has_last_known_player_position:
		charger_context.stop_moving()
		return

	var direction := charger_context.owner_position().direction_to(
		charger_context.last_known_player_position
	)
	if charger_context.owner_position().distance_squared_to(
		charger_context.last_known_player_position
	) <= ARRIVAL_DISTANCE * ARRIVAL_DISTANCE:
		charger_context.stop_moving()
		return

	charger_context.face_direction(direction)
	charger_context.move_in_direction(direction)

extends enemy_state
class_name enemy_state_detect_charger

const WINDUP_REMAINING := &"charger_windup_remaining"
const CHARGING := &"charger_is_charging"
const CHARGE_COMPLETE := &"charger_charge_complete"
const CHARGE_DIRECTION := &"charger_charge_direction"
const CHARGE_ORIGIN := &"charger_charge_origin"

var windup_delay: float
var charge_speed_multiplier: float


func enter(context: enemy_state_context) -> void:
	var charger_context := _get_charger_context(context)
	if charger_context == null:
		return

	charger_context.state_data[WINDUP_REMAINING] = maxf(windup_delay, 0.0)
	charger_context.state_data[CHARGING] = false
	charger_context.state_data[CHARGE_COMPLETE] = false
	charger_context.set_charge_hitbox_active(false)


func update(context: enemy_state_context) -> void:
	var charger_context := _get_charger_context(context)
	if charger_context == null:
		return

	if bool(charger_context.state_data.get(CHARGING, false)):
		_update_charge(charger_context)
		return

	if bool(charger_context.state_data.get(CHARGE_COMPLETE, false)) or charger_context.target == null:
		return

	charger_context.face_target()
	var remaining_delay := maxf(
		float(charger_context.state_data.get(WINDUP_REMAINING, windup_delay)) - charger_context.delta,
		0.0
	)
	charger_context.state_data[WINDUP_REMAINING] = remaining_delay
	if remaining_delay > 0.0:
		return

	var direction := charger_context.direction_to_target()
	if direction.length_squared() == 0.0:
		charger_context.state_data[CHARGE_COMPLETE] = true
		return

	charger_context.state_data[CHARGE_DIRECTION] = direction
	charger_context.state_data[CHARGE_ORIGIN] = charger_context.owner_position()
	charger_context.state_data[CHARGING] = true
	charger_context.set_charge_hitbox_active(true)
	charger_context.move_in_direction(direction, charge_speed_multiplier)


func _update_charge(context: enemy_state_context_charger) -> void:
	var origin: Vector2 = context.state_data[CHARGE_ORIGIN]
	var distance_travelled := origin.distance_to(context.owner_position())
	if context.has_collided() or distance_travelled >= maxf(context.detection_range, 0.0):
		context.state_data[CHARGING] = false
		context.state_data[CHARGE_COMPLETE] = true
		context.stop_moving()
		context.set_charge_hitbox_active(false)
		return

	var direction: Vector2 = context.state_data[CHARGE_DIRECTION]
	context.move_in_direction(direction, charge_speed_multiplier)


func exit(context: enemy_state_context) -> void:
	var charger_context := _get_charger_context(context)
	if charger_context == null:
		return
	charger_context.set_charge_hitbox_active(false)


func can_be_interrupted(context: enemy_state_context) -> bool:
	return not bool(context.state_data.get(CHARGING, false))


func can_transition_from(context: enemy_state_context) -> bool:
	return not bool(context.state_data.get(CHARGING, false))


func _get_charger_context(context: enemy_state_context) -> enemy_state_context_charger:
	var charger_context := context as enemy_state_context_charger
	if charger_context == null:
		push_error("Charger state requires an enemy_state_context_charger.")
	return charger_context

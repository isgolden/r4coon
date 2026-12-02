extends enemy_state
class_name enemy_state_detect_charger

const WINDUP_REMAINING := &"charger_windup_remaining"
const CHARGING := &"charger_is_charging"
const CHARGE_COMPLETE := &"charger_charge_complete"
const CHARGE_DIRECTION := &"charger_charge_direction"
const CHARGE_ORIGIN := &"charger_charge_origin"

@export var windup_delay: float = 0.5
@export var charge_speed_multiplier: float = 4.0


func enter(context: enemy_state_context) -> void:
	context.state_data[WINDUP_REMAINING] = maxf(windup_delay, 0.0)
	context.state_data[CHARGING] = false
	context.state_data[CHARGE_COMPLETE] = false
	context.set_charge_hitbox_active(false)


func update(context: enemy_state_context) -> void:
	if bool(context.state_data.get(CHARGING, false)):
		_update_charge(context)
		return

	if bool(context.state_data.get(CHARGE_COMPLETE, false)) or context.target == null:
		return

	context.face_target()
	var remaining_delay := maxf(
		float(context.state_data.get(WINDUP_REMAINING, windup_delay)) - context.delta,
		0.0
	)
	context.state_data[WINDUP_REMAINING] = remaining_delay
	if remaining_delay > 0.0:
		return

	var direction := context.direction_to_target()
	if direction.length_squared() == 0.0:
		context.state_data[CHARGE_COMPLETE] = true
		return

	context.state_data[CHARGE_DIRECTION] = direction
	context.state_data[CHARGE_ORIGIN] = context.owner_position()
	context.state_data[CHARGING] = true
	context.set_charge_hitbox_active(true)
	context.move_in_direction(direction, charge_speed_multiplier)


func _update_charge(context: enemy_state_context) -> void:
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
	context.set_charge_hitbox_active(false)


func can_be_interrupted(context: enemy_state_context) -> bool:
	return not bool(context.state_data.get(CHARGING, false))


func can_transition_from(context: enemy_state_context) -> bool:
	return not bool(context.state_data.get(CHARGING, false))

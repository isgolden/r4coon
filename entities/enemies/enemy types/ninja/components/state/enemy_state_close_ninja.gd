extends enemy_state
class_name enemy_state_close_ninja

const PHASE := &"ninja_phase"
const REMAINING := &"ninja_phase_remaining"
const WINDUP := &"windup"
const SLASH := &"slash"
const RETREAT_WAIT := &"retreat_wait"
const RETREAT := &"retreat"
const ATTACK_ANIMATION := &"animations_ninja/ATTACK"

var teleport_range: float
var teleport_spacing: float
var charge_duration: float
var retreat_delay: float


func enter(context: enemy_state_context) -> void:
	var ninja_context := _get_ninja_context(context)
	if ninja_context == null:
		return
	ninja_context.state_data[PHASE] = WINDUP
	ninja_context.state_data[REMAINING] = maxf(charge_duration, 0.0)


func update(context: enemy_state_context) -> void:
	var ninja_context := _get_ninja_context(context)
	if ninja_context == null:
		return

	var target := ninja_context.target if is_instance_valid(ninja_context.target) else null
	ninja_context.target = target
	var phase: StringName = ninja_context.state_data.get(PHASE, WINDUP)
	if target == null and phase == WINDUP:
		return

	if target != null:
		ninja_context.face_target()
	match phase:
		WINDUP:
			ninja_context.stop_moving()
			if _count_down(ninja_context):
				var approach_distance := maxf(teleport_spacing, 0.0)
				ninja_context.teleport_near_target(
					maxf(teleport_range, 0.0) + approach_distance,
					approach_distance
				)
				ninja_context.play_animation(ATTACK_ANIMATION)
				ninja_context.state_data[PHASE] = SLASH
		SLASH:
			ninja_context.stop_moving()
			if not ninja_context.is_animation_playing(ATTACK_ANIMATION):
				ninja_context.play_animation(&"RESET")
				ninja_context.state_data[PHASE] = RETREAT_WAIT
				ninja_context.state_data[REMAINING] = maxf(retreat_delay, 0.0)
		RETREAT_WAIT:
			ninja_context.stop_moving()
			if _count_down(ninja_context):
				ninja_context.state_data[PHASE] = RETREAT
		RETREAT:
			ninja_context.teleport_away_from_target(teleport_range)
			ninja_context.state_data[PHASE] = WINDUP
			ninja_context.state_data[REMAINING] = maxf(charge_duration, 0.0)


func exit(context: enemy_state_context) -> void:
	var ninja_context := _get_ninja_context(context)
	if ninja_context == null:
		return
	ninja_context.set_slash_hitbox_active(false)
	ninja_context.play_animation(&"RESET")


func can_be_interrupted(context: enemy_state_context) -> bool:
	return context.state_data.get(PHASE, WINDUP) != RETREAT


func can_transition_from(context: enemy_state_context) -> bool:
	return context.state_data.get(PHASE, WINDUP) != RETREAT


func _count_down(context: enemy_state_context_ninja) -> bool:
	var remaining := maxf(float(context.state_data.get(REMAINING, 0.0)) - context.delta, 0.0)
	context.state_data[REMAINING] = remaining
	return remaining <= 0.0


func _get_ninja_context(context: enemy_state_context) -> enemy_state_context_ninja:
	var ninja_context := context as enemy_state_context_ninja
	if ninja_context == null:
		push_error("Ninja close state requires an enemy_state_context_ninja.")
	return ninja_context

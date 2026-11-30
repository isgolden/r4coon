extends RefCounted
class_name enemy_state_machine

enum State { IDLE, DETECT, ATTACK, HITSTUN }

var current_state: State = State.IDLE
var current_target: Node2D
var _remaining_time: float = 0.0


func update(attack_target: Node2D, detection_target: Node2D, delta: float) -> void:
	if current_state == State.HITSTUN:
		_remaining_time -= delta
		if _remaining_time <= 0.0:
			_transition_to(State.IDLE)
		return

	if attack_target != null:
		_transition_to(State.ATTACK, attack_target)
	elif detection_target != null:
		_transition_to(State.DETECT, detection_target)
	else:
		_transition_to(State.IDLE)


func enter_hitstun(attacker: Node2D, duration: float) -> void:
	_remaining_time = maxf(duration, 0.0)
	if _remaining_time == 0.0:
		_transition_to(State.IDLE)
	else:
		_transition_to(State.HITSTUN, attacker)


func is_hitstunned() -> bool:
	return current_state == State.HITSTUN


func reset() -> void:
	_transition_to(State.IDLE)


func get_state_name() -> String:
	return State.keys()[current_state]


func _transition_to(next_state: State, target: Node2D = null) -> void:
	current_state = next_state
	current_target = target
	if next_state != State.HITSTUN:
		_remaining_time = 0.0

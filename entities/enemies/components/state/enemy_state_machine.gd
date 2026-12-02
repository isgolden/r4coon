extends RefCounted
class_name enemy_state_machine

var current_state: enemy_state
var current_target: Node2D
var state_data: Dictionary = {}


func update(next_state: enemy_state, context: enemy_state_context) -> void:
	if next_state != current_state:
		if current_state == null or current_state.can_transition_from(context):
			transition_to(next_state, context)
		else:
			context.target = current_target
	else:
		current_target = context.target

	if current_state != null:
		current_state.update(context)


func transition_to(next_state: enemy_state, context: enemy_state_context) -> void:
	var next_target := context.target
	if current_state != null:
		context.target = current_target
		current_state.exit(context)
		context.target = next_target
		context.state_data.clear()

	current_state = next_state
	current_target = next_target
	if current_state != null:
		current_state.enter(context)


func can_be_interrupted(context: enemy_state_context) -> bool:
	return current_state == null or current_state.can_be_interrupted(context)


func reset(initial_state: enemy_state, context: enemy_state_context) -> void:
	transition_to(initial_state, context)


func get_state_name() -> String:
	if current_state == null:
		return "NONE"

	var state_script := current_state.get_script() as Script
	if state_script != null and not state_script.get_global_name().is_empty():
		return state_script.get_global_name()
	return current_state.resource_name if not current_state.resource_name.is_empty() else "STATE"

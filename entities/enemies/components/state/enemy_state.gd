extends Resource
class_name enemy_state

# State resources may be shared; keep per-enemy runtime data on the context owner.

func enter(_context: enemy_state_context) -> void:
	pass


func update(_context: enemy_state_context) -> void:
	pass


func exit(_context: enemy_state_context) -> void:
	pass


func can_be_interrupted(_context: enemy_state_context) -> bool:
	return true


func can_transition_from(_context: enemy_state_context) -> bool:
	return true

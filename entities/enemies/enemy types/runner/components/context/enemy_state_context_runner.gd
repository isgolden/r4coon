extends enemy_state_context
class_name enemy_state_context_runner


func _init(
	body: CharacterBody2D,
	state_target: Node2D,
	frame_delta: float,
	body_knockback_speed: float,
	body_animation_player: AnimationPlayer,
	enemy_state_data: Dictionary
) -> void:
	super(
		body,
		state_target,
		frame_delta,
		body_knockback_speed,
		body_animation_player,
		enemy_state_data
	)

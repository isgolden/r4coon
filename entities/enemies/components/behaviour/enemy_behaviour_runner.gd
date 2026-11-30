extends enemy_behaviour
class_name enemy_behaviour_runner

func attack(
	owner_body: CharacterBody2D,
	attack_anim_player: AnimationPlayer,
	target: Node2D,
	attack_marker: Marker2D,
	_delta: float
) -> void:
	if owner_body == null or attack_anim_player == null or target == null or attack_marker == null:
		return

	var to_target := target.global_position - owner_body.global_position
	if to_target.length_squared() > 0.0:
		owner_body.look_at(target.global_position)

	if not attack_anim_player.is_playing() or attack_anim_player.current_animation != "attack":
		attack_anim_player.play("attack")

func detect(
	owner_body: CharacterBody2D,
	target: Node2D,
	_delta: float
) -> void:
	if owner_body == null or target == null:
		return

	var to_target := target.global_position - owner_body.global_position
	if to_target.length_squared() > 0.0:
		owner_body.look_at(target.global_position)
		owner_body.velocity = to_target.normalized()

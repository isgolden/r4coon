extends enemy_behaviour
class_name enemy_behaviour_runner

func attack(
	owner_body: CharacterBody2D,
	attack_anim_player: AnimationPlayer,
	target: Node2D,
	_delta: float,
	_attack_marker: Marker2D = null
) -> void:
	if owner_body == null or attack_anim_player == null or target == null:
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


func hurt(
	owner_body: CharacterBody2D,
	attacker: Node2D,
	_delta: float,
	knockback_speed: float
) -> void:
	if owner_body == null or attacker == null:
		return

	var knockback_direction := owner_body.global_position - attacker.global_position
	if knockback_direction.length_squared() > 0.0:
		owner_body.velocity = knockback_direction.normalized() * maxf(knockback_speed, 0.0)

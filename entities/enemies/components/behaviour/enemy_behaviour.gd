extends Resource
class_name enemy_behaviour


func attack(
	_owner_body: CharacterBody2D,
	_attack_animPlayer: AnimationPlayer,
	_target: Node2D,
	_delta: float,
	_attack_marker: Marker2D = null
) -> void:
	pass


func detect(
	_owner_body: CharacterBody2D,
	_target: Node2D,
	_delta: float
) -> void:
	pass


func idle(
	_owner_body: CharacterBody2D,
	_target: Node2D,
	_delta: float
) -> void:
	pass


func hurt(
	_owner_body: CharacterBody2D,
	_target: Node2D,
	_delta: float,
	_knockback_speed: float
) -> void:
	pass

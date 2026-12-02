extends enemy_behaviour_controller
class_name charger_enemy_behaviour_controller

@export var charge_range: float = 500.0
@export var detection_range: float = 800.0

var _charge_hitbox_shape: CollisionShape2D


func _get_default_behaviour() -> enemy_behaviour:
	return enemy_behaviour_charger.new()


func _get_close_range() -> float:
	return charge_range


func _get_detection_range() -> float:
	return detection_range


func _configure_enemy_specific_nodes(charge_hitbox_shape: CollisionShape2D) -> void:
	_charge_hitbox_shape = charge_hitbox_shape
	if _charge_hitbox_shape == null:
		push_error("Charger scene must contain a ChargeHitBox CollisionShape2D.")
		return

	var hurtbox_shape := _hurtbox.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if hurtbox_shape == null or hurtbox_shape.shape == null:
		push_error("Enemy Hurtbox must contain a CollisionShape2D with a shape.")
		return

	_charge_hitbox_shape.shape = hurtbox_shape.shape.duplicate()


func _get_charge_hitbox_shape() -> CollisionShape2D:
	return _charge_hitbox_shape

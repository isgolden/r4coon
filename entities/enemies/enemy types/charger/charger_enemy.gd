extends enemy
class_name charger_enemy

@onready var charge_hitbox_shape: CollisionShape2D = $ChargeHitBox/CollisionShape2D
@onready var slam_hitbox_shape: CollisionShape2D = $Attack/HitBox/CollisionShape2D
@onready var charger_behaviour_controller: charger_enemy_behaviour_controller = $BehaviourController


func _ready() -> void:
	charger_behaviour_controller.charge_hitbox_shape = charge_hitbox_shape
	charger_behaviour_controller.detection_shape = detection_shape
	super._ready()

	var charger_stats := stats as charger_enemy_stats
	if charger_stats == null:
		push_error("Charger requires a charger_enemy_stats resource.")
	else:
		_configure_circle_shape_radius(charge_hitbox_shape, charger_stats.charge_hitbox_size, "ChargeHitBox")
		_configure_circle_shape_radius(detection_shape, charger_stats.detection_zone, "DetectionZone")
		_configure_circle_shape_radius(attack_range_shape, charger_stats.charge_range, "AttackRange")
		_configure_circle_shape_radius(slam_hitbox_shape, charger_stats.slam_range, "Attack HitBox")


func _configure_circle_shape_radius(
	collision_shape: CollisionShape2D,
	radius: float,
	shape_name: String
) -> void:
	if collision_shape == null or collision_shape.shape == null:
		push_error("%s must contain a CollisionShape2D with a shape." % shape_name)
		return

	var circle_shape := collision_shape.shape as CircleShape2D
	if circle_shape == null:
		push_error("%s CollisionShape2D must use a CircleShape2D." % shape_name)
		return

	circle_shape = circle_shape.duplicate() as CircleShape2D
	if circle_shape == null:
		push_error("Failed to duplicate the %s CircleShape2D." % shape_name)
		return

	collision_shape.shape = circle_shape
	circle_shape.radius = maxf(radius, 0.0)

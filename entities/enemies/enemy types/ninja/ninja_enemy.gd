extends enemy
class_name ninja_enemy

@onready var slash_hitbox_shape: CollisionShape2D = $Attack/HitBox/CollisionShape2D
@onready var ninja_behaviour_controller: ninja_enemy_behaviour_controller = $BehaviourController


func _ready() -> void:
	ninja_behaviour_controller.slash_hitbox_shape = slash_hitbox_shape
	super._ready()

	var ninja_stats := stats as ninja_enemy_stats
	if ninja_stats == null:
		push_error("Ninja requires a ninja_enemy_stats resource.")
		return

	_configure_circle_shape_radius(slash_hitbox_shape, ninja_stats.slash_range, "Ninja slash HitBox")
	$Attack.position = Vector2.ZERO
extends CharacterBody2D
class_name enemy

const DEATH_ANIMATION_DURATION: float = 0.35

@export var stats: enemy_stats
@export var behaviour: enemy_behaviour
@export var debug_behaviour: bool = true

@onready var health_component: HealthPoints = $HealthComponent
@onready var hurtbox: Area2D = $HurtboxComponent
@onready var attack_animation_player: AnimationPlayer = $AnimationPlayer
@onready var detection_shape: CollisionShape2D = $DetectionZone/CollisionShape2D
@onready var attack_range_shape: CollisionShape2D = $AttackRange/CollisionShape2D
@onready var behaviour_controller: enemy_behaviour_controller = $BehaviourController
@onready var loot_drop: LootDrop = $LootDrop

var _is_dying: bool = false

var attack_direction: Vector2:
	get:
		return behaviour_controller.attack_direction \
			if is_instance_valid(behaviour_controller) \
			else Vector2.ZERO


func rotate_toward_target(target: Node2D, delta: float) -> void:
	if target == null:
		return

	var direction := target.global_position - global_position
	rotate_toward_direction(direction, delta)


func rotate_toward_direction(direction: Vector2, delta: float) -> void:
	if direction.length_squared() == 0.0:
		return

	global_rotation = rotate_toward(
		global_rotation,
		direction.angle(),
		maxf(stats.max_rotation_speed, 0.0) * delta
	)


func _ready() -> void:
	if stats == null:
		push_error("Enemy requires an enemy_stats resource.")
		return
	if (
		health_component == null
		or hurtbox == null
		or attack_animation_player == null
		or behaviour_controller == null
		or loot_drop == null
	):
		push_error("Enemy scene is missing required setup nodes.")
		return

	health_component.died.connect(_on_died)
	health_component.died.connect(loot_drop.drop_ink)
	health_component.health = stats.max_health
	attack_animation_player.speed_scale = stats.attack_speed
	_configure_circle_shape_radius(detection_shape, stats.detection_zone, "DetectionZone")
	_configure_circle_shape_radius(attack_range_shape, stats.attack_range, "AttackRange")

	behaviour = behaviour_controller.setup(
		self,
		stats,
		behaviour,
		debug_behaviour,
		hurtbox,
		attack_animation_player
	)


func _on_died() -> void:
	if _is_dying:
		return

	_is_dying = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	behaviour_controller.set_physics_process(false)
	attack_animation_player.stop()
	collision_layer = 0
	collision_mask = 0

	for node in find_children("*", "Area2D", true, false):
		var area := node as Area2D
		area.set_deferred("monitoring", false)
		area.set_deferred("monitorable", false)

	var death_tween := create_tween()
	death_tween.set_parallel()
	death_tween.tween_property(
		self,
		"scale",
		Vector2.ZERO,
		DEATH_ANIMATION_DURATION
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	death_tween.tween_property(
		self,
		"modulate:a",
		0.0,
		DEATH_ANIMATION_DURATION
	)
	death_tween.chain().tween_callback(queue_free)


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

extends CharacterBody2D
class_name enemy

@export var stats: enemy_stats
@export var behaviour: enemy_behaviour
@export var debug_behaviour: bool = true

@onready var health_component: HealthPoints = $HealthComponent
@onready var hurtbox: Area2D = $HealthComponent/HurtboxComponent
@onready var attack_animation_player: AnimationPlayer = $AnimationPlayer
@onready var detection_shape: CollisionShape2D = $DetectionZone/CollisionShape2D
@onready var attack_range_shape: CollisionShape2D = $AttackRange/CollisionShape2D
@onready var attack_marker: Marker2D = $Attack
@onready var charge_hitbox_shape: CollisionShape2D = get_node_or_null(
	"ChargeHitBox/CollisionShape2D"
)
@onready var behaviour_controller: enemy_behaviour_controller = $BehaviourController

var attack_direction: Vector2:
	get:
		return behaviour_controller.attack_direction \
			if is_instance_valid(behaviour_controller) \
			else Vector2.ZERO


func _ready() -> void:
	behaviour = behaviour_controller.setup(
		self,
		stats,
		behaviour,
		debug_behaviour,
		health_component,
		hurtbox,
		attack_animation_player,
		detection_shape,
		attack_range_shape,
		attack_marker,
		charge_hitbox_shape
	)

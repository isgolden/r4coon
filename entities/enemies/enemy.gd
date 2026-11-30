extends CharacterBody2D

enum State { ATTACK, DETECT, IDLE, HURT }

@export var stats : enemy_stats;
@export var behaviour: enemy_behaviour;
@export var debug_behaviour: bool = true;

var state: State = State.IDLE
var current_target: Node2D
var attack_direction: Vector2 = Vector2.ZERO
var _last_debug_message: String = ""

@onready var healthComp = $HealthComponent;
@onready var hurtBox := $HealthComponent/HurtboxComponent;
@onready var attackAnimPlayer: AnimationPlayer = $AnimationPlayer;
@onready var attackMarker: Marker2D = $Attack;
@onready var detectionShape: CollisionShape2D = $DetectionZone/CollisionShape2D;
@onready var attackRange: CollisionShape2D = $AttackRange/CollisionShape2D;

func _ready() -> void:
	healthComp.health = stats.max_health;
	# hurtBox.connect("area_entered",onHit) # this should be good
	set_detection_zone_radius()
	set_attack_range()


func set_detection_zone_radius() -> void:
	var circle_shape := detectionShape.shape as CircleShape2D
	if circle_shape == null:
		push_error("DetectionZone CollisionShape2D must use a CircleShape2D.")
		return

	circle_shape = circle_shape.duplicate() as CircleShape2D
	if circle_shape == null:
		push_error("Failed to duplicate the DetectionZone CircleShape2D.")
		return

	detectionShape.shape = circle_shape
	circle_shape.radius = maxf(stats.detection_zone, 0.0)

func set_attack_range() -> void:
	var circle_shape := attackRange.shape as CircleShape2D
	if circle_shape == null:
		push_error("Attack Range CollisionShape2D must use a CircleShape2D.")
		return

	circle_shape = circle_shape.duplicate() as CircleShape2D
	if circle_shape == null:
		push_error("Failed to duplicate the Attack Range CircleShape2D.")
		return

	attackRange.shape = circle_shape
	circle_shape.radius = maxf(stats.attack_range, 0.0)


func onHit(area: Area2D) -> void:
	var source: Node = area
	while source != null:
		if source.is_in_group(GroupNames.PLAYER):
			state = State.HURT
			current_target = source as Node2D
			return
		source = source.get_parent()


func clear_hurt_state() -> void:
	if state == State.HURT:
		state = State.IDLE


func _physics_process(_delta: float) -> void:
	if state != State.HURT:
		update_state()

	velocity = Vector2.ZERO

	if behaviour == null:
		attack_direction = Vector2.ZERO
		move_and_slide()
		return

	attack_direction = global_position.direction_to(current_target.global_position) \
		if state == State.ATTACK and is_instance_valid(current_target) \
		else Vector2.ZERO
	apply_behaviour(_delta)
	velocity *= stats.movement_speed
	log_behaviour()
	move_and_slide()


func update_state() -> void:
	current_target = find_target_in_range(stats.attack_range)
	if current_target != null:
		state = State.ATTACK
		return

	current_target = find_target_in_range(stats.detection_zone)
	if current_target != null:
		state = State.DETECT
		return

	state = State.IDLE


func apply_behaviour(delta: float) -> void:
	match state:
		State.ATTACK:
			behaviour.attack(self, attackAnimPlayer, current_target, attackMarker, delta)
		State.DETECT:
			behaviour.detect(self, current_target, delta)
		State.IDLE:
			behaviour.idle(self, null, delta)
		State.HURT:
			behaviour.hurt(self, current_target, delta)

		_:
			push_error("Enemy has an unsupported state.")


func log_behaviour() -> void:
	if not debug_behaviour:
		return

	var target_name := str(current_target.name) if is_instance_valid(current_target) else "none"
	var movement := str(velocity) if velocity != Vector2.ZERO else "null"
	var attack := str(attack_direction) if attack_direction != Vector2.ZERO else "null"
	var message := "Enemy %s: state=%s target=%s movement=%s attack=%s" % [
		name,
		State.keys()[state],
		target_name,
		movement,
		attack,
	]
	if message != _last_debug_message:
		print(message)
		_last_debug_message = message


func find_target_in_range(target_range: float) -> Node2D:
	if stats == null:
		return null

	var range_squared := maxf(target_range, 0.0) ** 2
	var closest_target: Node2D = null
	var closest_distance_squared := INF

	for node in get_tree().get_nodes_in_group(GroupNames.PLAYER):
		var candidate := node as Node2D
		if candidate == null:
			continue

		var distance_squared := global_position.distance_squared_to(candidate.global_position)
		if distance_squared <= range_squared and distance_squared < closest_distance_squared:
			closest_distance_squared = distance_squared
			closest_target = candidate

	return closest_target

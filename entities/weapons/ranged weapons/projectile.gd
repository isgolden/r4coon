class_name Projectile
extends HitBox

@export var lifetime: float = 4.0

var _speed: float = 0.0
var _lifetime_timer: Timer


func _ready() -> void:
	_lifetime_timer = Timer.new()
	_lifetime_timer.one_shot = true
	_lifetime_timer.wait_time = maxf(lifetime, 0.0)
	_lifetime_timer.timeout.connect(queue_free)
	add_child(_lifetime_timer)
	_lifetime_timer.start()
	area_entered.connect(_on_area_entered)
	$ScreenNotifier.screen_exited.connect(queue_free)


func launch(direction: Vector2, speed: float, projectile_damage: float) -> void:
	if direction.length_squared() == 0.0:
		push_error("Projectile direction must not be zero.")
		return
	if projectile_damage < 0.0:
		push_error("Projectile damage cannot be negative.")
		return

	_speed = maxf(speed, 0.0)
	damage = projectile_damage
	rotation = direction.angle()


func _physics_process(delta: float) -> void:
	global_position += transform.x * _speed * delta


func _on_area_entered(_area: Area2D) -> void:
	queue_free()

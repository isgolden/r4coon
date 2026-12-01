extends HitBox
class_name enemy_projectile

@export var lifetime: float = 4.0

var _direction: Vector2 = Vector2.ZERO
var _speed: float = 0.0
var _remaining_lifetime: float = 0.0


func _ready() -> void:
	_remaining_lifetime = maxf(lifetime, 0.0)
	area_entered.connect(_on_area_entered)


func launch(direction: Vector2, speed: float, projectile_damage: float) -> void:
	if direction.length_squared() == 0.0:
		push_error("Projectile direction must not be zero.")
		return
	if projectile_damage < 0.0:
		push_error("Projectile damage cannot be negative.")
		return

	_direction = direction.normalized()
	_speed = maxf(speed, 0.0)
	damage = projectile_damage


func _physics_process(delta: float) -> void:
	global_position += _direction * _speed * delta
	_remaining_lifetime -= delta
	if _remaining_lifetime <= 0.0:
		queue_free()


func _on_area_entered(_area: Area2D) -> void:
	queue_free()

extends Area2D

@export var health_points: HealthPoints


func _ready() -> void:
	if health_points == null:
		push_error("HurtBox requires an assigned HealthPoints component.")
		return

	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if area is HitBox:
		print("HurtBox detected a HitBox collision.")
		health_points.take_damage(area.damage)

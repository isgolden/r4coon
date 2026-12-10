extends Area2D

@export var health_points: HealthPoints


func _ready() -> void:
	if health_points == null:
		push_error("HurtBox requires an assigned HealthPoints component.")
		return

	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if area is HitBox:
		var hit_entity := health_points.get_parent()
		print("%s was hit for %.1f damage." % [hit_entity.name, area.damage])
		health_points.take_damage(area.damage)

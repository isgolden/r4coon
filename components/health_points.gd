class_name HealthPoints
extends Node

signal died

@export var health: float

var _has_died: bool = false


func take_damage(amount: float) -> void:
	if amount < 0.0:
		push_error("Damage amount cannot be negative.")
		return
	if _has_died:
		return

	health = maxf(health - amount, 0.0)
	if health == 0.0:
		_has_died = true
		print("HealthPoints: %s has died." % get_parent().name)
		died.emit()

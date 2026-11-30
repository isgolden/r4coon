class_name HealthPoints
extends Node

@export var health: float


func take_damage(amount: float) -> void:
	if amount < 0.0:
		push_error("Damage amount cannot be negative.")
		return

	health = maxf(health - amount, 0.0)

class_name PickupCollector
extends Area2D

signal ink_collected(amount: float)

@export var stats: PickupCollectorStats

@onready var pickup_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	if stats == null:
		push_error("PickupCollector requires pickup collector stats.")
		return

	var circle_shape := pickup_shape.shape as CircleShape2D
	if circle_shape == null:
		push_error("PickupCollector requires a CircleShape2D.")
		return

	circle_shape = circle_shape.duplicate() as CircleShape2D
	pickup_shape.shape = circle_shape
	circle_shape.radius = stats.pickup_range


func _on_area_entered(area: Area2D) -> void:
	var ink := area as Ink
	if ink == null:
		return

	var tween := create_tween()
	tween.tween_property(ink, "global_position", global_position, 0.2)
	tween.tween_callback(_consume_ink.bind(ink))


func _consume_ink(ink: Ink) -> void:
	if not is_instance_valid(ink):
		return

	ink_collected.emit(ink.ink_amount)
	ink.queue_free()

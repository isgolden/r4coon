class_name LootDrop
extends Node

const INK_SCENE: PackedScene = preload("res://entities/enemies/ink.tscn")


func drop_ink() -> void:
	var enemy := get_parent() as Node2D
	var spawn_parent := enemy.get_parent() if enemy != null else null
	if spawn_parent == null:
		push_error("LootDrop requires an enemy with a parent node.")
		return

	var ink := INK_SCENE.instantiate() as Area2D
	if ink == null:
		push_error("Ink scene root must be an Area2D.")
		return

	ink.global_position = enemy.global_position
	spawn_parent.add_child(ink)

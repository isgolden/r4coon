class_name WeaponSocket
extends Node2D


func mount_weapon(weapon: Node2D) -> void:
	add_child(weapon)


func queue_free_weapon(weapon: Node2D) -> void:
	if not is_instance_valid(weapon) or weapon.get_parent() != self:
		push_error("WeaponSocket can only free a weapon mounted to itself.")
		return
	weapon.queue_free()

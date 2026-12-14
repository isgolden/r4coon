class_name BaseWeapon
extends Node2D

signal attack_finished

@export var definition: WeaponDefinition


func attack() -> bool:
	push_error("BaseWeapon.attack must be implemented by a weapon type.")
	return false


func persists_between_attacks() -> bool:
	return false

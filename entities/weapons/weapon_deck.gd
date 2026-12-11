class_name WeaponDeck
extends Node2D

const MELEE_WEAPON_SCENE: PackedScene = preload("res://entities/weapons/melee weapons/melee_weapon.tscn")
const RANGED_WEAPON_SCENE: PackedScene = preload("res://entities/weapons/ranged weapons/ranged_weapon.tscn")

@export var weapon_ids: Array[StringName] = [&"training_blade"]
@export_dir var weapon_definitions_path: String = "res://entities/weapons/melee weapons"

@onready var weapon_socket: WeaponSocket = $WeaponSocket

var selected_weapon_index: int = 0
var active_weapon: Node2D


func select_weapon(weapon_id: StringName) -> bool:
	var index := weapon_ids.find(weapon_id)
	if index < 0:
		push_error("WeaponDeck does not contain weapon id '%s'." % weapon_id)
		return false

	selected_weapon_index = index
	return true


func attack() -> bool:
	if is_instance_valid(active_weapon):
		if active_weapon is BaseRangedWeapon:
			return (active_weapon as BaseRangedWeapon).fire()
		return false
	if weapon_ids.is_empty():
		push_error("WeaponDeck requires at least one weapon id.")
		return false
	if selected_weapon_index < 0 or selected_weapon_index >= weapon_ids.size():
		push_error("WeaponDeck selected_weapon_index is outside weapon_ids.")
		return false

	var weapon_id := weapon_ids[selected_weapon_index]
	if weapon_id.is_empty():
		push_error("WeaponDeck weapon ids cannot be empty.")
		return false

	var definition_path := "%s/%s.tres" % [weapon_definitions_path.trim_suffix("/"), weapon_id]
	if not ResourceLoader.exists(definition_path):
		push_error("Weapon definition was not found: %s" % definition_path)
		return false

	var loaded_definition := load(definition_path)
	if loaded_definition is MeleeWeaponDefinition:
		return _create_melee_weapon(loaded_definition as MeleeWeaponDefinition, weapon_id)
	if loaded_definition is RangedWeaponDefinition:
		return _create_ranged_weapon(loaded_definition as RangedWeaponDefinition, weapon_id)

	push_error("Weapon definition must be a MeleeWeaponDefinition or RangedWeaponDefinition: %s" % definition_path)
	return false


func _create_melee_weapon(definition: MeleeWeaponDefinition, weapon_id: StringName) -> bool:
	if definition.id != weapon_id:
		push_error("Weapon definition id must match its .tres filename: %s" % weapon_id)
		return false

	if definition.swing_duration <= 0.0 or definition.base_speed <= 0.0:
		push_error("Weapon definition swing_duration and base_speed must be greater than zero.")
		return false

	var weapon := MELEE_WEAPON_SCENE.instantiate() as BaseMeleeWeapon
	if weapon == null:
		push_error("The melee weapon scene root must use BaseMeleeWeapon.")
		return false

	weapon.definition = definition
	weapon.position = definition.grip_offset
	weapon_socket.mount_weapon(weapon)
	active_weapon = weapon
	weapon.animation_player.animation_finished.connect(
		_on_weapon_animation_finished.bind(weapon),
		CONNECT_ONE_SHOT
	)
	weapon.swing()
	return true


func _create_ranged_weapon(definition: RangedWeaponDefinition, weapon_id: StringName) -> bool:
	if definition.id != weapon_id:
		push_error("Weapon definition id must match its .tres filename: %s" % weapon_id)
		return false
	if definition.projectile_scene == null:
		push_error("RangedWeaponDefinition requires a projectile scene.")
		return false
	if definition.fire_rate <= 0.0:
		push_error("RangedWeaponDefinition fire_rate must be greater than zero.")
		return false

	var weapon := RANGED_WEAPON_SCENE.instantiate() as BaseRangedWeapon
	if weapon == null:
		push_error("The ranged weapon scene root must use BaseRangedWeapon.")
		return false

	weapon.definition = definition
	weapon.position = definition.grip_offset
	weapon_socket.mount_weapon(weapon)
	active_weapon = weapon
	return weapon.fire()


func _on_weapon_animation_finished(animation_name: StringName, weapon: BaseMeleeWeapon) -> void:
	if animation_name != &"swing":
		return
	if active_weapon == weapon:
		active_weapon = null
	weapon_socket.queue_free_weapon(weapon)

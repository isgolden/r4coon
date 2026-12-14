class_name WeaponDeck
extends Node2D

signal deck_changed

@export var starting_deck: WeaponDeckDefinition

@onready var weapon_socket: WeaponSocket = $WeaponSocket

var deck: Array[WeaponDefinition] = []
var weapon_instances: Array[BaseWeapon] = []
var attack_index: int = 0
var active_weapon: BaseWeapon
var cycle_cooldown_timer: Timer


func _ready() -> void:
	if starting_deck == null:
		push_error("WeaponDeck requires a starting deck resource.")
		return

	deck = starting_deck.weapons.duplicate()
	for definition in deck:
		if not _is_valid_definition(definition):
			deck.clear()
			return
	weapon_instances.resize(deck.size())

	cycle_cooldown_timer = Timer.new()
	cycle_cooldown_timer.one_shot = true
	cycle_cooldown_timer.timeout.connect(_on_cycle_cooldown_timeout)
	add_child(cycle_cooldown_timer)


func add_weapon(definition: WeaponDefinition, index: int = -1) -> bool:
	if not _is_valid_definition(definition):
		return false
	if index == -1:
		index = deck.size()
	if index < 0 or index > deck.size():
		push_error("WeaponDeck add index is outside the deck.")
		return false

	deck.insert(index, definition)
	weapon_instances.insert(index, null)
	if deck.size() == 1:
		attack_index = 0
	elif index <= attack_index:
		attack_index += 1
	deck_changed.emit()
	return true


func remove_weapon(index: int) -> bool:
	if index < 0 or index >= deck.size():
		push_error("WeaponDeck remove index is outside the deck.")
		return false

	_discard_weapon(index)
	deck.remove_at(index)
	weapon_instances.remove_at(index)
	if deck.is_empty():
		attack_index = 0
	elif index < attack_index:
		attack_index -= 1
	elif attack_index >= deck.size():
		attack_index = 0
	deck_changed.emit()
	return true


func replace_weapon(index: int, definition: WeaponDefinition) -> bool:
	if index < 0 or index >= deck.size():
		push_error("WeaponDeck replace index is outside the deck.")
		return false
	if not _is_valid_definition(definition):
		return false

	_discard_weapon(index)
	deck[index] = definition
	deck_changed.emit()
	return true


func move_weapon(from_index: int, to_index: int) -> bool:
	if from_index < 0 or from_index >= deck.size():
		push_error("WeaponDeck move source index is outside the deck.")
		return false
	if to_index < 0 or to_index >= deck.size():
		push_error("WeaponDeck move destination index is outside the deck.")
		return false
	if from_index == to_index:
		return true

	var definition: WeaponDefinition = deck.pop_at(from_index)
	deck.insert(to_index, definition)
	var weapon: BaseWeapon = weapon_instances.pop_at(from_index)
	weapon_instances.insert(to_index, weapon)
	if attack_index == from_index:
		attack_index = to_index
	elif from_index < attack_index and to_index >= attack_index:
		attack_index -= 1
	elif from_index > attack_index and to_index <= attack_index:
		attack_index += 1
	deck_changed.emit()
	return true


func select_weapon(weapon_id: StringName) -> bool:
	for index in range(deck.size()):
		if deck[index] != null and deck[index].id == weapon_id:
			return select_weapon_at(index)

	push_error("WeaponDeck does not contain weapon id '%s'." % weapon_id)
	return false


func select_weapon_at(index: int) -> bool:
	if index < 0 or index >= deck.size():
		push_error("WeaponDeck selected index is outside the deck.")
		return false

	attack_index = index
	return true


func attack() -> bool:
	if cycle_cooldown_timer != null and not cycle_cooldown_timer.is_stopped():
		return false
	if is_instance_valid(active_weapon):
		return false
	if deck.is_empty():
		push_error("WeaponDeck requires at least one weapon.")
		return false
	if attack_index < 0 or attack_index >= deck.size():
		push_error("WeaponDeck attack_index is outside the deck.")
		return false

	var definition := deck[attack_index]
	if not _is_valid_definition(definition):
		return false

	var attack_succeeded := _attack_with_weapon(definition, attack_index)

	if attack_succeeded:
		_advance_attack_index()
	return attack_succeeded


func _is_valid_definition(definition: WeaponDefinition) -> bool:
	if definition == null:
		push_error("WeaponDeck cannot contain a null weapon definition.")
		return false
	if definition.id.is_empty():
		push_error("Weapon definition id cannot be empty.")
		return false
	if definition.weapon_scene == null:
		push_error("Weapon definition requires a weapon scene.")
		return false
	return true


func _attack_with_weapon(definition: WeaponDefinition, index: int) -> bool:
	var weapon := weapon_instances[index]
	if not is_instance_valid(weapon):
		var weapon_node := definition.weapon_scene.instantiate()
		weapon = weapon_node as BaseWeapon
		if weapon == null:
			weapon_node.free()
			push_error("Weapon definition scene root must use BaseWeapon.")
			return false

		weapon.definition = definition
		weapon.position = definition.grip_offset
		weapon_socket.mount_weapon(weapon)
		if weapon.persists_between_attacks():
			weapon_instances[index] = weapon
		else:
			active_weapon = weapon
			weapon.attack_finished.connect(
				_on_weapon_attack_finished.bind(weapon),
				CONNECT_ONE_SHOT
			)

	_set_weapon_visibility(index)
	var attack_succeeded := weapon.attack()
	if not attack_succeeded and not weapon.persists_between_attacks():
		if active_weapon == weapon:
			active_weapon = null
		weapon_socket.queue_free_weapon(weapon)
	return attack_succeeded


func _discard_weapon(index: int) -> void:
	var weapon := weapon_instances[index]
	if is_instance_valid(weapon):
		weapon_socket.queue_free_weapon(weapon)
	weapon_instances[index] = null


func _set_weapon_visibility(visible_index: int) -> void:
	for index in range(weapon_instances.size()):
		var weapon := weapon_instances[index]
		if is_instance_valid(weapon):
			weapon.visible = index == visible_index


func _on_weapon_attack_finished(weapon: BaseWeapon) -> void:
	if active_weapon == weapon:
		active_weapon = null
	weapon_socket.queue_free_weapon(weapon)


func _advance_attack_index() -> void:
	attack_index += 1
	if attack_index < deck.size():
		return

	if starting_deck.attack_cycle_cooldown <= 0.0:
		_on_cycle_cooldown_timeout()
	else:
		cycle_cooldown_timer.start(starting_deck.attack_cycle_cooldown)


func _on_cycle_cooldown_timeout() -> void:
	print("WeaponDeck attack cycle cooldown finished.")
	attack_index = 0

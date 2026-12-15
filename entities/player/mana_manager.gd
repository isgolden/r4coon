class_name ManaManager
extends Node

const MANA_DRAIN_AMOUNT: float = 1.0
const MANA_DRAIN_INTERVAL: float = 0.5

signal mana_changed(current_mana: float, max_mana: float)
signal mana_depleted

@export var stats: ManaManagerStats

@onready var regeneration_timer: Timer = $RegenerationTimer

var current_mana: float = 0.0


func _ready() -> void:
	if stats == null:
		push_error("ManaManager requires mana manager stats.")
		return

	current_mana = 0.0
	regeneration_timer.wait_time = MANA_DRAIN_INTERVAL
	regeneration_timer.timeout.connect(_drain_mana)
	mana_changed.emit(current_mana, stats.max_mana)


func add_mana(amount: float) -> void:
	if amount < 0.0:
		push_error("Mana amount cannot be negative.")
		return

	_set_mana(current_mana + amount)
	if current_mana > 0.0 and regeneration_timer.is_stopped():
		regeneration_timer.start()


func remove_mana(amount: float) -> bool:
	if amount < 0.0:
		push_error("Mana amount cannot be negative.")
		return false
	if amount > current_mana:
		return false

	_set_mana(current_mana - amount)
	if is_zero_approx(current_mana):
		regeneration_timer.stop()
		print("Mana depleted.")
	return true


func _drain_mana() -> void:
	remove_mana(minf(MANA_DRAIN_AMOUNT, current_mana))


func _set_mana(amount: float) -> void:
	var next_mana := clampf(amount, 0.0, stats.max_mana)
	if is_equal_approx(next_mana, current_mana):
		return

	current_mana = next_mana
	mana_changed.emit(current_mana, stats.max_mana)
	if is_zero_approx(current_mana):
		mana_depleted.emit()

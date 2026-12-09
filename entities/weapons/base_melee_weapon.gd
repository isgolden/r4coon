class_name BaseMeleeWeapon
extends Node2D

const BASE_SWING_DURATION: float = 0.4

@export var definition: MeleeWeaponDefinition

@onready var hitbox: HitBox = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var swing_sound: AudioStreamPlayer2D = $SwingSound


func _ready() -> void:
	if definition == null:
		return

	hitbox.damage = definition.damage
	if hitbox_shape.shape is RectangleShape2D:
		var shape := hitbox_shape.shape.duplicate() as RectangleShape2D
		shape.size.x = definition.reach
		hitbox_shape.shape = shape
		hitbox_shape.position.x = definition.reach / 2.0
	if definition.swing_sound != null:
		swing_sound.stream = definition.swing_sound


func swing() -> void:
	if definition != null and definition.swing_duration <= 0.0:
		push_error("MeleeWeaponDefinition swing_duration must be greater than zero.")
		return

	var duration := BASE_SWING_DURATION
	if definition != null:
		duration = definition.swing_duration
	animation_player.play(&"swing", -1.0, BASE_SWING_DURATION / duration)
	if swing_sound.stream != null:
		swing_sound.play()

class_name BaseMeleeWeapon
extends BaseWeapon

const BASE_SWING_DURATION: float = 0.4

@onready var visuals: Sprite2D = $Visuals
@onready var hitbox: HitBox = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var swing_sound: AudioStreamPlayer2D = $SwingSound


func _ready() -> void:
	if not definition is MeleeWeaponDefinition:
		push_error("MeleeWeapon requires a MeleeWeaponDefinition.")
		return

	var melee_definition := definition as MeleeWeaponDefinition
	if melee_definition.texture != null:
		visuals.texture = melee_definition.texture
	hitbox.damage = melee_definition.base_damage
	if hitbox_shape.shape is RectangleShape2D:
		var shape := hitbox_shape.shape.duplicate() as RectangleShape2D
		shape.size.x = melee_definition.reach
		hitbox_shape.shape = shape
		hitbox_shape.position.x = melee_definition.reach / 2.0
	if melee_definition.swing_sound != null:
		swing_sound.stream = melee_definition.swing_sound
	animation_player.animation_finished.connect(_on_animation_finished)


func attack() -> bool:
	if not definition is MeleeWeaponDefinition:
		push_error("MeleeWeapon requires a MeleeWeaponDefinition.")
		return false

	var melee_definition := definition as MeleeWeaponDefinition
	if melee_definition.swing_duration <= 0.0:
		push_error("MeleeWeaponDefinition swing_duration must be greater than zero.")
		return false
	if melee_definition.base_speed <= 0.0:
		push_error("MeleeWeaponDefinition base_speed must be greater than zero.")
		return false

	animation_player.play(
		&"swing",
		-1.0,
		BASE_SWING_DURATION / melee_definition.swing_duration * melee_definition.base_speed
	)
	if swing_sound.stream != null:
		swing_sound.play()
	return true


func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == &"swing":
		attack_finished.emit()

class_name MeleeWeaponDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var texture: Texture2D
@export var card: Texture2D
@export var base_damage: float = 1.0
@export var base_speed: float = 1.0
@export var grip_offset: Vector2 = Vector2.ZERO
@export_range(1.0, 256.0, 1.0, "suffix:px") var reach: float = 64.0
@export_range(0.01, 5.0, 0.01, "suffix:s") var swing_duration: float = 0.4
@export var swing_sound: AudioStream

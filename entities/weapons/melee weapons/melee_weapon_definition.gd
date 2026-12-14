class_name MeleeWeaponDefinition
extends WeaponDefinition

@export var base_damage: float = 1.0
@export var base_speed: float = 1.0
@export_range(1.0, 256.0, 1.0, "suffix:px") var reach: float = 64.0
@export_range(0.01, 5.0, 0.01, "suffix:s") var swing_duration: float = 0.4
@export var swing_sound: AudioStream

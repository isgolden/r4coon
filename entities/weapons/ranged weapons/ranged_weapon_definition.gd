class_name RangedWeaponDefinition
extends WeaponDefinition

@export var projectile_scene: PackedScene
@export_range(0.0, 1000.0, 1.0, "suffix:damage") var base_damage: float = 1.0
@export_range(0.0, 2000.0, 1.0, "suffix:px/s") var projectile_speed: float = 400.0
@export_range(0.01, 60.0, 0.01, "suffix:shots/s") var fire_rate: float = 4.0
@export_range(0.1, 30.0, 0.1, "suffix:s") var projectile_lifetime: float = 4.0
@export var fire_sound: AudioStream

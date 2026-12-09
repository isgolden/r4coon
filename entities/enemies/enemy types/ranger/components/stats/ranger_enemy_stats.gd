extends enemy_stats
class_name ranger_enemy_stats

const DEFAULT_PROJECTILE_SCENE: PackedScene = preload("res://entities/projectiles/ranger_projectile.tscn")

@export var projectile_scene: PackedScene = DEFAULT_PROJECTILE_SCENE
@export var projectile_speed: float = 240.0
@export var projectile_damage: float = 1.0
@export var attack_cooldown: float = 1.0

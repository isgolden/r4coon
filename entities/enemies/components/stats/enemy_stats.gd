extends Resource
class_name enemy_stats

@export var max_health : float = 20;
@export var movement_speed : float = 30.0;
@export var knockback_speed: float = 180.0;
@export var hitstun_duration: float = 0.2;
@export var attack_range : float = 100.0;
@export var attack_speed : float = 1.0;
@export var detection_zone : float = 500.0;
@export_range(0.0, 20.0, 0.1, "suffix:rad/s") var max_rotation_speed: float = 5.0

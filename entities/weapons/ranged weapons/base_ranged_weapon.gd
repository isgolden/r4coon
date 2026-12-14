class_name BaseRangedWeapon
extends BaseWeapon

@onready var visuals: Sprite2D = $Visuals
@onready var origin: Marker2D = $Origin
@onready var cooldown_timer: Timer = $CooldownTimer
@onready var sound_effect: AudioStreamPlayer2D = $SoundEffect
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	if not definition is RangedWeaponDefinition:
		push_error("RangedWeapon requires a RangedWeaponDefinition.")
		return
	var ranged_definition := definition as RangedWeaponDefinition
	if ranged_definition.projectile_scene == null:
		push_error("RangedWeaponDefinition requires a projectile scene.")
		return
	if ranged_definition.fire_rate <= 0.0:
		push_error("RangedWeaponDefinition fire_rate must be greater than zero.")
		return

	visuals.texture = ranged_definition.texture
	sound_effect.stream = ranged_definition.fire_sound
	cooldown_timer.wait_time = 1.0 / ranged_definition.fire_rate


func attack() -> bool:
	if not definition is RangedWeaponDefinition:
		push_error("RangedWeapon requires a RangedWeaponDefinition.")
		return false
	var ranged_definition := definition as RangedWeaponDefinition
	if ranged_definition.projectile_scene == null:
		push_error("RangedWeaponDefinition requires a projectile scene.")
		return false
	if not cooldown_timer.is_stopped():
		return false

	var projectile_node := ranged_definition.projectile_scene.instantiate()
	var projectile := projectile_node as Projectile
	if projectile == null:
		projectile_node.free()
		push_error("RangedWeapon projectile scene must use the Projectile script.")
		return false

	var projectile_parent := get_tree().current_scene
	if projectile_parent == null:
		projectile_parent = get_parent()
	if projectile_parent == null:
		projectile.free()
		push_error("RangedWeapon requires a parent in the scene tree.")
		return false

	projectile.global_transform = origin.global_transform
	projectile.lifetime = ranged_definition.projectile_lifetime
	projectile.launch(
		projectile.transform.x,
		ranged_definition.projectile_speed,
		ranged_definition.base_damage
	)
	projectile_parent.add_child(projectile)
	cooldown_timer.start()
	if sound_effect.stream != null:
		sound_effect.play()
	if animation_player.has_animation(&"fire"):
		animation_player.play(&"fire")
	return true


func persists_between_attacks() -> bool:
	return true

extends enemy_behaviour
class_name ninja_enemy_behaviour


func _init() -> void:
	idle_state = enemy_state_idle_ninja.new()
	close_state = enemy_state_close_ninja.new()
	hurt_state = enemy_state_hurt_ninja.new()

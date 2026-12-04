extends enemy
class_name ranger_enemy

@onready var attack_marker: Marker2D = $Attack
@onready var ranger_behaviour_controller: ranger_enemy_behaviour_controller = $BehaviourController


func _ready() -> void:
	if attack_marker == null:
		push_error("Ranger scene must contain an Attack Marker2D.")
	else:
		ranger_behaviour_controller.attack_marker = attack_marker

	super._ready()

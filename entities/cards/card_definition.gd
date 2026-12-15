class_name CardDefinition
extends Resource

enum TriggerType {
	SPELL,
	AUTO_CAST,
	CONDITIONAL,
}

@export var id: StringName
@export var display_name: String
@export var trigger_type: TriggerType = TriggerType.SPELL
@export var condition_event: StringName
@export_range(0.0, 10000.0, 1.0) var mana_amount: float = 1.0


func use(_context: Node) -> void:
	push_error("CardDefinition.use must be overridden by a card effect.")

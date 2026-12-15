class_name CardDeck
extends Node

signal card_drawn(card: CardDefinition)
signal card_used(card: CardDefinition)
signal spell_cards_changed

@export var draw_pile: Array[CardDefinition] = []
@export var mana_manager: ManaManager

var spell_cards: Array[CardDefinition] = []
var conditional_cards: Array[CardDefinition] = []
var is_mana_depleted: bool = true
var is_hand_empty: bool = true


func _ready() -> void:
	call_deferred("_try_draw_card")


func draw_next_card() -> bool:
	if mana_manager == null:
		push_error("CardDeck requires a ManaManager to draw cards.")
		return false
	if mana_manager.current_mana > 0.0:
		return false
	if draw_pile.is_empty():
		push_error("CardDeck cannot draw because its draw pile is empty.")
		return false

	var card: CardDefinition = draw_pile.front()
	if card == null:
		push_error("CardDeck draw pile cannot contain empty card definitions.")
		return false
	if card.trigger_type == CardDefinition.TriggerType.CONDITIONAL and card.condition_event.is_empty():
		push_error("Conditional card '%s' requires a condition_event." % card.id)
		return false

	draw_pile.pop_front()
	is_mana_depleted = false
	is_hand_empty = false
	card_drawn.emit(card)
	mana_manager.add_mana(card.mana_amount)
	print("Drew card: %s, Mana added: %f, Current mana: %f" % [card.id, card.mana_amount, mana_manager.current_mana])

	match card.trigger_type:
		CardDefinition.TriggerType.SPELL:
			spell_cards.append(card)
			spell_cards_changed.emit()
		CardDefinition.TriggerType.AUTO_CAST:
			_use_card(card)
			is_hand_empty = true
			_try_draw_card()
		CardDefinition.TriggerType.CONDITIONAL:
			conditional_cards.append(card)
		_:
			push_error("Card '%s' has an unsupported trigger type." % card.id)
			return false

	return true


func use_spell_card() -> bool:
	print("Attempting to use a spell card. Spell cards available: %d" % spell_cards.size())
	if spell_cards.is_empty():
		return false

	var card: CardDefinition = spell_cards.pop_front()
	spell_cards_changed.emit()
	_use_card(card)
	is_hand_empty = spell_cards.is_empty()
	_try_draw_card()
	return true


func notify_condition(condition_event: StringName) -> void:
	if condition_event.is_empty():
		push_error("CardDeck condition events cannot be empty.")
		return

	var cards_to_use: Array[CardDefinition] = []
	var cards_still_waiting: Array[CardDefinition] = []
	for card: CardDefinition in conditional_cards:
		if card.condition_event == condition_event:
			cards_to_use.append(card)
		else:
			cards_still_waiting.append(card)
	conditional_cards = cards_still_waiting

	for card in cards_to_use:
		_use_card(card)
	is_hand_empty = true
	_try_draw_card()


func _on_mana_depleted() -> void:
	is_mana_depleted = true
	_try_draw_card()


func _try_draw_card() -> void:
	if is_mana_depleted and is_hand_empty:
		draw_next_card()


func _use_card(card: CardDefinition) -> void:
	card.use(get_parent())
	card_used.emit(card)

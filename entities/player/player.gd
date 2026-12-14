extends CharacterBody2D

const inputHandler := preload("res://entities/player/components/player_input.gd");
var handleInp : input_handler = inputHandler.new();

#honestly i would rather just referance all components from one script per instance, keeps things a bit cleaner, but i can appreaciate the modularity this brings.

@export var stats : player_stats;

@onready var healthComp = $HealthComponent;
@onready var weapon_deck: WeaponDeck = $WeaponDeck
@onready var card_deck: CardDeck = $CardDeck
@onready var spell_button: Button = $CanvasLayer/SpellButton

func _ready():
	add_to_group(GroupNames.PLAYER)
	handleInp.pStats = stats;
	handleInp.attack_pressed.connect(attack)
	spell_button.pressed.connect(card_deck.use_spell_card)
	card_deck.spell_cards_changed.connect(_refresh_spell_button)
	_refresh_spell_button()
	healthComp.health = stats.maxHealth; # i think this is what you mean, better to depend on one stat block rather than share it right?

func attack() -> bool:
	return weapon_deck.attack()

func _refresh_spell_button() -> void:
	spell_button.disabled = card_deck.spell_cards.is_empty()

func _physics_process(delta: float) -> void:
	if not handleInp.mVec.is_zero_approx():
		rotation = handleInp.mVec.angle()
	velocity = handleInp.mVec*delta*1000;
	move_and_slide(); # temp, unless its all we need
	
func _process(delta: float) -> void:
	#because the player input script isnt attatched to a node, none of the functions actually run.
	#doing this little hacky thing until i remeber to bring it up.
	handleInp.handle_input();

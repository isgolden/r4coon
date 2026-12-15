extends CharacterBody2D

const inputHandler := preload("res://entities/player/components/player_input.gd");
var handleInp : input_handler = inputHandler.new();

#honestly i would rather just referance all components from one script per instance, keeps things a bit cleaner, but i can appreaciate the modularity this brings.

@export var stats : player_stats;

@onready var healthComp = $HealthComponent;
@onready var weapon_deck: WeaponDeck = $WeaponDeck
@onready var card_deck: CardDeck = $CardDeck

var total_ink: float = 0.0
var dash_direction: Vector2 = Vector2.ZERO
var dash_distance_remaining: float = 0.0
var dash_cooldown_remaining: float = 0.0
var dash_requested: bool = false


func _ready():
	add_to_group(GroupNames.PLAYER)
	handleInp.pStats = stats;
	handleInp.attack_pressed.connect(attack)
	handleInp.spell_pressed.connect(use_spell)
	handleInp.dash_pressed.connect(_on_dash_pressed)
	healthComp.health = stats.maxHealth; # i think this is what you mean, better to depend on one stat block rather than share it right?

func attack() -> bool:
	return weapon_deck.attack()

func use_spell() -> bool:
	print("use spell called")
	return card_deck.use_spell_card()

func _on_dash_pressed() -> void:
	dash_requested = true


func add_ink(amount: float) -> void:
	if amount < 0.0:
		push_error("Ink amount cannot be negative.")
		return

	total_ink += amount
	print("Ink collected: ", total_ink)


func _physics_process(delta: float) -> void:
	dash_cooldown_remaining = maxf(dash_cooldown_remaining - delta, 0.0)

	if not handleInp.mVec.is_zero_approx():
		rotation = handleInp.mVec.angle()

	var should_dash := dash_requested
	dash_requested = false
	if should_dash and dash_cooldown_remaining == 0.0:
		if stats.dashDistance > 0.0 and stats.dashSpeed > 0.0:
			dash_direction = handleInp.mVec.normalized()
			if dash_direction.is_zero_approx():
				dash_direction = Vector2.RIGHT.rotated(rotation)
			dash_distance_remaining = stats.dashDistance
			dash_cooldown_remaining = stats.dashCooldown

	if dash_distance_remaining > 0.0:
		var dash_step := minf(stats.dashSpeed * delta, dash_distance_remaining)
		velocity = dash_direction * dash_step / delta
		dash_distance_remaining -= dash_step
	else:
		velocity = handleInp.mVec*delta*1000

	move_and_slide(); # temp, unless its all we need
	
func _process(delta: float) -> void:
	#because the player input script isnt attatched to a node, none of the functions actually run.
	#doing this little hacky thing until i remeber to bring it up.
	handleInp.handle_input();

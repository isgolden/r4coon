class_name input_handler

signal attack_pressed
signal spell_pressed
signal dash_pressed

@export var pStats : player_stats

@export var mVec : Vector2 = Vector2(0,0);
# i assume what yall want here is an input of player stats and an 
# output of movment vectors? a little confused on why player and 
# player_input are different scripts

var dis = 0;

func handle_input() -> void:
	if Input.is_action_just_pressed("attack"):
		attack_pressed.emit()
	if Input.is_action_just_pressed("use_spell"):
		spell_pressed.emit()
	if Input.is_action_just_pressed("dash"):
		dash_pressed.emit()

	mVec = Input.get_vector("left","right","up","down");
	if mVec.is_zero_approx():
		return
	dis = sqrt(mVec.x*mVec.x+mVec.y*mVec.y); # not predividing in case we ever need dis in the future
	mVec.x /= dis;
	mVec.y /= dis;
	if pStats:
		mVec *= pStats.mvSpeed;
	else:
		push_error("player stats undefined in input handeler")

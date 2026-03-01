extends Node

var alternate_head = false
var infinite_money = false

var grid_data = []
var missiles = 0
var scrap = 0

var num_arms_full = 0
var num_legs_full = 0

var num_legs = 0
var num_arms = 0
var num_hands = 0
var num_feet = 0
var num_missiles = 0
var num_heads = 0
var num_bodies = 0

var max_robot_health = 0

var ending = 0

enum endings {
	KILL_MONSTER,
	DEFEATED_IN_COMBAT,
	SELF_DESCTRUCT_KILL,
	SELF_DESCTRUCT_NO_KILL,
	OUT_OF_TIME
}

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func reset_data():
	grid_data = []
	missiles = 0
	scrap = 0
	
	num_arms = 0
	num_legs = 0
	num_hands = 0
	num_feet = 0
	num_missiles = 0
	num_bodies = 0
	num_heads = 0
	
	num_arms_full = 0
	num_legs_full = 0
	
	max_robot_health = 0
	
	ending = 0

func calculate_robot_health():
	max_robot_health = 25*num_heads + 10*num_arms + 13*num_hands + 45*num_bodies + 10*num_legs + 13*num_feet + 35*num_missiles

func print_grid_data():
	for i in grid_data:
		print(i)

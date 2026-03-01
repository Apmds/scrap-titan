class_name RobotBuild extends Node2D

@export_category("Grid size")
@export var rows : int = 0
@export var columns : int = 0

@onready var grid = $Grid
@onready var grab_sprite = $GrabSprite
@onready var head_button = $PieceButtons/Head

var gridPiece = preload("res://Scenes/build_grid_piece.tscn")

var head_texture = preload("res://Assets/RobotBuild/head.png")
var head_alternate_texture = preload("res://Assets/RobotBuild/head-alternate.png")
var arm_texture = preload("res://Assets/RobotBuild/arm.png")
var hand_texture = preload("res://Assets/RobotBuild/hand.png")
var body_texture = preload("res://Assets/RobotBuild/body.png")
var leg_texture = preload("res://Assets/RobotBuild/leg.png")
var feet_texture = preload("res://Assets/RobotBuild/foot.png")
var missile_texture = preload("res://Assets/RobotBuild/missile.png")


enum pieceNumbers {
	HEAD,
	ARM,
	HAND,
	BODY,
	LEG,
	FEET,
	MISSILE
}
var grabbed_piece_num = -1

var pieceConnections = [ # up, down, left, right
	[true, true, true, true],                      # head
	[false, false, true, true],                    # arm
	[false, false, true, false],                   # hand
	[true, true, true, true],                      # body
	[true, true, false, false],                    # leg
	[true, false, false, false],                   # feet
	[true, true, true, true],                      # missile
]

var body_stable = false

var piecePrices = [ # scrap, missiles
	[10, 0], # head
	[20, 0], # arm
	[25, 0], # hand
	[35, 0], # body
	[20, 0], # leg
	[25, 0], # feet
	[30, 1]  # missile
]

# Called when the node enters the scene tree for the first time.
func _ready():
	Global.scrap = 352
	
	Global.grid_data = []
	
	if Global.alternate_head:
		head_button.texture_normal = head_alternate_texture
		head_button.texture_pressed = head_alternate_texture
		head_button.texture_hover = head_alternate_texture
		head_button.texture_disabled = head_alternate_texture
		head_button.texture_focused = head_alternate_texture
		
	
	for i in range(rows):
		Global.grid_data.append([])
		
		for j in range(columns):
			var gridPieceInstance = gridPiece.instantiate()
			grid.add_child(gridPieceInstance)
			gridPieceInstance.position.x = j*32*gridPieceInstance.scale.x
			gridPieceInstance.position.y = i*32*gridPieceInstance.scale.y
			
			Global.grid_data[i].append(-1)
	
	#310 480-170
	grid.position.x = 480-(32*columns*2/2)
	grid.position.y = 540-(32*rows*2)
	
	update_piece_labels()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	#print("grabbed_piece_num: " + str(grabbed_piece_num))
	grab_sprite.global_position = get_global_mouse_position()

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if !event.is_pressed():
			var i = 0
			for piece in grid.get_children():
				if piece.selected:
					
					#print(str(i) + " " + str(piece.item))
					subtract_piece_price(grabbed_piece_num)
					if !Global.infinite_money:
						if Global.scrap < 0 or Global.missiles < 0:
							add_piece_price(grabbed_piece_num)
							$WrongSound.play()
							break
						
					
					piece.set_texture(grab_sprite.texture)
					add_piece_price(piece.item)
					
					var row = i/columns
					var col = i%columns
					piece.item = grabbed_piece_num
					piece.rotate_texture(0)
					Global.grid_data[row][col] = grabbed_piece_num
					grabbed_piece_num = -1
					
					break
				i += 1
			grab_sprite.texture = null
		else:
			var i = 0
			for piece in grid.get_children():
				if piece.selected:
					#print(str(i) + " " + str(piece.item))
					
					
					grab_sprite.texture = piece.get_texture()
					piece.set_texture(null)
					
					var row = i/columns
					var col = i%columns
					grabbed_piece_num = piece.item
					piece.item = -1
					piece.rotate_texture(0)
					Global.grid_data[row][col] = -1
					
					add_piece_price(grabbed_piece_num)
					
					break
				i += 1
				
		#Global.print_grid_data()
		#print()
		update_piece_labels()
		
		snap_rotation()
		check_stability()

func snap_rotation():
	var i = 0
	for piece in grid.get_children():
		if piece.item == -1:
			i += 1
			continue
		var row = get_row_col(i)[0]
		var col = get_row_col(i)[1]
		
		var has_item_up = false
		var item_up = -1
		var has_item_down = false
		var item_down = -1
		var has_item_left = false
		var item_left = -1
		var has_item_right = false
		var item_right = -1
		
		if row != 0:
			has_item_up = grid.get_children()[i-columns].item != -1
			item_up = grid.get_children()[i-columns].item
		if row != rows-1:
			has_item_down = grid.get_children()[i+columns].item != -1
			item_down = grid.get_children()[i+columns].item
		if col != 0:
			has_item_left = grid.get_children()[i-1].item != -1
			item_left = grid.get_children()[i-1].item
		if col != columns-1:
			has_item_right = grid.get_children()[i+1].item != -1
			item_right = grid.get_children()[i+1].item
		
		# Rotate pieces
		match piece.item:
			pieceNumbers.HEAD, pieceNumbers.BODY, pieceNumbers.MISSILE: # head, body, missile
				pass
			pieceNumbers.ARM: # arm
				if item_left == pieceNumbers.HAND:
					piece.rotate_texture(180)
				elif item_right == pieceNumbers.HAND:
					piece.rotate_texture(0)
				elif item_up == pieceNumbers.HAND:
					piece.rotate_texture(270)
				elif item_down == pieceNumbers.HAND:
					piece.rotate_texture(90)
				elif has_item_left:
					piece.rotate_texture(0)
				elif has_item_right:
					piece.rotate_texture(180)
				elif has_item_up:
					piece.rotate_texture(90)
				elif has_item_down:
					piece.rotate_texture(270)
			pieceNumbers.HAND: # hand
				if item_left == pieceNumbers.ARM:
					piece.rotate_texture(0)
				elif item_right == pieceNumbers.ARM:
					piece.rotate_texture(180)
				elif item_up == pieceNumbers.ARM:
					piece.rotate_texture(90)
				elif item_down == pieceNumbers.ARM:
					piece.rotate_texture(270)
				elif has_item_left:
					piece.rotate_texture(0)
				elif has_item_right:
					piece.rotate_texture(180)
				elif has_item_up:
					piece.rotate_texture(90)
				elif has_item_down:
					piece.rotate_texture(270)
			pieceNumbers.LEG: # leg
				if item_left == pieceNumbers.FEET:
					piece.rotate_texture(90)
				elif item_right == pieceNumbers.FEET:
					piece.rotate_texture(270)
				elif item_up == pieceNumbers.FEET:
					piece.rotate_texture(180)
				elif item_down == pieceNumbers.FEET:
					piece.rotate_texture(0)
				elif has_item_left:
					piece.rotate_texture(270)
				elif has_item_right:
					piece.rotate_texture(90)
				elif has_item_up:
					piece.rotate_texture(0)
				elif has_item_down:
					piece.rotate_texture(180)
			pieceNumbers.FEET: # feet
				if item_left == pieceNumbers.LEG:
					piece.rotate_texture(270)
				elif item_right == pieceNumbers.LEG:
					piece.rotate_texture(90)
				elif item_up == pieceNumbers.LEG:
					piece.rotate_texture(0)
				elif item_down == pieceNumbers.LEG:
					piece.rotate_texture(180)
				elif has_item_left:
					piece.rotate_texture(270)
				elif has_item_right:
					piece.rotate_texture(90)
				elif has_item_up:
					piece.rotate_texture(0)
				elif has_item_down:
					piece.rotate_texture(180)
		
		i += 1

func check_stability():
	body_stable = true
	Global.num_arms_full = 0
	Global.num_legs_full = 0
	
	# Connections loop
	var i = 0
	for piece in grid.get_children():
		if piece.item == -1:
			i += 1
			continue
		var row = get_row_col(i)[0]
		var col = get_row_col(i)[1]
		
		var has_item_up = false
		var item_up = -1
		var actual_item_up = null
		
		var has_item_down = false
		var item_down = -1
		var actual_item_down = null
		
		var has_item_left = false
		var item_left = -1
		var actual_item_left = null
		
		var has_item_right = false
		var item_right = -1
		var actual_item_right = null
		
		if row != 0:
			has_item_up = grid.get_children()[i-columns].item != -1
			item_up = grid.get_children()[i-columns].item
			actual_item_up = grid.get_children()[i-columns]
		if row != rows-1:
			has_item_down = grid.get_children()[i+columns].item != -1
			item_down = grid.get_children()[i+columns].item
			actual_item_down = grid.get_children()[i+columns]
		if col != 0:
			has_item_left = grid.get_children()[i-1].item != -1
			item_left = grid.get_children()[i-1].item
			actual_item_left = grid.get_children()[i-1]
		if col != columns-1:
			has_item_right = grid.get_children()[i+1].item != -1
			item_right = grid.get_children()[i+1].item
			actual_item_right = grid.get_children()[i+1]
		
		# Get connections an number of full limbs
		piece.connected_left = false
		piece.connected_right = false
		piece.connected_up = false
		piece.connected_down = false
		match piece.item:
			pieceNumbers.ARM:
				if item_up == pieceNumbers.HAND or item_down == pieceNumbers.HAND or item_left == pieceNumbers.HAND or item_right == pieceNumbers.HAND:
					Global.num_arms_full += 1
					
				match piece.get_texture_rotation():
					0.0, 180.0:
						piece.connected_left = has_item_left
						piece.connected_right = has_item_right
					90.0, 270.0:
						piece.connected_up = has_item_up
						piece.connected_down = has_item_down
			pieceNumbers.HAND:
				match piece.get_texture_rotation():
					0.0:
						piece.connected_left = has_item_left
					90.0:
						piece.connected_up = has_item_up
					180.0:
						piece.connected_right = has_item_right
					270.0:
						piece.connected_down = has_item_down
			pieceNumbers.LEG:
				if item_up == pieceNumbers.FEET or item_down == pieceNumbers.FEET or item_left == pieceNumbers.FEET or item_right == pieceNumbers.FEET:
					Global.num_legs_full += 1
					
				
				match piece.get_texture_rotation():
					0.0, 180.0:
						piece.connected_up = has_item_up
						piece.connected_down = has_item_down
					90.0, 270.0:
						piece.connected_left = has_item_left
						piece.connected_right = has_item_right
			pieceNumbers.FEET:
				match piece.get_texture_rotation():
					0.0:
						piece.connected_up = has_item_up
					90.0:
						piece.connected_right = has_item_right
					180.0:
						piece.connected_down = has_item_down
					270.0:
						piece.connected_left = has_item_left
		
		var full_side_pieces = [pieceNumbers.HEAD, pieceNumbers.BODY, pieceNumbers.MISSILE]
		match piece.item:
			pieceNumbers.HEAD, pieceNumbers.BODY, pieceNumbers.MISSILE: # head, body, missile
				if row != 0:
					piece.connected_up = actual_item_up.connected_down or item_up in full_side_pieces
				if row != rows-1:
					piece.connected_down = actual_item_down.connected_up or item_down in full_side_pieces
				if col != 0:
					piece.connected_left = actual_item_left.connected_right or item_left in full_side_pieces
				if col != columns-1:
					piece.connected_right = actual_item_right.connected_left or item_right in full_side_pieces
					#print(i, " ", actual_item_right.connected_left)
		i += 1
		
	# Stability loop
	i = 0
	var has_head = false
	for piece in grid.get_children():
		if piece.item == -1:
			i += 1
			continue
		if piece.item == 0:
			has_head = true
		
		var row = get_row_col(i)[0]
		var col = get_row_col(i)[1]
		
		var has_item_up = false
		var item_up = -1
		var has_item_down = false
		var item_down = -1
		var has_item_left = false
		var item_left = -1
		var has_item_right = false
		var item_right = -1
		
		if row != 0:
			has_item_up = grid.get_children()[i-columns].item != -1
			item_up = grid.get_children()[i-columns].item
		if row != rows-1:
			has_item_down = grid.get_children()[i+columns].item != -1
			item_down = grid.get_children()[i+columns].item
		if col != 0:
			has_item_left = grid.get_children()[i-1].item != -1
			item_left = grid.get_children()[i-1].item
		if col != columns-1:
			has_item_right = grid.get_children()[i+1].item != -1
			item_right = grid.get_children()[i+1].item
		
		body_stable = piece.connected_up or piece.connected_down or piece.connected_left or piece.connected_right
		#body_stable = has_item_up or has_item_down or has_item_left or has_item_right
		
		if !body_stable:
			break
		i += 1
		
	body_stable = body_stable and has_head

func get_row_col(num):
	return [num/columns, num%columns]

func update_piece_labels():
	$Background/PieceAmounts/ScrapLabel.text = "X " + str(Global.scrap)
	$Background/PieceAmounts/MissilesLabel.text = "X " + str(Global.missiles)

func subtract_piece_price(piece : pieceNumbers):
	if piece == -1:
		return
	Global.scrap -= piecePrices[piece][0]
	Global.missiles -= piecePrices[piece][1]
	update_piece_labels()

func add_piece_price(piece : pieceNumbers):
	if piece == -1:
		return
	Global.scrap += piecePrices[piece][0]
	Global.missiles += piecePrices[piece][1]
	update_piece_labels()

func _on_head_down():
	if Global.alternate_head:
		grab_sprite.texture = head_alternate_texture
	else:
		grab_sprite.texture = head_texture
	
	grabbed_piece_num = pieceNumbers.HEAD

func _on_arm_down():
	grab_sprite.texture = arm_texture
	
	grabbed_piece_num = pieceNumbers.ARM

func _on_hand_down():
	grab_sprite.texture = hand_texture
	
	grabbed_piece_num = pieceNumbers.HAND

func _on_body_down():
	grab_sprite.texture = body_texture
	
	grabbed_piece_num = pieceNumbers.BODY

func _on_leg_down():
	grab_sprite.texture = leg_texture
	
	grabbed_piece_num = pieceNumbers.LEG

func _on_feet_down():
	grab_sprite.texture = feet_texture
	
	grabbed_piece_num = pieceNumbers.FEET

func _on_missile_down():
	grab_sprite.texture = missile_texture
	
	grabbed_piece_num = pieceNumbers.MISSILE


func _on_piece_buttons_mouse_exited():
	$ExplanationPanel.visible = false


func _on_head_button_mouse_entered():
	$ExplanationPanel.visible = true
	
	$ExplanationPanel/PieceName.text = "Head"
	$ExplanationPanel/Explanation.text = "Most important part of the robot, as it needs at least one."
	
	$ExplanationPanel/PiecePrices/ScrapLabel.text = "X " + str(piecePrices[pieceNumbers.HEAD][0])
	$ExplanationPanel/PiecePrices/MissilesLabel.text = "X " + str(piecePrices[pieceNumbers.HEAD][1])


func _on_arm_button_mouse_entered():
	$ExplanationPanel.visible = true
	
	$ExplanationPanel/PieceName.text = "Arm"
	$ExplanationPanel/Explanation.text = "An arm without a hand. Can make do, but attaching a hand to it helps."
	
	$ExplanationPanel/PiecePrices/ScrapLabel.text = "X " + str(piecePrices[pieceNumbers.ARM][0])
	$ExplanationPanel/PiecePrices/MissilesLabel.text = "X " + str(piecePrices[pieceNumbers.ARM][1])


func _on_hand_button_mouse_entered():
	$ExplanationPanel.visible = true
	
	$ExplanationPanel/PieceName.text = "Hand"
	$ExplanationPanel/Explanation.text = "A claw-shaped piece that can work on it's own or make a fully-fledged arm."
	
	$ExplanationPanel/PiecePrices/ScrapLabel.text = "X " + str(piecePrices[pieceNumbers.HAND][0])
	$ExplanationPanel/PiecePrices/MissilesLabel.text = "X " + str(piecePrices[pieceNumbers.HAND][1])


func _on_body_button_mouse_entered():
	$ExplanationPanel.visible = true
	
	$ExplanationPanel/PieceName.text = "Body"
	$ExplanationPanel/Explanation.text = "A strong but costly piece that is the core of the robot's health."
	
	$ExplanationPanel/PiecePrices/ScrapLabel.text = "X " + str(piecePrices[pieceNumbers.BODY][0])
	$ExplanationPanel/PiecePrices/MissilesLabel.text = "X " + str(piecePrices[pieceNumbers.BODY][1])


func _on_leg_button_mouse_entered():
	$ExplanationPanel.visible = true
	
	$ExplanationPanel/PieceName.text = "Leg"
	$ExplanationPanel/Explanation.text = "A stub leg that can put in some work, but who works best when paired with a foot."
	
	$ExplanationPanel/PiecePrices/ScrapLabel.text = "X " + str(piecePrices[pieceNumbers.LEG][0])
	$ExplanationPanel/PiecePrices/MissilesLabel.text = "X " + str(piecePrices[pieceNumbers.LEG][1])


func _on_feet_button_mouse_entered():
	$ExplanationPanel.visible = true
	
	$ExplanationPanel/PieceName.text = "Foot"
	$ExplanationPanel/Explanation.text = "A foot perfect for kicking. Attaching it to a leg makes for a very strong combination."
	
	$ExplanationPanel/PiecePrices/ScrapLabel.text = "X " + str(piecePrices[pieceNumbers.FEET][0])
	$ExplanationPanel/PiecePrices/MissilesLabel.text = "X " + str(piecePrices[pieceNumbers.FEET][1])


func _on_missile_button_mouse_entered():
	$ExplanationPanel.visible = true
	
	$ExplanationPanel/PieceName.text = "Missile"
	$ExplanationPanel/Explanation.text = "A small sacrifice in health compared to a normal body part is made for by having a one-time super strong missile attack."
	
	$ExplanationPanel/PiecePrices/ScrapLabel.text = "X " + str(piecePrices[pieceNumbers.MISSILE][0])
	$ExplanationPanel/PiecePrices/MissilesLabel.text = "X " + str(piecePrices[pieceNumbers.MISSILE][1])

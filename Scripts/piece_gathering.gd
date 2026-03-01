extends Node2D

var pieceScene = preload("res://Scenes/piece.tscn")

var RNG = RandomNumberGenerator.new()
var clock_time = 120

# Called when the node enters the scene tree for the first time.
func _ready():
	RNG.randomize()
	
	# Spawn scrap
	var cells_to_spawn_pieces = $TileMap.get_used_cells(0)
	for cell : Vector2i in cells_to_spawn_pieces:
		if RNG.randi_range(1, 100) < 30:
			var instance = pieceScene.instantiate()
			instance.type = Piece.pieceType.SCRAP
			instance.position = cell * 16 + Vector2i(8, 8) + Vector2i(RNG.randi_range(-2, 2), RNG.randi_range(-2, 2))
			instance.rotation_degrees = randi_range(0, 359)
			
			$Pieces.add_child(instance)
			instance.grabbed.connect(_on_piece_grabbed)
	
	# Spawn missiles
	var missiles_to_spawn = 0
	var missile_chance_num = RNG.randi_range(1, 100)
	if missile_chance_num > 50 and missile_chance_num < 80:
		missiles_to_spawn = 1
	elif missiles_to_spawn < 95:
		missiles_to_spawn = 2
	else:
		missiles_to_spawn = 3
	
	for i in range(missiles_to_spawn):
		var instance = pieceScene.instantiate()
		instance.type = Piece.pieceType.MISSILE
		instance.position = cells_to_spawn_pieces[RNG.randi_range(0, len(cells_to_spawn_pieces))] * 16 + Vector2i(8, 8) + Vector2i(RNG.randi_range(-2, 2), RNG.randi_range(-2, 2))
		instance.rotation_degrees = randi_range(0, 359)
		
		$Pieces.add_child(instance)
		instance.grabbed.connect(_on_piece_grabbed)
		
		
	update_piece_labels()
	
	$Timer.wait_time = clock_time
	$Timer.start()

func _process(delta):
	var mins = int($Timer.time_left)/60
	mins = "0" + str(mins) if mins < 10 else str(mins)
	
	var secs = int($Timer.time_left)%60
	secs = "0" + str(secs) if secs < 10 else str(secs)
	
	var msecs = int(($Timer.time_left - int($Timer.time_left))*100)
	if msecs == 0:
		$SoundEffects/ClockTick.play()
	msecs = "0" + str(msecs) if msecs < 10 else str(msecs)
	
	
	$HUD/Stopwatch/TimeLabel.text = mins + ":" + secs + ":" + msecs
	

func update_piece_labels():
	$HUD/PieceAmounts/ScrapLabel.text = "X " + str(Global.scrap)
	$HUD/PieceAmounts/MissilesLabel.text = "X " + str(Global.missiles)
	
	$HUD/RobotBuild.update_piece_labels()

func _on_piece_grabbed(piece : Piece):
	match piece.type:
		Piece.pieceType.SCRAP:
			Global.scrap += 1
		Piece.pieceType.MISSILE:
			Global.missiles += 1
	
	update_piece_labels()
	$SoundEffects/GrabItem.play()
	
	piece.queue_free()


func _on_build_button_pressed():
	$HUD/RobotBuild.visible = true
	$HUD/Stopwatch.position = Vector2(44, 125)


func _on_close_build_button_pressed():
	$HUD/RobotBuild.visible = false
	$HUD/Stopwatch.position = Vector2(55, 34)
	
	update_piece_labels()


func _on_timer_timeout():
	$Timer.stop()
	$SoundEffects/WatchStop.play()
	var tween_fade = get_tree().create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_fade.tween_property($HUD/FadeBlack, "modulate", Color.BLACK, 3.5)
	
	var tween_timer_pos = get_tree().create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_timer_pos.tween_property($HUD/Stopwatch, "position", Vector2(336, 126), 3).set_ease(Tween.EASE_IN_OUT)
	
	var tween_timer_scale = get_tree().create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_timer_scale.tween_property($HUD/Stopwatch, "scale", Vector2(2, 2), 3).set_ease(Tween.EASE_IN_OUT)
	
	
	$HUD/FadeBlack.visible = true
	
	get_tree().paused = true


func _on_start_fight_button_pressed():
	if $HUD/RobotBuild.body_stable:
		calculate_body_part_nums()
		
		get_tree().change_scene_to_file("res://Scenes/robot_fight.tscn")
	else:
		$SoundEffects/Wrong.play()


func _on_clock_audio_finished():
	calculate_body_part_nums()
	await get_tree().create_timer(1).timeout
	get_tree().paused = false
	
	$HUD/RobotBuild.check_stability()
	if $HUD/RobotBuild.body_stable:
		get_tree().change_scene_to_file("res://Scenes/robot_fight.tscn")
	else:
		Global.ending = Global.endings.OUT_OF_TIME
		get_tree().change_scene_to_file("res://Scenes/end_scene.tscn")

func calculate_body_part_nums():
	var row = -1
	for i in Global.grid_data:
		row += 1
		var col = -1
		for j in i:
			col += 1
			match j:
				RobotBuild.pieceNumbers.HEAD:
					Global.num_heads += 1
				RobotBuild.pieceNumbers.ARM:
					Global.num_arms += 1
				RobotBuild.pieceNumbers.HAND:
					Global.num_hands += 1
				RobotBuild.pieceNumbers.BODY:
					Global.num_bodies += 1
				RobotBuild.pieceNumbers.LEG:
					Global.num_legs += 1
				RobotBuild.pieceNumbers.FEET:
					Global.num_feet += 1
				RobotBuild.pieceNumbers.MISSILE:
					Global.num_missiles += 1

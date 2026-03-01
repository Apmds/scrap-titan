extends Node2D

const HEALTH_BAR_MAX_WIDTH = 140
const HEAL_COST = 20
const HEAL_AMOUNT = 50
const MONSTER_DAMAGE = 40

var head_texture = preload("res://Assets/RobotBuild/head.png")
var head_alternate_texture = preload("res://Assets/RobotBuild/head-alternate.png")
var arm_texture = preload("res://Assets/RobotBuild/arm.png")
var hand_texture = preload("res://Assets/RobotBuild/hand.png")
var body_texture = preload("res://Assets/RobotBuild/body.png")
var leg_texture = preload("res://Assets/RobotBuild/leg.png")
var feet_texture = preload("res://Assets/RobotBuild/foot.png")
var missile_texture = preload("res://Assets/RobotBuild/missile.png")
var missile_empty_texture = preload("res://Assets/RobotBuild/missile_empty.png")

var columns = 0
var rows = len(Global.grid_data)


var robot_health = 1
var max_monster_health = 400
var monster_health = max_monster_health
var fight_started = false
var available_attacks = []
var attack_menu_page = 0
var monster_turn = false

enum attacks {
	HEADBUTT,
	ARM_POKE,
	PINCH,
	LEG_POKE,
	TEEP,
	MISSILE,
	PUNCH,
	KICK,
	HUG
}
var attack_names = [
	"Headbutt",
	"Arm poke",
	"Puny punch",
	"Leg poke",
	"Teep",
	"Missile",
	"Mega punch",
	"Kick",
	"Big hug"
]
var attack_damages = [
	10,
	15,
	13,
	11,
	14,
	100,
	35,
	40,
	70
]

# Called when the node enters the scene tree for the first time.
func _ready():
	if Global.grid_data != []:
		columns = len(Global.grid_data[0])
	
	Global.calculate_robot_health()
	if Global.max_robot_health == 0:
		Global.max_robot_health = 1
	robot_health = Global.max_robot_health
	
	$ExplanationPanel/HealExtras/YouHaveLabel.text = "You have: " + str(Global.scrap)
	$ActionButtons/FightButton.disabled = true
	$ActionButtons/HealButton.disabled = true
	$ActionButtons/SelfDestructButton.disabled = true
	
	$RobotHpBar/BarColor.visible = false
	$MonsterHpBar/BarColor.visible = false
	$Robot.visible = false
	$Monster.visible = false
	
	var row = -1
	for i in Global.grid_data:
		row += 1
		var col = -1
		for j in i:
			col += 1
			var sprite = Sprite2D.new()
			sprite.set_meta("item", j)
			$Robot.add_child(sprite)
			sprite.position.x = col*32
			sprite.position.y = row*32
			
			
			match j:
				RobotBuild.pieceNumbers.HEAD:
					if Global.alternate_head:
						sprite.texture = head_alternate_texture
					else:
						sprite.texture = head_texture
				RobotBuild.pieceNumbers.ARM:
					sprite.texture = arm_texture
				RobotBuild.pieceNumbers.HAND:
					sprite.texture = hand_texture
				RobotBuild.pieceNumbers.BODY:
					sprite.texture = body_texture
				RobotBuild.pieceNumbers.LEG:
					sprite.texture = leg_texture
				RobotBuild.pieceNumbers.FEET:
					sprite.texture = feet_texture
				RobotBuild.pieceNumbers.MISSILE:
					sprite.texture = missile_texture
	
	snap_rotation()
	
	await get_tree().create_timer(2).timeout
	$AnimationPlayer.play("start")
	
	await get_tree().create_timer(0.1).timeout
	$RobotHpBar/BarColor.visible = true
	$MonsterHpBar/BarColor.visible = true
	$Monster.visible = true
	$Robot.visible = true
	
	# Set attacks
	if Global.num_heads > 0:
		available_attacks.append(attacks.HEADBUTT)
	if Global.num_arms > 0:
		available_attacks.append(attacks.ARM_POKE)
	if Global.num_hands > 0:
		available_attacks.append(attacks.PINCH)
	if Global.num_legs > 0:
		available_attacks.append(attacks.LEG_POKE)
	if Global.num_feet > 0:
		available_attacks.append(attacks.TEEP)
	if Global.num_missiles > 0:
		available_attacks.append(attacks.MISSILE)
	if Global.num_arms_full > 0:
		available_attacks.append(attacks.PUNCH)
	if Global.num_legs_full > 0:
		available_attacks.append(attacks.KICK)
	if Global.num_arms_full > 1:
		available_attacks.append(attacks.HUG)
		
		

func get_row_col(num):
	return [num/columns, num%columns]

func snap_rotation():
	var i = 0
	for piece in $Robot.get_children():
		if piece.get_meta("item") == -1:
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
			has_item_up = $Robot.get_children()[i-columns].get_meta("item") != -1
			item_up = $Robot.get_children()[i-columns].get_meta("item")
		if row != rows-1:
			has_item_down = $Robot.get_children()[i+columns].get_meta("item") != -1
			item_down = $Robot.get_children()[i+columns].get_meta("item")
		if col != 0:
			has_item_left = $Robot.get_children()[i-1].get_meta("item") != -1
			item_left = $Robot.get_children()[i-1].get_meta("item")
		if col != columns-1:
			has_item_right = $Robot.get_children()[i+1].get_meta("item") != -1
			item_right = $Robot.get_children()[i+1].get_meta("item")
		
		# Rotate pieces
		match piece.get_meta("item"):
			RobotBuild.pieceNumbers.HEAD, RobotBuild.pieceNumbers.BODY, RobotBuild.pieceNumbers.MISSILE: # head, body, missile
				pass
			RobotBuild.pieceNumbers.ARM: # arm
				if item_left == RobotBuild.pieceNumbers.HAND:
					piece.rotation_degrees = 180
				elif item_right == RobotBuild.pieceNumbers.HAND:
					piece.rotation_degrees = 0
				elif item_up == RobotBuild.pieceNumbers.HAND:
					piece.rotation_degrees = 270
				elif item_down == RobotBuild.pieceNumbers.HAND:
					piece.rotation_degrees = 90
				elif has_item_left:
					piece.rotation_degrees = 0
				elif has_item_right:
					piece.rotation_degrees = 180
				elif has_item_up:
					piece.rotation_degrees = 90
				elif has_item_down:
					piece.rotation_degrees = 270
			RobotBuild.pieceNumbers.HAND: # hand
				if item_left == RobotBuild.pieceNumbers.ARM:
					piece.rotation_degrees = 0
				elif item_right == RobotBuild.pieceNumbers.ARM:
					piece.rotation_degrees = 180
				elif item_up == RobotBuild.pieceNumbers.ARM:
					piece.rotation_degrees = 90
				elif item_down == RobotBuild.pieceNumbers.ARM:
					piece.rotation_degrees = 270
				elif has_item_left:
					piece.rotation_degrees = 0
				elif has_item_right:
					piece.rotation_degrees = 180
				elif has_item_up:
					piece.rotation_degrees = 90
				elif has_item_down:
					piece.rotation_degrees = 270
			RobotBuild.pieceNumbers.LEG: # leg
				if item_left == RobotBuild.pieceNumbers.FEET:
					piece.rotation_degrees = 90
				elif item_right == RobotBuild.pieceNumbers.FEET:
					piece.rotation_degrees = 270
				elif item_up == RobotBuild.pieceNumbers.FEET:
					piece.rotation_degrees = 180
				elif item_down == RobotBuild.pieceNumbers.FEET:
					piece.rotation_degrees = 0
				elif has_item_left:
					piece.rotation_degrees = 270
				elif has_item_right:
					piece.rotation_degrees = 90
				elif has_item_up:
					piece.rotation_degrees = 0
				elif has_item_down:
					piece.rotation_degrees = 180
			RobotBuild.pieceNumbers.FEET: # feet
				if item_left == RobotBuild.pieceNumbers.LEG:
					piece.rotation_degrees = 270
				elif item_right == RobotBuild.pieceNumbers.LEG:
					piece.rotation_degrees = 90
				elif item_up == RobotBuild.pieceNumbers.LEG:
					piece.rotation_degrees = 0
				elif item_down == RobotBuild.pieceNumbers.LEG:
					piece.rotation_degrees = 180
				elif has_item_left:
					piece.rotation_degrees = 270
				elif has_item_right:
					piece.rotation_degrees = 90
				elif has_item_up:
					piece.rotation_degrees = 0
				elif has_item_down:
					piece.rotation_degrees = 180
		
		i += 1

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	#if Input.is_action_just_pressed("ui_cancel"):
	#	get_tree().reload_current_scene()
	$AttackSelect/Attacks/TopLeft.disabled = monster_turn
	$AttackSelect/Attacks/TopRight.disabled = monster_turn
	$AttackSelect/Attacks/BottomLeft.disabled = monster_turn
	$AttackSelect/Attacks/BottomRight.disabled = monster_turn
	set_attack_page_buttons()

func set_monster_turn(val):
	monster_turn = val
	$AttackSelect/Attacks/TopLeft.disabled = monster_turn
	$AttackSelect/Attacks/TopRight.disabled = monster_turn
	$AttackSelect/Attacks/BottomLeft.disabled = monster_turn
	$AttackSelect/Attacks/BottomRight.disabled = monster_turn
	
	set_attack_page_buttons()
	if monster_turn:
		attack_robot()
	

func update_heal_bars():
	$RobotHpBar/BarColor.size.x = HEALTH_BAR_MAX_WIDTH * (float(robot_health)/float(Global.max_robot_health))
	$MonsterHpBar/BarColor.size.x = HEALTH_BAR_MAX_WIDTH * (float(monster_health)/float(max_monster_health))

func damage_robot(amount):
	if robot_health == 0:
		return
	robot_health -= amount
	if robot_health > Global.max_robot_health:
		robot_health = Global.max_robot_health
	elif robot_health < 0:
		robot_health = 0
		update_heal_bars()
		
		
		Global.ending = Global.endings.DEFEATED_IN_COMBAT
		$AnimationPlayer.pause()
		await get_tree().create_timer(1).timeout
		$AnimationPlayer.play("fade_out")
		await $AnimationPlayer.animation_finished
		get_tree().change_scene_to_file("res://Scenes/end_scene.tscn")
	update_heal_bars()

func damage_monster(amount):
	if monster_health == 0:
		return
	monster_health -= amount
	if monster_health > max_monster_health:
		monster_health = max_monster_health
	elif monster_health < 0:
		monster_health = 0
		update_heal_bars()
		
		Global.ending = Global.endings.KILL_MONSTER
		$AnimationPlayer.pause()
		await get_tree().create_timer(1).timeout
		$AnimationPlayer.play("fade_out")
		await $AnimationPlayer.animation_finished
		get_tree().change_scene_to_file("res://Scenes/end_scene.tscn")
	update_heal_bars()

func _on_heal_button_mouse_entered():
	if fight_started:
		$ExplanationPanel/Explanation.text = "Heals the robot in exchange for extra scrap"
		$ExplanationPanel/HealExtras.visible = true
		$ExplanationPanel.visible = true

func _on_self_destruct_button_mouse_entered():
	if fight_started:
		$ExplanationPanel/Explanation.text = "Destroys the robot in a massive blast, dealing a great deal of damage. Does it defeat the monster? I don't know..."
		$ExplanationPanel.visible = true

func _on_heal_button_mouse_exited():
	if fight_started:
		$ExplanationPanel/HealExtras.visible = false
		$ExplanationPanel.visible = false


func _on_self_destruct_button_mouse_exited():
	if fight_started:
		$ExplanationPanel.visible = false


func _on_heal_button_pressed():
	if Global.scrap - HEAL_COST < 0 and not Global.infinite_money:
		$WrongSound.play()
		return
	
	Global.scrap -= HEAL_COST
	$ExplanationPanel/HealExtras/YouHaveLabel.text = "You have: " + str(Global.scrap)
	
	damage_robot(-HEAL_AMOUNT)
	
	await get_tree().create_timer(0.5).timeout
	set_monster_turn(true)

func _on_animation_player_animation_finished(anim_name):
	if anim_name == "start":
		fight_started = true
		
		$ActionButtons/FightButton.disabled = false
		$ActionButtons/HealButton.disabled = false
		$ActionButtons/SelfDestructButton.disabled = false

func set_attack_page_buttons():
	$AttackSelect/Attacks/TopLeft.disabled = not attack_menu_page * 4 < len(available_attacks)
	if not $AttackSelect/Attacks/TopLeft.disabled:
		$AttackSelect/Attacks/TopLeft.text = attack_names[available_attacks[attack_menu_page * 4]]
		$AttackSelect/Attacks/TopLeft.set_meta("attack", available_attacks[attack_menu_page * 4])
	else:
		$AttackSelect/Attacks/TopLeft.text = ""
		
	
	$AttackSelect/Attacks/TopRight.disabled = not attack_menu_page * 4 + 1 < len(available_attacks)
	if not $AttackSelect/Attacks/TopRight.disabled:
		$AttackSelect/Attacks/TopRight.text = attack_names[available_attacks[attack_menu_page * 4 + 1]]
		$AttackSelect/Attacks/TopRight.set_meta("attack", available_attacks[attack_menu_page * 4 + 1])
	else:
		$AttackSelect/Attacks/TopRight.text = ""
	
	$AttackSelect/Attacks/BottomLeft.disabled = not attack_menu_page * 4 + 2 < len(available_attacks) 
	if not $AttackSelect/Attacks/BottomLeft.disabled:
		$AttackSelect/Attacks/BottomLeft.text = attack_names[available_attacks[attack_menu_page * 4 + 2]]
		$AttackSelect/Attacks/BottomLeft.set_meta("attack", available_attacks[attack_menu_page * 4 + 2])
	else:
		$AttackSelect/Attacks/BottomLeft.text = ""
	
	$AttackSelect/Attacks/BottomRight.disabled = not attack_menu_page * 4 + 3 < len(available_attacks)
	if not $AttackSelect/Attacks/BottomRight.disabled:
		$AttackSelect/Attacks/BottomRight.text = attack_names[available_attacks[attack_menu_page * 4 + 3]]
		$AttackSelect/Attacks/BottomRight.set_meta("attack", available_attacks[attack_menu_page * 4 + 3])
	else:
		$AttackSelect/Attacks/BottomRight.text = ""
		
	
	$AttackSelect/Buttons/PageLeft.disabled = attack_menu_page <= 0
	$AttackSelect/Buttons/PageRight.disabled = attack_menu_page >= 2


func _on_fight_button_pressed():
	$AttackSelect.visible = true
	attack_menu_page = 0
	set_attack_page_buttons()


func _on_attack_menu_back_button_pressed():
	$AttackSelect.visible = false


func _on_attack_menu_page_left_pressed():
	if attack_menu_page > 0:
		attack_menu_page -= 1
	
	set_attack_page_buttons()


func _on_attack_menu_page_right_pressed():
	if attack_menu_page < 2:
		attack_menu_page += 1
	
	set_attack_page_buttons()

func attack_monster(attack):
	$AttackSelect/Attacks/TopLeft.disabled = true
	$AttackSelect/Attacks/TopRight.disabled = true
	$AttackSelect/Attacks/BottomLeft.disabled = true
	$AttackSelect/Attacks/BottomRight.disabled = true
	$CurrentAttackPanel/Label.text = "Robot attacked with " + attack_names[attack] + "!"
	$Robot.z_index += 1
	$CurrentAttackPanel.visible = true
	
	var tween = get_tree().create_tween()
	if attack == attacks.MISSILE:
		tween.kill()
		await get_tree().create_timer(0.6).timeout
		for sprite in $Robot.get_children():
			if sprite.get_meta("item", -1) == RobotBuild.pieceNumbers.MISSILE and sprite.texture == missile_texture:
				sprite.texture = missile_empty_texture
				$MissileAttackSprite.global_position = sprite.global_position
				$MissileAttackSprite.visible = true
				break
	elif attack == attacks.PUNCH:
		tween.kill()
	elif attack == attacks.HUG:
		tween.tween_property($Robot, "position", Vector2(240, 55), 1).set_ease(Tween.EASE_IN_OUT)
		await tween.finished
	else:
		tween.tween_property($Robot, "position", Vector2(160, 55), 1).set_ease(Tween.EASE_IN_OUT)
		await tween.finished
	
	match attack:
		attacks.HEADBUTT:
			$AnimationPlayer.play("attack_headbutt")
			await get_tree().create_timer(0.8).timeout
			$Punch1.play()
			damage_monster(attack_damages[attack])
			await $AnimationPlayer.animation_finished
			$AnimationPlayer.play("attack_headbutt_recover")
			await $AnimationPlayer.animation_finished
			
		attacks.ARM_POKE:
			for i in range(2):
				$AnimationPlayer.play("attack_poke")
				await $AnimationPlayer.animation_finished
				
				$Punch3.play()
				damage_monster(attack_damages[attack]/2)
				
				$AnimationPlayer.play("attack_poke_recover")
				await $AnimationPlayer.animation_finished
			
		attacks.PINCH:
			$AnimationPlayer.play("attack_pinch")
			await $AnimationPlayer.animation_finished
			
			$Punch2.play()
			damage_monster(attack_damages[attack])
			$AnimationPlayer.play("attack_pinch_recover")
			await $AnimationPlayer.animation_finished
			
		attacks.LEG_POKE:
			$AnimationPlayer.play("attack_leg_poke")
			await $AnimationPlayer.animation_finished
			
			$Punch1.play()
			damage_monster(attack_damages[attack])
			$AnimationPlayer.play("attack_leg_poke_recover")
			await $AnimationPlayer.animation_finished
			
		attacks.TEEP:
			$AnimationPlayer.play("attack_teep")
			await $AnimationPlayer.animation_finished
			
			$Punch3.play()
			damage_monster(attack_damages[attack])
			$AnimationPlayer.play("attack_teep_recover")
			await $AnimationPlayer.animation_finished
			
		attacks.MISSILE:
			tween = get_tree().create_tween()
			tween.tween_property($MissileAttackSprite, "position", $Monster.position, 2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
			await tween.finished

			damage_monster(attack_damages[attack])
			$MissileExplosion.play()
			$Monster/Explosion.visible = true
			$Monster/Explosion.play("default")
			$MissileAttackSprite.visible = false
		attacks.PUNCH:
			$AnimationPlayer.play("attack_punch")
			await $AnimationPlayer.animation_finished
			damage_monster(attack_damages[attack])
			$Punch2.play()
		attacks.KICK:
			$AnimationPlayer.play("attack_kick")
			await get_tree().create_timer(0.8).timeout
			$Punch2.play()
			damage_monster(attack_damages[attack])
			await $AnimationPlayer.animation_finished
		attacks.HUG:
			await get_tree().create_timer(1).timeout
			damage_monster(attack_damages[attack])
			$BoneBreak.play()
			await get_tree().create_timer(0.3).timeout
		
	
	tween = get_tree().create_tween()
	tween.tween_property($Robot, "position", Vector2(29, 55), 1).set_ease(Tween.EASE_IN_OUT)
	
	$Robot.z_index -= 1
	$CurrentAttackPanel.visible = false
	
	await tween.finished
	set_monster_turn(true)

func attack_robot():
	$CurrentAttackPanel/Label.text = "Monster attacked!"
	$Monster.z_index += 1
	$CurrentAttackPanel.visible = true
	
	var tween = get_tree().create_tween()
	tween.tween_property($Monster, "position", Vector2(264, 116), 1).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	
	$AnimationPlayer.play("monster_slash")
	await get_tree().create_timer(0.7).timeout
	damage_robot(MONSTER_DAMAGE/2)
	$Slash.play()
	await get_tree().create_timer(0.5).timeout
	damage_robot(MONSTER_DAMAGE/2)
	await $AnimationPlayer.animation_finished
	
	tween = get_tree().create_tween()
	tween.tween_property($Monster, "position", Vector2(364, 116), 1).set_ease(Tween.EASE_IN_OUT)
	
	$Monster.z_index -= 1
	$CurrentAttackPanel.visible = false
	
	await tween.finished
	set_monster_turn(false)

func _on_attack_button_top_left_pressed():
	if $AttackSelect/Attacks/TopLeft.get_meta("attack", 0) == attacks.MISSILE:
		Global.num_missiles -= 1
		if Global.num_missiles < 0:
			Global.num_missiles = 0
			$WrongSound.play()
			return
	attack_monster($AttackSelect/Attacks/TopLeft.get_meta("attack", 0))


func _on_attack_button_top_right_pressed():
	if $AttackSelect/Attacks/TopRight.get_meta("attack", 0) == attacks.MISSILE:
		Global.num_missiles -= 1
		if Global.num_missiles < 0:
			Global.num_missiles = 0
			$WrongSound.play()
			return
	attack_monster($AttackSelect/Attacks/TopRight.get_meta("attack", 0))


func _on_attack_button_bottom_left_pressed():
	if $AttackSelect/Attacks/BottomLeft.get_meta("attack", 0) == attacks.MISSILE:
		Global.num_missiles -= 1
		if Global.num_missiles < 0:
			Global.num_missiles = 0
			$WrongSound.play()
			return
	attack_monster($AttackSelect/Attacks/BottomLeft.get_meta("attack", 0))


func _on_attack_button_bottom_right_pressed():
	if $AttackSelect/Attacks/BottomRight.get_meta("attack", 0) == attacks.MISSILE:
		Global.num_missiles -= 1
		if Global.num_missiles < 0:
			Global.num_missiles = 0
			$WrongSound.play()
			return
	attack_monster($AttackSelect/Attacks/BottomRight.get_meta("attack", 0))


func _on_explosion_animation_finished():
	$Monster/Explosion.visible = false


func _on_self_destruct_button_pressed():
	$SelfDestructExplosionSound.play()
	for i in range(23):
		for sprite in $Robot.get_children():
			var vector = Vector2(randf_range(-5, 5), randf_range(-5, 5))
			var tween = get_tree().create_tween()
			tween.tween_property(sprite, "position", sprite.position + vector, 0.1).set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(sprite, "position", sprite.position - vector, 0.1).set_ease(Tween.EASE_IN_OUT)
		await get_tree().create_timer(0.2).timeout
	
	$SelfDestructExplosion.visible = true
	
	robot_health = 0
	if float(monster_health)/float(max_monster_health) <= .33:
		monster_health = 0
	else:
		var total_pieces = Global.num_legs + Global.num_arms + Global.num_bodies + Global.num_heads + Global.num_hands + Global.num_missiles + Global.num_feet
		damage_monster(total_pieces * 0.05 * float(max_monster_health))
	
	update_heal_bars()


func _on_self_destruct_explosion_sound_finished():
	if monster_health <= 0:
		Global.ending = Global.endings.SELF_DESCTRUCT_KILL
	else:
		Global.ending = Global.endings.SELF_DESCTRUCT_NO_KILL
	get_tree().change_scene_to_file("res://Scenes/end_scene.tscn")

extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	match Global.ending:
		Global.endings.DEFEATED_IN_COMBAT, Global.endings.SELF_DESCTRUCT_NO_KILL, Global.endings.OUT_OF_TIME:
			$Title.text = "Monster destroyed city"
			$Background.color = Color("167293")
			$Monster.visible = true
		_:
			$Title.text = "Monster eliminated"
			$Background.color = Color("27bcf2")
			$Player.visible = true
	
	match Global.ending:
		Global.endings.DEFEATED_IN_COMBAT:
			$EndExplanation.text = "You were defeated by the monster and the city paid for it."
			$HeadScrap.visible = true
		Global.endings.SELF_DESCTRUCT_NO_KILL:
			$EndExplanation.text = "The valiant sacrifice of your robot almost eliminated the threat. Unfortunately, it survived and there is no more city to save."
		Global.endings.OUT_OF_TIME:
			$EndExplanation.text = "You took too long to get materials and assemble the robot and now the city is no more."
			$HeadScrap.visible = true
		Global.endings.SELF_DESCTRUCT_KILL:
			$EndExplanation.text = "The valiant sacrifice of your robot was able to completely eliminate the threat while keeping the city intact."
			$Background.color = Color("32a8d2")
		Global.endings.KILL_MONSTER:
			$EndExplanation.text = "A well fought fight led to the defeat of the creature. Now you can rest assured knowing everyone is safe again."
			$HeadScrap.visible = true

func _on_main_menu_button_pressed():
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

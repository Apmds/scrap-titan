extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func tween_button_forwards(button):
	var tween = get_tree().create_tween()
	tween.tween_property(button, "position", button.get_meta("Start_pos") + Vector2(30, 0), 0.3)

func tween_button_backwards(button):
	var tween = get_tree().create_tween()	
	tween.tween_property(button, "position", button.get_meta("Start_pos"), 0.3)

func _on_button_mouse_entered():
	tween_button_forwards($Button)

func _on_button_mouse_exited():
	tween_button_backwards($Button)

func _on_play_button_pressed():
	Global.reset_data()
	get_tree().change_scene_to_file("res://Scenes/piece_gathering.tscn")


func _on_godot_logo_pressed():
	Global.alternate_head = !Global.alternate_head

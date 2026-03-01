extends Area2D

var selected = false
var item = -1

var can_connect_up = false
var can_connect_down = false
var can_connect_left = false
var can_connect_right = false

var connected_up = false
var connected_down = false
var connected_left = false
var connected_right = false

func set_texture(texture):
	$Item.texture = texture

func get_texture():
	return $Item.texture

func rotate_texture_random():
	$Item.rotation_degrees = randi_range(0, 3) * 90

func rotate_texture(deg):
	$Item.rotation_degrees = deg

func get_texture_rotation():
	return $Item.rotation_degrees

func _on_mouse_entered():
	selected = true

func _on_mouse_exited():
	selected = false

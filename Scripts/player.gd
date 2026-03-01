class_name Player extends CharacterBody2D

const SPEED = 150.0
const FRICTION = 0.05

@onready var sprite = $Sprite

enum directions {UP, DOWN, LEFT, RIGHT}

var sprite_direction = directions.DOWN
var idle = true

func _physics_process(delta):
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	idle = direction == Vector2.ZERO
	
	if Input.is_action_pressed("move_left"):
		sprite_direction = directions.LEFT
	elif Input.is_action_pressed("move_right"):
		sprite_direction = directions.RIGHT
	elif Input.is_action_pressed("move_up"):
		sprite_direction = directions.UP
	elif Input.is_action_pressed("move_down"):
		sprite_direction = directions.DOWN
	
	match sprite_direction:
		directions.UP:
			if idle:
				sprite.play("idle_up")
			else:
				sprite.play("run_up")
		directions.DOWN:
			if idle:
				sprite.play("idle")
			else:
				sprite.play("run")
		directions.LEFT:
			if idle:
				sprite.play("idle_left")
			else:
				sprite.play("run_left")
		directions.RIGHT:
			if idle:
				sprite.play("idle_right")
			else:
				sprite.play("run_right")
	
	
	if !idle:
		velocity.x = move_toward(velocity.x, SPEED*direction.x, SPEED*FRICTION)
		velocity.y = move_toward(velocity.y, SPEED*direction.y, SPEED*FRICTION)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED*FRICTION)
		velocity.y = move_toward(velocity.y, 0, SPEED*FRICTION)

	move_and_slide()

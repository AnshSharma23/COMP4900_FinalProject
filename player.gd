extends Node2D

var move_up;
var move_down;
var move_left;
var move_right;

var hand_cleanliness = 1;

# Called when the node enters the scene tree for the first time.
func _ready():
	move_up = false;
	move_down = false;
	move_left = false;
	move_right = false;
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	movement_controller();
	pass

func _input(event):
	if event.is_action_pressed("move_up"):
		move_up = true;
	if event.is_action_released("move_up"):
		move_up = false;
		
	if event.is_action_pressed("move_down"):
		move_down = true;
	if event.is_action_released("move_down"):
		move_down = false;
		
	if event.is_action_pressed("move_left"):
		move_left = true;
	if event.is_action_released("move_left"):
		move_left = false;
		
	if event.is_action_pressed("move_right"):
		move_right = true;
	if event.is_action_released("move_right"):
		move_right = false;

# CHECKS WHICH WAY THE PLAYER IS MOVING BASED ON INPUT
func movement_controller():
	if move_up:
		position.y -= 1.0
		
	if move_down:
		position.y += 1.0
		
	if move_left:
		position.x -= 1.0
	
	if move_right:
		position.x += 1.0
	

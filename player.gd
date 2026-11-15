extends CharacterBody2D

const SPEED = 200.0
var hand_cleanliness = 1

@onready var agent = $NavigationAgent2D

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	movement_controller();

# Handles player movement and collisions
func movement_controller():

	# normalized 2D vector based on WASD, prevents diagonal movement from being faster
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	# These are built-in to CharacterBody2D 
	velocity = direction * SPEED	# update built-in velocity attribute so the next func works
	agent.velocity = velocity 		# so that the friendly chefs can avoid
	move_and_slide()				# handles movement based on delta time and collisions

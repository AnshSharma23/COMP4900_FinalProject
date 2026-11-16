extends CharacterBody2D

const SPEED = 200.0
var hand_cleanliness = 1

@onready var agent = $NavigationAgent2D

var heldItem: usable_object

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	#check for interactable objects
	var collided = $RayCast2D.get_collider()
	
	if Input.is_action_just_pressed("pick_up"):
		if collided is usable_object and collided.movable_item and $heldItem.get_child_count() == 0:
			collided = collided as usable_object
			collided.get_parent().remove_child(collided)
			$heldItem.add_child(collided)
			collided.position = Vector2(0,0)
		elif $heldItem.get_child_count() == 1:
			var itemToDrop = $heldItem.get_child(0) as Node2D
			$heldItem.remove_child(itemToDrop)
			get_tree().root.add_child(itemToDrop)
			itemToDrop.position = self.position
		
		#elif Input.is_action_just_pressed("interact"):
			#pass
		#check if player wants to interact with object
		
	
	movement_controller();
	
# Handles player movement and collisions
func movement_controller():

	# normalized 2D vector based on WASD, prevents diagonal movement from being faster
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction.length() > 0:
		self.rotation = Vector2(0,-1).angle_to(direction)
		
	# These are built-in to CharacterBody2D 
	velocity = direction * SPEED	# update built-in velocity attribute so the next func works
	agent.velocity = velocity 		# so that the friendly chefs can avoid
	move_and_slide()				# handles movement based on delta time and collisions

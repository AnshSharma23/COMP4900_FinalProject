extends CharacterBody2D

const SPEED = 200.0
var hand_cleanliness = 1

@onready var agent = $NavigationAgent2D

var heldItem: usable_object

var holding_item = false

#CONTEXT ACTIONS FOR THE MENU
var item_pick_up = false
var item_drop_off = false
var item_place_in_bowlplate = false
var item_wash = false
var item_cut = false
var item_cook = false
var item_check_temperature = false

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	movement_controller();
	object_controller();

#Handles everything for different objects
func object_controller():
	bowlplate_controller()
	placement_controller()


#Handles putting food into a BowlPlate (meal) 
func bowlplate_controller():
	#check for interactable objects
	var collided = $RayCast2D.get_collider()

	#PUT IN BOWLPLATE
	if collided is BowlPlate and $heldItem.get_child_count() == 1:
		if $heldItem.get_child(0) is Food:
			var bowlplate = collided as BowlPlate;
			item_place_in_bowlplate = true
			if Input.is_action_just_pressed("drop_off"):
					var food_item = $heldItem.get_child(0) as Food
					$heldItem.remove_child(food_item)

					bowlplate.add_food(food_item)
					bowlplate.add_child(food_item)
					food_item.ghost()
					
					print(bowlplate.held_item.get(0));
					item_place_in_bowlplate = false


#Handles pick up/drop off and usable object collisions
func placement_controller():
	#check for interactable objects
	var collided = $RayCast2D.get_collider()

	#PICK UP 
	if collided is usable_object and collided.movable_item:
		item_pick_up = true
		if Input.is_action_just_pressed("pick_up"):
			if collided is usable_object and collided.movable_item and $heldItem.get_child_count() == 0:
				collided = collided as usable_object
				collided.get_parent().remove_child(collided)
				$heldItem.add_child(collided)
				collided.position = Vector2(0,-8)
				item_pick_up = false
	
	#DROP OFF
	if $heldItem.get_child_count() == 1:
		item_drop_off = true
		if Input.is_action_just_pressed("drop_off"):
			var itemToDrop = $heldItem.get_child(0) as Node2D
			$heldItem.remove_child(itemToDrop)
			get_tree().root.add_child(itemToDrop)
			itemToDrop.position = self.position
			item_drop_off = false
	
		#elif Input.is_action_just_pressed("interact"):
			#pass
		#check if player wants to interact with object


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

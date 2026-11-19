extends CharacterBody2D
class_name Chef_Player

const SPEED = 200.0
var hand_cleanliness = 1

@onready var agent = $NavigationAgent2D

var heldItem: usable_object

var holding_item = false

#CONTEXT ACTIONS FOR THE MENU
var item_pick_up = false
var item_drop_off = false
var item_place_in_bowlplate = false
var item_place_on_cutting_board= false
var item_take_off_cutting_board= false
var item_place_on_stove= false
var item_place_on_sink= false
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
	stove_controller()
	cuttingboard_controller()
	bowlplate_controller()
	placement_controller()

#Checks if an object is currently being held
func is_holding_an_item() -> bool:
	if $heldItem.get_child_count() == 1:
		return true
	return false

#RETURNS NULL IF NO OBJECT IS HELD
func get_held_item() -> usable_object:
	if is_holding_an_item():
		return $heldItem.get_child(0) as usable_object
	return null


#Handles cooking items on a burner stove
func stove_controller():
	#check for interactable objects
	var collided = $RayCast2D.get_collider()

	#PUT ON CUTTING BOARD
	if collided is Stove:
		var stove = collided as Stove;
		if $heldItem.get_child_count() == 1:
			if $heldItem.get_child(0) is Food and stove.held_item.size() == 0:
				var food = $heldItem.get_child(0) as Food
				if food.cookable:
					item_place_on_cutting_board = true
					
					if Input.is_action_just_pressed("drop_off"):
							var food_item = $heldItem.get_child(0) as Food
							$heldItem.remove_child(food_item)

							stove.add_food(food_item)
							stove.add_child(food_item)
							food_item.visual_colission_emplace()
							
							#print(stove.held_item.get(0));
							item_place_on_cutting_board = false
	
			#CUTTING AND TAKING FOOD OFF BOARD
		elif $heldItem.get_child_count() == 0:
			item_take_off_cutting_board = true
			
			if stove.held_item.size() == 1:
				if stove.held_item.get(0) is Food:
					stove.cook_food()
					
					if Input.is_action_just_pressed("pick_up"):
							var food_item =  stove.remove_food() as Food
							food_item.get_parent().remove_child(food_item)
							$heldItem.add_child(food_item)
							food_item.visual_colission_held()
							item_take_off_cutting_board = false


#Handles using and moving cutting boards
func cuttingboard_controller():
	#check for interactable objects
	var collided = $RayCast2D.get_collider()

	#PUT ON CUTTING BOARD
	if collided is CuttingBoard:
		var cuttingboard = collided as CuttingBoard;
		if $heldItem.get_child_count():
			if $heldItem.get_child(0) is Food and cuttingboard.held_item.size() == 0:
				var food_item = $heldItem.get_child(0) as Food 
				if food_item.cuttable:
					item_place_on_cutting_board = true
					
					if Input.is_action_just_pressed("drop_off"):
							$heldItem.remove_child(food_item)

							cuttingboard.add_food(food_item)
							cuttingboard.add_child(food_item)
							food_item.visual_colission_emplace()
							
							print(cuttingboard.held_item.get(0));
							item_place_on_cutting_board = false
			
		#CUTTING AND TAKING FOOD OFF BOARD
		elif $heldItem.get_child_count() == 0:
			item_take_off_cutting_board = true
			
			if cuttingboard.held_item.size() == 1:
				if cuttingboard.held_item.get(0) is Food:
					var f = cuttingboard.held_item.get(0) as Food
					if !f.food_is_cut():
						item_cut = true
						if Input.is_action_just_pressed("cut_food"):
							cuttingboard.cut_food()
					
					if Input.is_action_just_pressed("pick_up"):
							var food_item =  cuttingboard.remove_food() as Food
							food_item.get_parent().remove_child(food_item)
							$heldItem.add_child(food_item)
							food_item.visual_colission_held()
							item_take_off_cutting_board = false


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
					
					#print(bowlplate.held_item.get(0));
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
				collided.visual_colission_held()
				item_pick_up = false
	
	#DROP OFF
	if $heldItem.get_child_count() == 1:
		item_drop_off = true
		if Input.is_action_just_pressed("drop_off"):
			var itemToDrop = $heldItem.get_child(0) as Node2D
			$heldItem.remove_child(itemToDrop)
			get_tree().root.add_child(itemToDrop)
			itemToDrop.visual_colission_reset_to_world()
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

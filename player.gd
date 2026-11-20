class_name Chef_Player extends CharacterBody2D

const SPEED = 200.0
const ROTATION_SPEED = 30.0

var hand_cleanliness = 1

var UI

@onready var agent = $NavigationAgent2D
@onready var interaction_area: Area2D = $InteractionArea
@onready var held_item_slot: Node2D = $heldItem

var heldItem: usable_object
var holding_item = false

# CONTEXT ACTIONS FOR THE MENU
var item_pick_up = false
var item_drop_off = false
var item_place_in_bowlplate = false
var item_place_on_cutting_board = false
var item_take_off_cutting_board = false
var item_place_on_stove = false
var item_take_off_stove = false
var item_place_on_sink = false
var item_take_off_sink = false
var item_wash = false
var item_cut = false
var item_cook = false
var item_check_temperature = false
var item_take_from_spawner = false
var item_throw_away = false
var item_place_on_counter = false
var item_take_off_counter = false
var item_submit_dish = false

# Called when the node enters the scene tree for the first time.
func _ready():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	movement_controller(delta);
	object_controller();


''' ===== MAIN CONTROL OBJECTS (CALLED EVERY FRAME) ===== '''

# Handles picking up and dropping objects, refactored to remove a lot of the duplicated logic
func object_controller():
	_reset_context_actions()

	var target := _get_interactable()
	var held_node: Node2D = held_item_slot.get_child(0) if held_item_slot.get_child_count() > 0 else null
	var held_food := held_node as Food # type cast if the held object is food
	
	# disinfection handling
	if target is ContainerHolder:
		if Input.is_action_just_pressed("wipe_surface"):
			# print("got here, object is " + str(target))
			target.container_disinfect()

			# allow disinfecting a cutting board (or any ContainerHolder) on a counter
			if target is Countertop:
				var placed := (target as Countertop).get_placed_item()
				if placed is ContainerHolder:
					(placed as ContainerHolder).container_disinfect()
	
	# stove_controller() logic
	if target is Stove:
		var stove := target as Stove
		if held_food and held_food.cookable and stove.held_item.is_empty():
			item_place_on_stove = true
			if Input.is_action_just_pressed("drop_off"):
				_place_food_on_station(held_food, stove)
				item_place_on_stove = false
				return
		elif held_node == null:
			item_take_off_stove = true
			if stove.held_item.size() == 1 and stove.held_item[0] is Food:
				stove.cook_food()
				if Input.is_action_just_pressed("pick_up"):
					_take_food_from_station(stove)
					return
		if !stove.held_item.is_empty() and stove.held_item[0] is Food:
			item_check_temperature = true
			if Input.is_action_just_pressed("check_temp"):
				_check_temperature(stove.held_item[0])
				return
		

	# cuttingboard_controller() logic
	elif target is CuttingBoard:
		var board := target as CuttingBoard
		if held_food and held_food.cuttable and board.held_item.is_empty():
			item_place_on_cutting_board = true
			if Input.is_action_just_pressed("drop_off"):
				_place_food_on_station(held_food, board)
				item_place_on_cutting_board = false
				print(board.held_item[0])
				return
		elif held_node == null:
			item_take_off_cutting_board = true
			if board.held_item.size() == 1 and board.held_item[0] is Food:
				var f := board.held_item[0] as Food
				if not f.food_is_cut():
					item_cut = true
					if Input.is_action_just_pressed("cut_food"):
						board.cut_food()
				if Input.is_action_just_pressed("pick_up"):
					_take_food_from_station(board)
					item_take_off_cutting_board = false
					return

	elif target is Sink: 
		var sink := target as Sink
		if held_food and held_food.washable and sink.held_item.is_empty():
			item_place_on_sink = true
			if Input.is_action_just_pressed("drop_off"):
				_place_food_on_station(held_food, sink)
				return
		elif held_node is BowlPlate and sink.held_item.is_empty():
			item_place_on_sink = true
			if Input.is_action_just_pressed("drop_off"):
				_place_dish_on_station(held_node, sink)
				return
		elif held_node == null:
			if sink.held_item.size() <1:
				if Input.is_action_just_pressed("cut_food"):
					sink.wash_hands(self)
					return
					
			item_take_off_sink = true
			if sink.held_item.size() == 1 and sink.held_item[0] is Food:
				var f := sink.held_item[0] as Food
				if not f.food_is_clean():
					item_wash = true
					if Input.is_action_just_pressed("cut_food"):
						sink.wash_food()
				if Input.is_action_just_pressed("pick_up"):
					_take_food_from_station(sink)
					return
			if sink.held_item.size() == 1 and sink.held_item[0] is BowlPlate:
				var p := sink.held_item[0] as BowlPlate
				item_wash = true
				if Input.is_action_just_pressed("cut_food"):
					sink.wash_dish()
					#wash_dish doesn't do anything right now
					print("dish washed")
				if Input.is_action_just_pressed("pick_up"):
					_take_dish_from_station(sink)
					return

	# bowlplate_controller() logic
	elif target is BowlPlate and held_food != null:
		var bowlplate := target as BowlPlate
		item_place_in_bowlplate = true
		if Input.is_action_just_pressed("drop_off"):
			held_item_slot.remove_child(held_food)
			bowlplate.add_food(held_food)
			bowlplate.add_child(held_food)
			held_food.ghost()
			item_place_in_bowlplate = false
			return
	
	# getting food from a spawner logic
	elif target is FoodSpawner:
		var spawner := target as FoodSpawner
		if held_node == null:
			item_take_from_spawner = true
			if Input.is_action_just_pressed("pick_up"):
				var new_food = spawner.spawn_food()
				if new_food:
					_hold_item(new_food)
				item_take_from_spawner = false
				return
	
	# throwing away food or the food on a dish logic
	elif target is TrashCan:
		var can_trash_plate := held_node is BowlPlate and not (held_node as BowlPlate).held_item.is_empty()
		if held_food != null or can_trash_plate:
			item_throw_away = true
			if Input.is_action_just_pressed("drop_off"):
				_trash_item(held_node, target as TrashCan)
				item_throw_away = false
				return
	
	# submission countertop logic (must come before Countertop since it extends Countertop)
	elif target is SubmissionCountertop:
		var sub_counter := target as SubmissionCountertop
		if held_node is usable_object and sub_counter.can_place_item(held_node as usable_object):
			item_submit_dish = true
			if Input.is_action_just_pressed("drop_off"):
				_place_item_on_counter(held_node as usable_object, sub_counter)
				item_submit_dish = false
				return
		elif held_node == null and sub_counter.can_remove_item():
			item_take_off_counter = true
			if Input.is_action_just_pressed("pick_up"):
				_take_item_from_counter(sub_counter)
				item_take_off_counter = false
				return

	# standard countertop logic
	elif target is Countertop:
		var counter := target as Countertop
		var placed_item := counter.get_placed_item()

		if held_node is usable_object and counter.can_place_item(held_node as usable_object):
			item_place_on_counter = true
			if Input.is_action_just_pressed("drop_off"):
				_place_item_on_counter(held_node as usable_object, counter)
				item_place_on_counter = false
				return

		# allows plating food directly onto a plate sitting on a countertop
		elif held_food != null and placed_item is BowlPlate:
			item_place_in_bowlplate = true
			if Input.is_action_just_pressed("drop_off"):
				var bowlplate := placed_item as BowlPlate
				held_item_slot.remove_child(held_food)
				bowlplate.add_food(held_food)
				bowlplate.add_child(held_food)
				held_food.ghost()
				item_place_in_bowlplate = false
				return
		
		# allows using a cutting board when it is on a countertop, duplicates some logic but wtv
		elif placed_item is CuttingBoard:
			var board := placed_item as CuttingBoard
			if held_food and held_food.cuttable and board.held_item.is_empty():
				item_place_on_cutting_board = true
				if Input.is_action_just_pressed("drop_off"):
					_place_food_on_station(held_food, board)
					item_place_on_cutting_board = false
					return
			elif held_node == null:
				if board.held_item.size() == 1 and board.held_item[0] is Food:
					item_take_off_cutting_board = true
					var f := board.held_item[0] as Food
					if not f.food_is_cut():
						item_cut = true
						if Input.is_action_just_pressed("cut_food"):
							board.cut_food()
					if Input.is_action_just_pressed("pick_up"):
						_take_food_from_station(board)
						item_take_off_cutting_board = false
						return
				elif counter.can_remove_item():
					item_take_off_counter = true
					if Input.is_action_just_pressed("pick_up"):
						_take_item_from_counter(counter)
						item_take_off_counter = false
						return

		elif held_node == null and counter.can_remove_item():
			item_take_off_counter = true
			if Input.is_action_just_pressed("pick_up"):
				_take_item_from_counter(counter)
				item_take_off_counter = false
				return

	# placement_controller() logic
	if held_node == null and target is usable_object and target.movable_item:
		item_pick_up = true
		if Input.is_action_just_pressed("pick_up"):
			_hold_item(target as usable_object)
			item_pick_up = false
	elif held_node != null:
		item_drop_off = true
		if Input.is_action_just_pressed("drop_off"):
			_drop_held_item(held_node)
			item_drop_off = false


# Handles player movement, rotation, and collisions
func movement_controller(delta):

	# normalized 2D vector based on WASD, prevents diagonal movement from being faster
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	# smooth rotation handling (via linear interpolation)
	if direction.length() > 0.0:
		var target_angle := Vector2(0, -1).angle_to(direction)
		rotation = lerp_angle(rotation, target_angle, 1.0 - exp(-ROTATION_SPEED * delta))
		
	# These are built-in to CharacterBody2D 
	velocity = direction * SPEED	# update built-in velocity attribute so the next func works
	agent.velocity = velocity 		# for friendly chef avoidance
	move_and_slide()				# handles movement based on delta time and collisions


''' ===== INTERACTION HELPERS & HANDLERS ===== '''

# Resets all the flag states
func _reset_context_actions() -> void:
	item_pick_up = false
	item_drop_off = false
	item_place_in_bowlplate = false
	item_place_on_cutting_board = false
	item_take_off_cutting_board = false
	item_place_on_stove = false
	item_take_off_stove = false
	item_place_on_sink = false
	item_take_off_sink = false
	item_wash = false
	item_cut = false
	item_cook = false
	item_check_temperature = false
	item_take_from_spawner = false
	item_throw_away = false
	item_place_on_counter = false
	item_take_off_counter = false
	item_submit_dish = false


# Add interactable objects here so _get_interactable() works, this helper exists for modularity
func _is_valid_interactable(node: Node) -> bool:
	return (
		node is usable_object 
		or node is Stove 
		or node is CuttingBoard 
		or node is BowlPlate
		or node is FoodSpawner
		or node is TrashCan
		or node is Countertop
	)


# Handles finding the closest interactable object efficiently
func _get_interactable() -> Node2D:
	var candidates: Array[Node2D] = []

	# get all non-player objects in the interaction area
	for body in interaction_area.get_overlapping_bodies():
		if body != self and not held_item_slot.is_ancestor_of(body):
			candidates.append(body)
	for area in interaction_area.get_overlapping_areas():
		if not held_item_slot.is_ancestor_of(area):
			candidates.append(area)

	var best_target: Node2D = null
	var best_dist_sq := INF
	var is_holding := held_item_slot.get_child_count() > 0

	# iterate through interacting objects to find which is closest
	for candidate in candidates:

		var target: Node2D = candidate

		# unwrap collision child if the script is on the parent node
		if not _is_valid_interactable(target) and target.get_parent() is Node2D:
			target = target.get_parent()

		# this is needed so walls (and other collidable non-interactables) get ignored
		if not _is_valid_interactable(target):
			continue

		var dist_sq := global_position.distance_squared_to(target.global_position)

		# prioritize these stations to be dropped into
		if is_holding and (target is Stove or target is CuttingBoard or target is BowlPlate or target is Countertop or target is Sink):
			dist_sq *= 0.5

		if dist_sq < best_dist_sq:
			best_dist_sq = dist_sq
			best_target = target

	return best_target


''' ===== OBJECT MANIPULATION HANDLERS ===== '''

func _place_food_on_station(food_item: Food, station: Node) -> void:
	held_item_slot.remove_child(food_item)
	station.add_food(food_item)
	station.add_child(food_item)
	food_item.visual_colission_emplace()
	item_place_on_cutting_board = false
	item_place_on_stove = false
	item_place_on_sink = false;
	
func _place_dish_on_station(dish: BowlPlate, station: Node) -> void:
	held_item_slot.remove_child(dish)
	station.add_dish(dish)
	station.add_child(dish)
	dish.visual_colission_emplace()
	item_place_on_cutting_board = false
	item_place_on_stove = false
	item_place_on_sink = false;

func _take_food_from_station(station: Node) -> void:
	var food_item := station.remove_food() as Food
	if food_item:
		food_item.get_parent().remove_child(food_item)
		_hold_item(food_item)

func _place_item_on_counter(item: usable_object, counter: Countertop) -> void:
	held_item_slot.remove_child(item)
	counter.place_item(item)

func _take_item_from_counter(counter: Countertop) -> void:
	var item := counter.remove_item()
	if item: _hold_item(item)
		
func _take_dish_from_station(station: Sink) -> void:
	var dish := station.remove_dish() as BowlPlate
	if dish:
		dish.get_parent().remove_child(dish)
		_hold_item(dish)
		item_take_off_sink = false

func _hold_item(item: usable_object) -> void:
	if item.get_parent():
		item.get_parent().remove_child(item)
	held_item_slot.add_child(item)
	item.visual_colission_held()

func _drop_held_item(item: Node2D) -> void:
	held_item_slot.remove_child(item)
	get_tree().root.add_child(item)
	if item is usable_object:
		item.visual_colission_reset_to_world()
		item.contaminate_floor_debris()
	item.global_position = global_position

func _trash_item(held_node: Node2D, trash_can: TrashCan) -> void:
	if held_node is BowlPlate:
		# keeps the plate in the player's heldItem slot
		trash_can.dispose_held_item(held_node)
	elif held_node is Food:
		# for food it removes from slot and deletes completely
		held_item_slot.remove_child(held_node)
		trash_can.dispose_held_item(held_node)
		
func _check_temperature(item: Node2D) -> void:
	print(item.name + " is " + str(item.temp))
	UI.TriggerThermometer(item)


''' BRIDGE FUNCTIONS, NEEDED FOR ORDER SYSTEM (SHOUTOUT ANSH) ''' 

# Checks if an object is currently being held
func is_holding_an_item() -> bool:
	if $heldItem.get_child_count() == 1:
		return true
	return false

# RETURNS NULL IF NO OBJECT IS HELD
func get_held_item() -> usable_object:
	if is_holding_an_item():
		return $heldItem.get_child(0) as usable_object
	return null


''' SETUP FUNCTIONS (LINKIN SCRIPTS)'''

# allows linking to UI for conditional displaying
func LinkUI(ui: Node2D):
	UI = ui

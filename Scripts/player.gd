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

# Called when the node enters the scene tree for the first time.
func _ready():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	movement_controller(delta);
	var target := _get_interactable()
	var held_node: Node2D = held_item_slot.get_child(0) if held_item_slot.get_child_count() > 0 else null
	
	if Input.is_action_just_pressed("pick_up") and held_node == null:
		if target is FoodSpawner:
			_hold_item(target.spawn_food())
			
		elif target is ContainerHolder and not target is Countertop and target.held_item.size() == 1:
			_remove_item_from_station(target)
			
		elif target is usable_object and target.movable_item:
			_hold_item(target)
			
		elif target is Countertop and target.held_item.size() >= 1:
			var placed_item := (target as Countertop).held_item[0] as usable_object
			if placed_item is CuttingBoard:
				if placed_item.held_item.size() == 0:
					_hold_item(target.remove_item() as usable_object)
				else: _remove_item_from_station(placed_item)
			else:
				var item := target.remove_item() as usable_object
				if item != null: _hold_item(item) 
			
	elif Input.is_action_just_pressed("cut_food"):
		if target is CuttingBoard:
			target.cut_food()
		elif target is Sink:
			if target.held_item.size() <= 0:
				target.wash_hands(self)
			elif target.held_item[0] is Food and not target.held_item[0].food_is_clean():
				target.wash_food()
				target.container_wash()
			elif target.held_item[0] is BowlPlate:
				var p := target.held_item[0] as BowlPlate
				target.wash_dish()
				target.container_wash()
		elif target is Countertop and target.held_item.size() >= 1 and target.held_item[0] is CuttingBoard:
			target.held_item[0].cut_food()
			
	elif Input.is_action_just_pressed("drop_off") and held_node != null:
		if target is CuttingBoard and held_node is Food and held_node.cuttable:
			_place_item_on_station(held_node, target)
		elif target is Stove and held_node is Food and held_node.cookable:
			_place_item_on_station(held_node, target)
		elif target is Sink and held_node.washable:
			_place_item_on_station(held_node, target)
		elif target is BowlPlate and held_node is Food:
			_place_item_on_station(held_node, target)
			held_node.ghost()
		elif target is Countertop:
			if target.held_item.size() >= 1 and (target.held_item[0] is BowlPlate or target.held_item[0] is CuttingBoard) and held_node is Food:
				_place_item_on_station(held_node, target.held_item[0])
				if target.held_item[0] is BowlPlate:
					held_node.ghost()
			elif target.held_item.size() <= 0:
				held_item_slot.remove_child(held_node)
				target.place_item(held_node)
		elif target is TrashCan:
			var can_trash_plate := held_node is BowlPlate and not (held_node as BowlPlate).held_item.is_empty()
			if held_node is Food or can_trash_plate:
				_trash_item(held_node, target as TrashCan)
		else:
			_drop_held_item(held_node)
		
	if Input.is_action_just_pressed("wipe_surface"):
		if target is ContainerHolder:
			target.container_disinfect()
			if target.held_item.size() >= 1 and target.held_item[0] is ContainerHolder and not target.held_item[0] is BowlPlate:
				target.held_item[0].container_disinfect()

	if Input.is_action_just_pressed("check_temp"):
		if target is Stove and target.held_item.size() >= 0:
			_check_temperature(target.held_item[0])

''' ===== MAIN CONTROL OBJECTS (CALLED EVERY FRAME) ===== '''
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
func _place_item_on_station(item: usable_object, station: Node):
	held_item_slot.remove_child(item)
	station.add_item(item)
	station.add_child(item)
	item.visual_colission_emplace()
	print(item.get_parent())

func _remove_item_from_station(station: Node):
	var item := station.remove_item() as usable_object
	if item:
		_hold_item(item)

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
		item.floor_debris = true
		if item is Food:
			item.food_dirty()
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
func get_held_item() -> usable_object:
	if $heldItem.get_child_count() == 1:
		return $heldItem.get_child(0) as usable_object
	return null


''' SETUP FUNCTIONS (LINKIN SCRIPTS)'''
func LinkUI(ui: Node2D):
	UI = ui

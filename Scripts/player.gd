class_name Chef_Player extends Chef

# tune these however you see fit
const SPEED := 220.0
const ROTATION_SPEED := 30.0
const FASTEST_CUT_TIME := 1.5
const MIN_SHARPNESS := 0.4
const SHARPEN_TIME := 1.2
const HEAL_TIME := 2.2
const WASH_ITEM_TIME := 0.7
const WASH_HANDS_TIME := 0.6
const AI_CHEF_FEEDBACK_TIME := 1.8

signal surface_disinfected(target: Node2D)

var UI

var sharpness := 1.0
var busy := false

var hands_salmonella := false
var hands_e_coli := false
var hands_floor_debris := false
var hands_blood := false
var bleeding := false

var feedback_tween: Tween	# Animation object, used to fade out the AI Chef assignment feedback

@onready var agent = $NavigationAgent2D
@onready var interaction_area: Area2D = $InteractionArea

@onready var sprite_contaminated = $StateIndicators/indicator
@onready var sprite_salmonella = $StateIndicators/salmonella
@onready var sprite_e_coli = $StateIndicators/e_coli
@onready var sprite_floor_debris = $StateIndicators/floor_debris
@onready var sprite_blood = $StateIndicators/blood
@onready var sprite_knife = $StateIndicators/knife
@onready var sprite_knife_indicator_background = $StateIndicators/knife/indicator

@onready var text_interact = $StateIndicators/Interact
@onready var text_pickdrop = $StateIndicators/Pickup_Dropoff
@onready var action_label: Label = $ProgressBarSprite/ActionLabel

@export var playerNum: int = 1


# Called when the node enters the scene tree for the first time.
func _ready():
	text_pickdrop.visible = false
	text_interact.visible = false
	$ProgressBarSprite.visible = false
	$ProgressBarSprite.self_modulate.a = 0.0
	action_label.visible = false
	
	# enforce coloring / interaction distinctions based on player number
	if playerNum == 1:
		$AnimatedSprite.self_modulate = Color(0.74, 0.82, 1, 1)
		$StateIndicators/Interact.text = "[Q]"
		$StateIndicators/Pickup_Dropoff.text = "[E]"
	elif playerNum == 2:
		$AnimatedSprite.self_modulate = Color(1, 0.78, 0.78, 1)
		$StateIndicators/Interact.text = "[U]|(X)"
		$StateIndicators/Pickup_Dropoff.text = "[O]|(A)"
	super._ready()
	interaction_area.rotation = facing_angle
	call_deferred("_connect_friendly_chefs")


# Player interaction loop, all mechanics handled here!
func _process(delta):

	if bleeding:
		hands_blood = true
	state_represent()
	
	### Progress Bar Updates ###
	if busy:
		var progress = 1.0 - ($ProgressTimer.time_left / $ProgressTimer.wait_time)
		$SubViewport/ProgressBar.set_value_no_signal(progress)
		if $ProgressTimer.is_stopped():
			busy = false
			$ProgressBarSprite.self_modulate.a = 0.0
			if feedback_tween == null or not feedback_tween.is_valid():
				action_label.visible = false
				$ProgressBarSprite.visible = false
		return

	### Handle Movement, Setup Needed Info for Player Actions ###
	movement_controller(delta);
	var target := _get_interactable()
	var held_node: Node2D = held_item_slot.get_child(0) if held_item_slot.get_child_count() > 0 else null
	
	### Displaying Pickup/Drop & Interaction Tip ###
	if target != null:
		var pd_moveableobject = (target is usable_object and target.movable_item)
		var pd_foodspawner = (target is FoodSpawner and held_node == null)
		var pd_container = (target is ContainerHolder and target.held_item.size() >= 1)
		var pd_trashcan = (target is TrashCan and held_node != null and held_node is Food)
		var pd_dropoff = (target is Countertop and target.held_item.size() <=0 and held_node != null)
		var pd_sink = (target is Sink and target.held_item.size() < target.capacity and held_node is usable_object and held_node.washable)
		if pd_moveableobject or pd_foodspawner or pd_container or pd_trashcan or pd_dropoff or pd_sink:
			text_pickdrop.visible = true
		else:
			text_pickdrop.visible = false
		
		var i_sharpener = (target is Sharpener and held_node == null)
		var i_firstaid = (target is FirstAid and held_node == null)
		var i_cuttingboard = (target is CuttingBoard and target.held_item.size() > 0)
		var i_sink = (target is Sink)
		var i_stove = (target is Stove and target.held_item.size() > 0)
		var i_countertop = (target is Countertop and
			(target.held_item.size() > 0 and target.held_item[0] is CuttingBoard) and 
			(target.held_item[0].held_item.size() > 0 and target.held_item[0].cuttable_food()))
		var i_spray = _can_spray_object(held_node, target)
		if i_sharpener or i_cuttingboard or i_sink or i_stove or i_countertop or i_firstaid or i_spray:
			text_interact.visible = true
		else:
			text_interact.visible = false
	else:
		text_pickdrop.visible = false
		text_interact.visible = false
		
	### Picking Up Items ###
	if Input.is_action_just_pressed("p" + str(playerNum) + "_pickup_drop") and held_node == null:
		if target is FoodSpawner:
			_hold_item(target.spawn_food())
			
		elif (target is ContainerHolder and not target is Countertop
			and not target is BowlPlate and target.held_item.size() == 1):
			_remove_item_from_station(target)
			
		elif target is usable_object and target.movable_item:
			if target.container != null and target.container.held_item.has(target):
				_remove_item_from_station(target.container)
			else:
				_hold_item(target)

		elif target is Countertop and target.held_item.size() >= 1:
			var placed_item := (target as Countertop).held_item[0] as usable_object
			if placed_item is CuttingBoard:
				if placed_item.held_item.size() == 0:
					_remove_item_from_station(target)
				else: _remove_item_from_station(placed_item)
			else:
				var item := target.remove_item() as usable_object
				if item != null: _hold_item(item)
	
	### Dropping Items ###
	elif Input.is_action_just_pressed("p" + str(playerNum) + "_pickup_drop") and held_node != null:
		if target is CuttingBoard and held_node is Food and held_node.cuttable:
			_place_item_on_station(held_node, target)
		elif target is Stove and held_node is Food and held_node.cookable:
			_place_item_on_station(held_node, target)
			target.AssignStove(self)
		elif target is Sink and held_node.washable:
			_place_item_on_station(held_node, target)
			target.AssignSink(self)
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
				heldItem = null
		elif target is TrashCan:
			var can_trash_plate := held_node is BowlPlate and not (held_node as BowlPlate).held_item.is_empty()
			if held_node is Food or can_trash_plate:
				_trash_item(held_node, target as TrashCan)
		else:
			_drop_held_item(held_node)
	
	### Object Interaction ###
	elif Input.is_action_just_pressed("p" + str(playerNum) + "_interact"):
		if _can_spray_object(held_node, target):
			target.container_disinfect()
			if (target is Countertop and target.held_item.size() > 0 and 
				target.held_item[0] is ContainerHolder and 
				target.held_item[0].held_item.size() <= 0 and 
				target.held_item[0] is not BowlPlate
				):
				target.held_item[0].container_disinfect()
			(held_node as SprayBottle)._play_spray_sfx()
			surface_disinfected.emit(target)
		elif target is FirstAid and held_node == null and bleeding:
			target.heal(self)
			_start_action(HEAL_TIME, "Bandaging...")
		elif target is Sharpener and held_node == null:
			target.sharpen_knife(self)
			_start_action(SHARPEN_TIME, "Sharpening...")
		elif target is CuttingBoard:
			if target.held_item.size() > 0:
				_cut_food(target)
		elif target is Sink:
			if target.held_item.size() <= 0:
				target.wash_hands(self)	# !!!!!!!!!! REMOVE FOR DIFFERENT SINKS (move into a check for correct sink)
				wash_player_hands_clean()
				_start_action(WASH_HANDS_TIME, "Washing Hands...")
			elif target.held_item[0] is Food:
				target.wash_food()
				target.container_wash()
				target.wash_hands(self)
				_start_action(WASH_ITEM_TIME, "Washing Food...")
			elif target.held_item[0] is BowlPlate:
				target.wash_dish()
				target.container_wash()
				target.wash_hands(self)
				wash_player_hands_clean()
				_start_action(WASH_ITEM_TIME, "Washing Dish...")
		elif target is Stove:
			if target.held_item.size() > 0:
				_check_temperature(target.held_item[0])
		elif target is Countertop and held_node == null:
			if target.held_item.size() > 0 and target.held_item[0] is CuttingBoard and target.held_item[0].held_item.size() > 0:
				_cut_food(target.held_item[0])


''' ===== MAIN CONTROL OBJECTS (CALLED EVERY FRAME) ===== '''

# Handles player movement, rotation, and collisions
func movement_controller(delta):
	# normalized 2D vector based on WASD, prevents diagonal movement from being faster
	var direction = Input.get_vector("p" + str(playerNum) + "_move_left",
		"p" + str(playerNum) + "_move_right",
		"p" + str(playerNum) + "_move_up",
		"p" + str(playerNum) + "_move_down")

	# call the helper in chef.gd for updating the faced direction
	if direction.length() > 0.0:
		_update_facing(direction, delta, ROTATION_SPEED)
		interaction_area.rotation = facing_angle

	# These are built-in to CharacterBody2D 
	velocity = direction * SPEED	# update built-in velocity attribute so the next func works
	agent.velocity = velocity 		# for friendly chef avoidance
	move_and_slide()				# handles movement based on delta time and collisions
	$StateIndicators.global_rotation_degrees = 0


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


''' SETUP / HELPERS '''

func LinkUI(ui: Node2D):
	UI = ui

# meat thermometer helper
func _check_temperature(item: Node2D) -> void:
	print(item.name + " is " + str(item.temp))
	UI.TriggerThermometer(item)

func _cut_food(target: CuttingBoard):
	if target.cut_food():
		_start_action(FASTEST_CUT_TIME / sharpness, "Cutting...")
		print("Time to Cut: " + str(FASTEST_CUT_TIME / sharpness))

		sharpness -= 0.075
		if sharpness < MIN_SHARPNESS:
			sharpness = MIN_SHARPNESS

		if self.sharpness <= MIN_SHARPNESS:
			var nGenerator = RandomNumberGenerator.new()
			var randint = (nGenerator.randi() % 3)
			if randint == 0:
				bleeding = true
				hands_blood = true
				target.blood = true

func state_represent():
	if hands_salmonella: sprite_salmonella.visible = true
	else: sprite_salmonella.visible = false
	
	if hands_e_coli: sprite_e_coli.visible = true
	else: sprite_e_coli.visible = false
	
	if hands_floor_debris: sprite_floor_debris.visible = true
	else: sprite_floor_debris.visible = false
	
	if hands_blood: sprite_blood.visible = true
	else: sprite_blood.visible = false
	
	if bleeding: sprite_contaminated.modulate = Color(0.714, 0.141, 0.0, 0.608)
	else: sprite_contaminated.modulate = Color(0.49, 0.49, 0.49, 0.322)
	
	if hands_salmonella || hands_e_coli || hands_floor_debris || hands_blood: sprite_contaminated.visible = true
	else: sprite_contaminated.visible = false
	
	if sharpness <= 0.85:
		sprite_knife.visible = true
		if sharpness <= 0.5: 		# Red between (0.4 -- 0.5)
			sprite_knife_indicator_background.self_modulate = Color.RED
		elif sharpness <= 0.65: 	# Orange between (0.5 -- 0.65)
			sprite_knife_indicator_background.self_modulate = Color(1.0, 0.6, 0.22)
		else:						# Yellow between (0.65 -- 0.85)
			sprite_knife_indicator_background.self_modulate = Color(1.0, 1.0, 0.25)
	else:
		sprite_knife.visible = false

func hand_contaminate(item: usable_object):
	#If the item is contaminated, contaminate player hands
	if item.salmonella: hands_salmonella = true
	if item.e_coli: hands_e_coli = true
	if item.floor_debris: hands_floor_debris = true
	if item.blood: hands_blood = true
	
	#If the hands are contaminated, contaminate item
	if hands_salmonella: item.salmonella = true
	if hands_e_coli: item.e_coli = true
	if hands_floor_debris: item.floor_debris = true
	if hands_blood: item.blood = true

func wash_player_hands_clean():
	hands_salmonella = false
	hands_e_coli = false
	hands_floor_debris = false
	hands_blood = false
	
func heal_player():
	bleeding = false
	wash_player_hands_clean()

func _hold_item(item: usable_object) -> void:
	super._hold_item(item)
	hand_contaminate(item)
	if item is Food:
		item.AssignItem(self)
	elif item is CuttingBoard:
		item.AssignBoard(self)
	elif item is BowlPlate:
		item.AssignPlate(self)

func _remove_item_from_station(station: Node):
	print("picking up from station " + station.name)
	if station.held_item.is_empty(): return
	var item = station.held_item.get(0)
	if item is CuttingBoard:
		if !(item.usedBy == null || item.usedBy == self):
			print("cutting board in use")
			return
	print("valid pickup")
	hand_contaminate(item)
	return super._remove_item_from_station(station)

# Exhaustively checks everything to see if it can be disinfected
func _can_spray_object(held_node: Node2D, target: Node2D) -> bool:
	if (held_node is SprayBottle and (
			(target is CuttingBoard and target.held_item.size() <= 0 and target.is_contaminated()) or
			(target is Stove and target.held_item.size() <= 0 and target.is_contaminated()) or
			(target is Sink and target.held_item.size() <= 0 and target.is_contaminated()) or
			(target is Countertop and (
				target.is_contaminated() or (
					target.held_item.size() > 0 and
					target.held_item[0] is ContainerHolder and
					target.held_item[0].held_item.size() <= 0 and
					target.held_item[0] is not BowlPlate and
					target.held_item[0].is_contaminated())
			))
		)): return true
	return false

# Helper for interacting with something that takes time to do
func _start_action(duration: float, action_text: String) -> void:
	if feedback_tween != null and feedback_tween.is_valid():
		feedback_tween.kill()
		feedback_tween = null
	busy = true
	$ProgressBarSprite.visible = true
	$ProgressBarSprite.self_modulate.a = 1.0
	action_label.text = action_text
	action_label.modulate.a = 1.0
	action_label.visible = true
	$SubViewport/ProgressBar.set_value_no_signal(0.0)
	$ProgressTimer.start(duration)

# Setup for polling what ingredient a FriendlyChef is assigned to
func _connect_friendly_chefs() -> void:
	if not is_inside_tree():
		return
	for chef in get_tree().get_nodes_in_group("chefs"):
		if chef is FriendlyChef and not chef.ingredient_assigned.is_connected(_on_friendly_chef_assigned):
			chef.ingredient_assigned.connect(_on_friendly_chef_assigned)

# Interfaces with the helper below, signalled by FriendlyChef
func _on_friendly_chef_assigned(ing: Food.Item, assigned_by_player: int) -> void:
	if playerNum != assigned_by_player:
		return
	match ing:
		Food.Item.Lettuce:
			_show_action_feedback("AI Chef assigned to Lettuce.")
		Food.Item.Cheese:
			_show_action_feedback("AI Chef assigned to Cheese.")
		Food.Item.Chicken:
			_show_action_feedback("AI Chef assigned to Chicken.")
	$WhistleSFX.pitch_scale = randf_range(0.9, 1.25)
	$WhistleSFX.play()

# Helper for fading messages, only called by friendly chef assignments (func above)
func _show_action_feedback(message: String) -> void:
	if feedback_tween != null and feedback_tween.is_valid():
		feedback_tween.kill()
	$ProgressBarSprite.visible = true
	$ProgressBarSprite.self_modulate.a = 1.0 if busy else 0.0
	action_label.text = message
	action_label.modulate.a = 1.0
	action_label.visible = true

	feedback_tween = create_tween()
	feedback_tween.tween_interval(AI_CHEF_FEEDBACK_TIME / 2)
	feedback_tween.tween_property(action_label, "modulate:a", 0.0, AI_CHEF_FEEDBACK_TIME / 2)
	feedback_tween.tween_callback(_on_feedback_fade_finished)

# Helper for handling the end of the Tween anim
func _on_feedback_fade_finished() -> void:
	feedback_tween = null
	action_label.visible = false
	if not busy:
		$ProgressBarSprite.visible = false

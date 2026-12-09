class_name Chef extends CharacterBody2D

var hand_cleanliness = 1
var heldItem: usable_object
var holding_item = false
var facing_angle: float = PI 	# needed for updating which sprite is shown, defaults to facing south 
var anim_sprite: AnimatedSprite2D

const DROP_DIST := 24.0

@onready var held_item_slot: Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var held_item_slot_node = Node2D.new() 
	held_item_slot_node.name = "heldItem"
	self.add_child(held_item_slot_node)
	self.move_child(held_item_slot_node, 0) # draw held items behind the chef sprite
	held_item_slot = $heldItem

	anim_sprite = get_node_or_null("AnimatedSprite")
	if anim_sprite == null:
		push_error("ERROR: Couldn't get the Animated Sprite for a Chef.")
	_update_sprite_orientation()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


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
		or node is Sharpener
		or node is FirstAid
	)


''' ===== OBJECT MANIPULATION HANDLERS ===== '''

func _place_item_on_station(item: usable_object, station: Node):
	# adjustment here to prevent 'heldItem = null' if station is at capacity
	if station.add_item(item):
		held_item_slot.remove_child(item)
		station.add_child(item)
		item.visual_colission_emplace()
		item.container = station
		heldItem = null
		print("Placed into " + str(item.get_parent())) # debug

func _remove_item_from_station(station: Node):
	var item := station.remove_item() as usable_object
	if item:
		_hold_item(item)
		item.container = null

func _hold_item(item: usable_object) -> void:
	if item.get_parent():
		item.get_parent().remove_child(item)
	held_item_slot.add_child(item)
	item.visual_colission_held()
	heldItem = item

func _drop_held_item(item: Node2D) -> void:
	held_item_slot.remove_child(item)
	var parent_scene := get_tree().current_scene
	if parent_scene != null:
		parent_scene.add_child(item)
	else:
		get_tree().root.add_child(item)

	if item is usable_object:
		item.container = null
		item.visual_colission_reset_to_world()
		item.floor_debris = true
		if item is Food:
			item.food_dirty()

	# drop objects at a distance in front of the player
	var forward := Vector2.UP.rotated(facing_angle)
	item.global_position = global_position + (DROP_DIST * forward)
	item.rotation = 0.0
	heldItem = null

func _trash_item(held_node: Node2D, trash_can: TrashCan) -> void:
	if held_node is BowlPlate:
		# keeps the plate in the player's heldItem slot
		trash_can.dispose_held_item(held_node)
	elif held_node is Food:
		# for food it removes from slot and deletes completely
		held_item_slot.remove_child(held_node)
		trash_can.dispose_held_item(held_node)
		heldItem = null

func ItemStolen(_food: Food):
	pass

func BoardStolen():
	pass

func StoveStolen():
	pass
	
func SinkStolen():
	pass
	
func PlateStolen():
	pass


''' BRIDGE FUNCTIONS, NEEDED FOR ORDER SYSTEM (SHOUTOUT ANSH) ''' 

func get_held_item() -> usable_object:
	if $heldItem.get_child_count() == 1:
		return $heldItem.get_child(0) as usable_object
	return null


''' SPRITE ANIMATION STUFF '''

# chooses an appropriate sprite based on orientation
func _update_sprite_orientation() -> void:
	if anim_sprite == null:
		return
	anim_sprite.animation = &"sprite_orientation"
	anim_sprite.stop() # don't auto-play frames

	# convert [-pi, pi] into [0, 2pi), 8 sectors for each orientation sprite, wrap around w/ modulus
	var normalized_angle := fposmod(facing_angle, TAU)
	anim_sprite.frame = roundi(normalized_angle / (TAU / 8.0)) % 8

	# also rotate the held item
	held_item_slot.rotation = facing_angle


# helper, called in the player's movement controller and the AI chef's physics process func
func _update_facing(direction: Vector2, delta: float, turn_speed: float) -> void:
	if direction.length_squared() <= 0.0001:
		return

	var target_angle := Vector2.UP.angle_to(direction)
	facing_angle = lerp_angle(facing_angle, target_angle, 1.0 - exp(-turn_speed * delta))
	_update_sprite_orientation()

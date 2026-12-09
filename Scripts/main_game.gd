extends Node2D

# For interfacing with the main menu
const MAIN_MENU_SCENE := "res://Scenes/main_menu.tscn"

@export var player_count: int = 2
@export var is_tutorial: bool = false

@onready var ui: Node2D = $UserInterface
@onready var floor_tiles: TileMapLayer = $KitchenMap/FloorTiles
@onready var station_tiles: TileMapLayer = $KitchenMap/StationTiles
@onready var starting_items: Node2D = $StartingItems
@onready var station_manager: StationManager = $StationManager

# Variable Exports: the set(value) block will auto-signal whenever the var value is changed
@export var active_orders = false:
	set(value):
		active_orders = value
		orders_updated.emit(active_orders)

@export var money_earned = 0:
	set(value):
		money_earned = value
		money_updated.emit(money_earned)

@export var current_rating = 4.00:
	set(value):
		current_rating = value
		rating_updated.emit(current_rating)

@export var all_feedback = [["",""]]:
	set(value):
		all_feedback = value
		feedback_updated.emit(all_feedback)

@export var orders = [];
@export var context_menu = false
@export var gameOver = false
@export var quota = 200
@export var rating_failure = 1.0

const FOOD_SPAWNER_SCENE := preload("res://Scenes/food_spawner.tscn")
const TUTORIAL_MANAGER_SCRIPT := preload("res://Scripts/tutorial_manager.gd")

var tutorial_manager: Node = null
var _tutorial_dish: BowlPlate = null

# Signals
signal orders_updated(has_active_orders)
signal money_updated(new_amount)
signal rating_updated(rating_value)
signal feedback_updated(rating_value)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	# determine whether to spawn Player2 or not	
	if (player_count == 1 or is_tutorial) and has_node("Player2"):
		var p2 := $Player2
		remove_child(p2)
		p2.queue_free()

	# makes the game pausable, not implemented yet
	process_mode = Node.PROCESS_MODE_PAUSABLE

	# play the correct music based on if the tutorial was launched
	var active_music: AudioStreamPlayer = $TutorialMusic if is_tutorial else $GameMusic
	$GameMusic.stop()		# jic autoplay gets selected on again
	$TutorialMusic.stop()
	if active_music.stream is AudioStreamMP3:
		(active_music.stream as AudioStreamMP3).loop = true
	active_music.play()

	# signal connections for the UI
	money_updated.connect(ui._on_money_updated)
	orders_updated.connect(ui._on_orders_updated)
	rating_updated.connect(ui._on_rating_updated)
	feedback_updated.connect(ui._on_feedback_updated)
	
	# general ui setup
	if is_tutorial:
		quota = 100
	ui.total_amount = quota
	ui.tutorial_canvas.visible = is_tutorial
	ui.tutorial_vignette.visible = is_tutorial

	# if specified, enforce tutorial conditions
	if is_tutorial:
		$GameTimer.stop()
		ui.set_time_text("No Time Limit (Tutorial)")
		$OrderManager.enable_tutorial_mode()
		if has_node("FriendlyChef"):
			$FriendlyChef.set_tutorial_hidden(true)
		_prepare_tutorial_plates()

	# helper for tilemap setup (navigation, station init, placing items)
	_initialize_kitchen_map()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:

	# order manager calls
	money_earned = $OrderManager.current_money
	current_rating = $OrderManager.current_rating
	all_feedback = $OrderManager.mistake_history
	rating_updated.emit(current_rating)

	# only handle game over conditions if we're not in the tutorial
	if not is_tutorial:
		if current_rating < rating_failure and !gameOver:
			$GameTimer.stop()
		
		if !gameOver:
			ui._on_time_updated($GameTimer.time_left)
		if !gameOver and ($GameTimer.is_stopped() || $GameTimer.time_left<=0):
			gameOver = true
			var mistake_count := _get_mistake_count()
			if current_rating < rating_failure:
				ui.OnGameEnd(false, "Rating Too Low,\n Ensure Food Is To Eat Safe Next Time!", mistake_count)
			elif money_earned < quota:
				ui.OnGameEnd(false, "Gotta Earn More Money!", mistake_count)
			elif money_earned >= quota:
				ui.OnGameEnd(true, "Successful Work Day Chef!", mistake_count)
		

func _get_mistake_count() -> int:
	var count := 0
	for entry in $OrderManager.mistake_history:
		if entry is Array and entry.size() > 1:
			count += entry.size() - 1
	return count


# Sets up spawners, navigation for the friendly chef, station registration for StationManager,
# autocomputes what interaction points are reachable, and places the starting items
func _initialize_kitchen_map() -> void:

	# deferred instantiation to prevent errors
	await get_tree().process_frame

	# convert atlas spawner tiles on StationTiles into real FoodSpawner nodes
	var spawner_cells: Array[Vector2i] = []
	for cell in station_tiles.get_used_cells():
		var tile_data := station_tiles.get_cell_tile_data(cell)
		if tile_data == null:
			continue
		var is_spawner: bool = tile_data.get_custom_data("is_spawner")
		var item_id: int = tile_data.get_custom_data("food_item")
		if is_spawner and item_id >= 0:
			station_tiles.erase_cell(cell)
			spawner_cells.append(cell)
			var spawner := FOOD_SPAWNER_SCENE.instantiate() as FoodSpawner
			spawner.food_item = item_id as Food.Item
			spawner.preview_texture = Food.FOOD_TEXTURES.get(spawner.food_item, {}).get("raw_whole", null)
			spawner.position = station_tiles.map_to_local(cell)
			station_tiles.add_child(spawner)

	# keep erased spawner tile cells marked as blocked for neighbor InteractionPoints
	if floor_tiles.has_method("set_extra_blocked_cells"):
		floor_tiles.set_extra_blocked_cells(spawner_cells)

	# register stations, setup interaction points, and index countertops
	var countertops_by_cell: Dictionary[Vector2i, Countertop] = {}
	for station in station_tiles.get_children():
		if not (station is Node2D):
			continue
		station_manager.register_station(station)
		var ip := station.get_node_or_null("InteractionPoints")
		if ip != null and ip.has_method("compute_valid_points"):
			ip.compute_valid_points(floor_tiles)
		if station is Countertop:
			var cell := floor_tiles.local_to_map(floor_tiles.to_local(station.global_position))
			countertops_by_cell[cell] = station

	# auto sets up the friendly chef's navigation region based on colliders (layer 1)
	$FChefNavigationRegion.bake_navigation_polygon()

	_place_starting_items(countertops_by_cell)

	# invoke the tutorial manager if necessary
	if is_tutorial:
		tutorial_manager = TUTORIAL_MANAGER_SCRIPT.new()
		tutorial_manager.name = "TutorialManager"
		add_child(tutorial_manager)
		tutorial_manager.setup($Player, _tutorial_dish, ui, $OrderManager, $FriendlyChef, station_manager)


# Keeps only BowlPlate3 on the map during the tutorial
func _prepare_tutorial_plates() -> void:
	if starting_items == null:
		return
	for plate_name in ["BowlPlate1", "BowlPlate2"]:
		var plate := starting_items.get_node_or_null(plate_name)
		if plate != null:
			starting_items.remove_child(plate)
			plate.queue_free()
	_tutorial_dish = starting_items.get_node_or_null("BowlPlate3") as BowlPlate


# Places every item under the StartingItems node onto the countertop at its tile cell
func _place_starting_items(countertops_by_cell: Dictionary[Vector2i, Countertop]) -> void:
	if starting_items != null:
		for item in starting_items.get_children():
			if item is usable_object:
				var cell := floor_tiles.local_to_map(floor_tiles.to_local(item.global_position))
				var countertop := countertops_by_cell.get(cell) as Countertop
				if countertop != null:
					countertop.place_item(item)
				else:
					push_warning("Starting item '%s' at cell %s is not positioned on top of a countertop." % [item.name, str(cell)])


# Handles the 'ESC' keypress for returning to the main menu
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("exit_game"):
		_return_to_main_menu()


# Sends back to the main menu via filepath (prone to breaking but wtv)
func _return_to_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

extends Node2D

@onready var ui: Node2D = $UserInterface
@onready var floor_tiles: TileMapLayer = $KitchenMap/FloorTiles
@onready var station_tiles: TileMapLayer = $KitchenMap/StationTiles
@onready var starting_items: Node2D = $StartingItems
@onready var station_manager: StationManager = $StationManager

# Signals
signal orders_updated(has_active_orders)
signal money_updated(new_amount)
signal rating_updated(rating_value)
signal feedback_updated(rating_value)

# Variable Exports
# the set(value) block will auto-signal whenever the var value is changed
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

const RATING_FAILURE = 0.9
const FOOD_SPAWNER_SCENE := preload("res://Scenes/food_spawner.tscn")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	#makes the game pausable
	process_mode = Node.PROCESS_MODE_PAUSABLE

	# signal connections for the UI
	money_updated.connect(ui._on_money_updated)
	orders_updated.connect(ui._on_orders_updated)
	rating_updated.connect(ui._on_rating_updated)
	feedback_updated.connect(ui._on_feedback_updated)

	# signal to ui with the default values in here
	#money_updated.emit(money_earned)
	#orders_updated.emit(active_orders)
	#rating_updated.emit(current_rating)
	#feedback_updated.emit(all_feedback)

	# helper for tilemap setup
	_initialize_kitchen_map()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	money_earned = $OrderManager.current_money
	current_rating = $OrderManager.current_rating
	all_feedback = $OrderManager.mistake_history
	
	#if not all_feedback.is_empty():
		#feedback_updated.emit(all_feedback)
	
	rating_updated.emit(current_rating)
	if current_rating <= RATING_FAILURE and !gameOver:
		$GameTimer.stop()
	
	if !gameOver:
		ui._on_time_updated($GameTimer.time_left)
	if $GameTimer.is_stopped() || $GameTimer.time_left<=0:
		if !gameOver:
			gameOver = true
			if current_rating <= RATING_FAILURE:
				ui.OnGameEnd(false, "Rating Too Low, Ensure Food Is To Eat Safe Next Time!")
			elif money_earned < quota:
				ui.OnGameEnd(false, "Gotta Earn More Money!")
			elif money_earned >= quota:
				ui.OnGameEnd(true, "Successful Work Day Chef!")
			$GameTimer.wait_time = 5
			$GameTimer.start()
		else:
			get_tree().quit()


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


# quit game by pressing 'ESC', REMOVE FOR THE WEB EXPORT since it freezes the game instead.
# better implementation could be pausing or returning to the main menu
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("exit_game"):
		get_tree().quit()
	#if event.is_action_pressed("pause_game"):
		#print("paused pressed")
		#if !game_paused:
			#game_paused = true
		#else:
			#game_paused = false
		#get_tree().paused = game_paused

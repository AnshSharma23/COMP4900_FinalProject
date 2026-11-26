extends Node2D

@onready var ui: Node2D = $UserInterface

# Signals
signal orders_updated(has_active_orders)
signal money_updated(new_amount)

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

@export var orders = [];
@export var context_menu = false
@export var store_rating = 0

@export var gameOver = false
@export var quota = 200

# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	# signal connections for the UI
	money_updated.connect(ui._on_money_updated)
	orders_updated.connect(ui._on_orders_updated)

	# signal to ui with the default values in here
	money_updated.emit(money_earned)
	orders_updated.emit(active_orders)

	# place all the starting items on countertops
	_place_starting_items()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	money_earned = $OrderManager.current_money
	if !gameOver:
		ui._on_time_updated($GameTimer.time_left)
	if $GameTimer.is_stopped() || $GameTimer.time_left<=0:
		if !gameOver:
			gameOver = true
			ui.OnGameEnd(money_earned>=quota)
			$GameTimer.wait_time = 5
			$GameTimer.start()
		else:
			get_tree().quit()


# Allows quitting the game by pressing escape
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("exit_game"):
		get_tree().quit()


# Handles automatically placing items on countertops when the game starts
func _place_starting_items() -> void:
	$StandardCTopGroup1/CTop3.place_item($CuttingBoard2)
	$StandardCTopGroup1/CTop4.place_item($CuttingBoard1)
	$StandardCTopGroup2/CTop1.place_item($BowlPlate)
	$StandardCTopGroup2/CTop2.place_item($Chicken)
	$StandardCTopGroup2/CTop3.place_item($Lettuce)
	$StandardCTopGroup2/CTop4.place_item($Cheese)

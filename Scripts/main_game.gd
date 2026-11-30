extends Node2D

@onready var ui: Node2D = $UserInterface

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


# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	# signal connections for the UI
	money_updated.connect(ui._on_money_updated)
	orders_updated.connect(ui._on_orders_updated)
	rating_updated.connect(ui._on_rating_updated)
	feedback_updated.connect(ui._on_feedback_updated)

	# signal to ui with the default values in here
	money_updated.emit(money_earned)
	orders_updated.emit(active_orders)
	rating_updated.emit(current_rating)
	feedback_updated.emit(all_feedback)

	# place all the starting items on countertops
	_place_starting_items()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	money_earned = $OrderManager.current_money
	current_rating = $OrderManager.current_rating
	all_feedback = $OrderManager.mistake_history
	
	if !all_feedback.is_empty:
		feedback_updated.emit(all_feedback)
	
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


# quit game by pressing 'ESC', REMOVE FOR THE WEB EXPORT since it freezes the game instead
# better implementation could be returning to the main menu screen or pausing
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

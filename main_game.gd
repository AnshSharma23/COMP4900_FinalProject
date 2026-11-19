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


# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	# signal connections for the UI
	money_updated.connect(ui._on_money_updated)
	orders_updated.connect(ui._on_orders_updated)

	# signal to ui with the default values in here
	money_updated.emit(money_earned)
	orders_updated.emit(active_orders)

	# for testing, delete later
	money_earned = 100
	active_orders = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	money_earned = $OrderManager.current_money
	pass


# Allows quitting the game by pressing escape
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("exit_game"):
		get_tree().quit()

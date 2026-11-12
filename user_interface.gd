extends Node2D

@onready var game_root : Node2D = $'../../'
@onready var activeOrders = game_root.activeOrders
@onready var moneyEarned = game_root.moneyEarned

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_orders()
	check_money()
	pass

#Checks if there are orders for the player to tackle (hides UI if none)
func check_orders():
	activeOrders = game_root.activeOrders
	if activeOrders:
		$OrderInformation/Orders.visible = true
	else:
		$OrderInformation/Orders.visible = false
		
#Checks if there are orders for the player to tackle (hides UI if none)
func check_money():
	moneyEarned = game_root.moneyEarned
	$Stats/MoneyEarned.text = "Money Earned: $"+str(moneyEarned)
	
	
	

extends Node2D

const thermometerTime: float = 2.0

@onready var playerData = get_tree().get_first_node_in_group("player")
@onready var thermometerDisplay = $Thermometer/ThermometerControl
@onready var thermometerText = $Thermometer/ThermometerControl/Label

var checkingTemp: bool = false
var checkingFood: Food = null
var timer: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(playerData)
	playerData.LinkUI(self)

	# preset visibility so I can still see stuff in the inspector
	$GameOver/Label.visible = false
	thermometerDisplay.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if checkingTemp:
		if timer < thermometerTime:
			timer += delta
			DisplayTemp()
		else:
			HideThermometer()
	
func TriggerThermometer(food: Food):
	checkingTemp = true
	checkingFood = food
	DisplayTemp()
	thermometerDisplay.visible = true
	
func DisplayTemp():
	if checkingFood != null:
		thermometerText.text = str(checkingFood.temp) + "ºC"
	else:
		HideThermometer()
		
func HideThermometer():
	checkingFood = null
	checkingTemp = false
	timer = 0.0
	thermometerDisplay.visible = false
	

# Signal handler for the player's orders (hides UI if none)
func _on_orders_updated(has_active_orders: bool) -> void:
	if has_active_orders:
		$OrderInformation/Orders.visible = true
	else:
		$OrderInformation/Orders.visible = false

# Checks if there are orders for the player to tackle (hides UI if none)
func _on_money_updated(new_amount: int) -> void:
	$Stats/StatsVBox/MoneyEarned.text = "Money Earned: $" + str(new_amount)

func OnGameEnd(win:bool):
	$GameOver/Label.visible = true
	if win:
		$GameOver/Label.text = "You Win!"
	else:
		$GameOver/Label.text = "You Lose"
		
func _on_time_updated(time: float) -> void:
	$Stats/StatsVBox/LevelTime.text = "Time Remaining: " + str(snapped(time, 1))

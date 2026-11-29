extends Node2D

const thermometerTime: float = 2.0

@onready var playerData = get_tree().get_first_node_in_group("player")
@onready var thermometerDisplay = $Thermometer/ThermometerControl
@onready var thermometerText = $Thermometer/ThermometerControl/Label
@onready var rating_stars = $Stats/StatsVBox/Stars/Rating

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

#Signal handler for a recent meal submission's feedback
func _on_feedback_updated(feedback_array:Array):
	if !feedback_array.is_empty():
		var recent_feedback = feedback_array.get(feedback_array.size()-1)
		var feedback_info:String = "#"+str(feedback_array.size())+": " + str(recent_feedback.get(0))
		var index = 1
		while index < recent_feedback.size():
			feedback_info = feedback_info+"\n > "+str(recent_feedback.get(index))
			index +=1 
		$RecentFeedback/Feedback.text = feedback_info
	else:
		$RecentFeedback/Feedback.text = ""
	
#Signal handler for the player's rating
func _on_rating_updated(rating_value:float) -> void:
	var rating = (rating_value/5.00) * 100.0
	rating_stars.value = rating
	if rating_stars.value <= 20:
		rating_stars.modulate = Color(0.679, 0.2, 0.249, 1.0)
	elif rating_stars.value <= 40:
		rating_stars.modulate = Color(0.615, 0.325, 0.055, 1.0)
	elif rating_stars.value <= 60:
		rating_stars.modulate = Color(0.591, 0.515, 0.07, 1.0)
	elif rating_stars.value <= 80:
		rating_stars.modulate = Color(0.394, 0.449, 0.056, 1.0)
	else:
		rating_stars.modulate = Color(0.278, 0.424, 0.153, 1.0)

# Signal handler for the player's orders (hides UI if none)
func _on_orders_updated(has_active_orders: bool) -> void:
	if has_active_orders:
		$OrderInformation/Orders.visible = true
	else:
		$OrderInformation/Orders.visible = false

# Checks if there are orders for the player to tackle (hides UI if none)
func _on_money_updated(new_amount: int) -> void:
	$Stats/StatsVBox/MoneyEarned.text = "Money Earned: $" + str(new_amount)

func OnGameEnd(win:bool, rationale:String):
	$GameOver/Label.visible = true
	if win:
		$GameOver/Label.text = "You Win!\n" + rationale
	else:
		$GameOver/Label.text = "You Lose!\n" + rationale
		
func _on_time_updated(time: float) -> void:
	$Stats/StatsVBox/LevelTime.text = "Time Remaining: " + str(snapped(time, 1))

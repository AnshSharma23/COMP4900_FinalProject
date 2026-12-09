extends Node2D

const THERMOMETER_TIME: float = 2.0
const SUBMISSION_FEEDBACK_TIME: float = 12.0
const MEAL_ASSEMBLY_FEEDBACK_TIME: float = 5.0

@onready var thermometerDisplay = $Thermometer/ThermometerControl
@onready var thermometerText = $Thermometer/ThermometerControl/Label
@onready var rating_stars = $Stats/StatsVBox/Stars/Rating
@onready var tutorial_canvas: CanvasLayer = $TutorialMessages
@onready var tutorial_vignette: CanvasLayer = $TutorialVignette

var checkingTemp: bool = false
var checkingFood: Food = null
var timer: float = 0.0
var total_amount: int = 0;


# link the UI to players based on how many there are
func _ready() -> void:
	for player in get_tree().get_nodes_in_group("player"):
		player.LinkUI(self)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if checkingTemp:
		if timer < THERMOMETER_TIME:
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

func feedback_print(text_string:String, time:float):
	if text_string != "" && time > 0.0:
		$RecentFeedback.visible = true
		$RecentFeedback/Feedback.text = text_string
		$RecentFeedback/TextTimer.start(time)
	else:
		print("Can't Show Feedback")

func _on_text_timer_timeout() -> void:
	$RecentFeedback.visible = false

# Signal handler for a recent meal submission's feedback
func _on_feedback_updated(feedback_array:Array):
	if !feedback_array.is_empty():
		var recent_feedback = feedback_array.get(feedback_array.size()-1)
		var feedback_info:String = "#"+str(feedback_array.size())+": " + str(recent_feedback.get(0))
		var index = 1
		
		while index < recent_feedback.size()-1:
			feedback_info = feedback_info+"\n > "+str(recent_feedback.get(index))
			index +=1 
		feedback_info = feedback_info+"\n~~~~~~~\n"+str(recent_feedback.get(index))
		if $RecentFeedback/Feedback.text != feedback_info:
			print("feedback update")
			feedback_print(feedback_info, SUBMISSION_FEEDBACK_TIME)

# Signal handler for the player's rating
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
	$Stats/StatsVBox/MoneyEarned.text = "Money Earned: $" + str(new_amount) + "/" + str(total_amount)

func OnGameEnd(win:bool, rationale:String, mistake_count:int = 0):
	$GameOver/Label.visible = true
	$GameOver/ReturnPrompt.visible = true
	var mistake_text := "\nMistakes Made: " + str(mistake_count)
	if win:
		$GameOver/Label.text = "You Win!\n" + rationale + mistake_text
	else:
		$GameOver/Label.text = "You Lose!\n" + rationale + mistake_text
		
func _on_time_updated(time: float) -> void:
	$Stats/StatsVBox/LevelTime.text = "Time Remaining: " + str(snapped(time, 1))

func set_time_text(text: String) -> void:
	$Stats/StatsVBox/LevelTime.text = text

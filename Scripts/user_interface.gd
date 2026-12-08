extends Node2D

const thermometerTime: float = 2.0

const submissionFeedbackTime: float = 12.0
const mealAssemblyFeedbackTime: float = 5.0

#var s_c_chicken_t = str(Food.CHICKEN_CUT_SAFE_TEMP)
#var s_w_chicken_t = str(Food.CHICKEN_WHOLE_SAFE_TEMP)
#var s_c_pork_t = str(Food.BEEF_PORK_CUT_SAFE_TEMP)
#var s_w_pork_t = str(Food.BEEF_PORK_WHOLE_SAFE_TEMP)
#var s_pasta_t = str(Food.PASTA_SAFE_TEMP)
#var tomato_sauce_t = str(Food.TOMATO_SAUCE_OPTIMAL_TEMP)
#
#var cookbook_hide = true
#
#var cookbook_pages= []
#var current_page = 0

@onready var thermometerDisplay = $Thermometer/ThermometerControl
@onready var thermometerText = $Thermometer/ThermometerControl/Label
@onready var rating_stars = $Stats/StatsVBox/Stars/Rating
@onready var tutorial_canvas = $TutorialMessages

var checkingTemp: bool = false
var checkingFood: Food = null
var timer: float = 0.0
var total_amount: int = 0;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	# link the UI to players based on how many there are
	for player in get_tree().get_nodes_in_group("player"):
		player.LinkUI(self)
	
	## Can make a loop to automatically add the cookbook nodes to cookbook_pages later (HARDCODED)
	#cookbook_pages.append($Cookbook/Cookbook/Controls)
	#cookbook_pages.append($Cookbook/Cookbook/HowToPlay)
	#cookbook_pages.append($Cookbook/Cookbook/TemperatureSafety)
	#cookbook_pages.append($Cookbook/Cookbook/Conaminants)
	#cookbook_pages.append($Cookbook/Cookbook/CaesarSaladAssembly)
	#cookbook_pages.append($Cookbook/Cookbook/BanhMiAssembly)
	#cookbook_pages.append($Cookbook/Cookbook/PastaAssembly)
	#cookbook_pages.append($Cookbook/Cookbook/Mistakes)
	#cookbook_pages.append($Cookbook/Cookbook/CuttingBoards)
	#cookbook_pages.append($Cookbook/Cookbook/AiChef)
	#
	#for p in cookbook_pages:
		#p.visible = false
	#cookbook_pages.get(0).visible = true
	#
	## preset visibility so I can still see stuff in the inspector
	#$GameOver/Label.visible = false
	#thermometerDisplay.visible = false
	#
	##Set temperature strings
	#$Cookbook/Cookbook/TemperatureSafety/SafeTemps.text = "Safe To Eat Temperatures:
	#Cut Chicken Breast = "+s_c_chicken_t+"ºC
	#Whole Chicken Breast = "+s_w_chicken_t+"ºC
	#Cut Pork = "+s_w_pork_t+"ºC
	#Whole Pork Piece = "+s_w_pork_t+"ºC
	#Fresh Pasta (Eggs) = "+s_pasta_t+"ºC
	#\nCreating Optimal Tomato Sauce:
	#Tomato Sauce = "+tomato_sauce_t+"ºC"

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if checkingTemp:
		if timer < thermometerTime:
			timer += delta
			DisplayTemp()
		else:
			HideThermometer()
	
	#if Input.is_action_just_pressed("cookbook_toggle"):
		#cookbook_hide = !cookbook_hide
	#
	#if !cookbook_hide:
		#$Cookbook/Cookbook.offset.y = 0.0
	#else:
		#$Cookbook/Cookbook.offset.y = 245.0
	#
	#if Input.is_action_just_pressed("cookbook_forward"):
		#current_page = (current_page + 1) % cookbook_pages.size()
		#for p in cookbook_pages:
			#p.visible = false
		#cookbook_pages.get(current_page).visible = true
	#
	#if Input.is_action_just_pressed("cookbook_backward"):
		#current_page = (current_page - 1) % cookbook_pages.size()
		#if current_page < 0:
			#current_page = cookbook_pages.size() + current_page
		#print(current_page)
		#for p in cookbook_pages:
			#p.visible = false
		#cookbook_pages.get(current_page).visible = true
	#
	#$Cookbook/Cookbook/PageNum.text = "("+str(current_page+1)+"/"+str(cookbook_pages.size())+")"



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
	pass # Replace with function body.

#Signal handler for a recent meal submission's feedback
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
			feedback_print(feedback_info, submissionFeedbackTime)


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

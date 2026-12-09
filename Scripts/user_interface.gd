extends Node2D

signal thermometer_triggered(food: Food)

const THERMOMETER_TIME: float = 2.0
const SUBMISSION_FEEDBACK_TIME: float = 12.0
const MEAL_ASSEMBLY_FEEDBACK_TIME: float = 5.0
const TUTORIAL_MAX_FONT_SIZE: int = 36
const TUTORIAL_MIN_FONT_SIZE: int = 16

# Needed to properly show sprites in the text
const TUTORIAL_SPRITES := {
	"caesar_salad": { "texture": preload("res://assets/caesar_salad_plated.png"), "color": Color.WHITE },
	"cut_cheese": { "texture": preload("res://assets/cheese_cut.png"), "color": Color.WHITE },
	"whole_cheese": { "texture": preload("res://assets/cheese_whole.png"), "color": Color.WHITE },
	"dairy_board": { "texture": preload("res://assets/CuttingBoard.png"), "color": Color.WHITE_SMOKE },
	"dish": { "texture": preload("res://assets/plate.png"), "color": Color.WHITE },
	"cut_lettuce": { "texture": preload("res://assets/lettuce_chopped.png"), "color": Color.WHITE },
	"whole_lettuce": { "texture": preload("res://assets/lettuce_whole.png"), "color": Color.WHITE },
	"sink": { "texture": preload("res://assets/sink_clean.png"), "color": Color.WHITE },
	"produce_board": { "texture": preload("res://assets/CuttingBoard.png"), "color": Color.LIGHT_GREEN },
	"cut_cooked_chicken": { "texture": preload("res://assets/chicken_cooked_cut.png"), "color": Color.WHITE },
	"whole_raw_chicken": { "texture": preload("res://assets/chicken_raw_whole.png"), "color": Color.WHITE },
	"salmonella": { "texture": preload("res://assets/contaminated/salmonella.png"), "color": Color.WHITE },
	"stove": { "texture": preload("res://assets/stove_off.png"), "color": Color.WHITE },
	"cooked_meat_board": { "texture": preload("res://assets/CuttingBoard.png"), "color": Color.DARK_SALMON },
	"sharpener": { "texture": preload("res://assets/knife_sharpener.png"), "color": Color.WHITE },
	"submission_counter": { "texture": preload("res://assets/countertop_submission.png"), "color": Color.WHITE },
	"spray_bottle": { "texture": preload("res://assets/spray_bottle.png"), "color": Color.WHITE },
	"assistant_chef": { "texture": preload("res://assets/player_chef_down.png"), "color": Color(0.7764706, 1.0, 0.7529412, 1.0) },
	"trash": { "texture": preload("res://assets/trash_placeholder.png"), "color": Color.WHITE },
	"first_aid": { "texture": preload("res://assets/first_aid_kit.png"), "color": Color.WHITE },
}

@onready var thermometerDisplay = $Thermometer/ThermometerControl
@onready var thermometerText = $Thermometer/ThermometerControl/Label
@onready var rating_stars = $Stats/StatsVBox/Stars/Rating
@onready var tutorial_canvas: CanvasLayer = $TutorialMessages
@onready var tutorial_vignette: CanvasLayer = $TutorialVignette
@onready var tutorial_label: RichTextLabel = $TutorialMessages/TutorialStepMessage

var checkingTemp: bool = false
var checkingFood: Food = null
var timer: float = 0.0
var total_amount: int = 0;

# Needed for displaying tutorial messages properly 
var tutorial_token_regex: RegEx = null
var last_tutorial_template: String = ""
var last_tutorial_is_fallback: bool = false
var last_tutorial_extra_fallbacks: int = -1


# Setup regex for embedding sprites and link the UI to players based on how many there are
func _ready() -> void:
	tutorial_token_regex = RegEx.new()
	tutorial_token_regex.compile("\\[([a-z0-9_]+)\\]")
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
	timer = 0.0
	DisplayTemp()
	thermometerDisplay.visible = true
	thermometer_triggered.emit(food)
	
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
	$Stats/StatsVBox/MoneyEarned.text = "Money Earned: $" + str(new_amount) + " / $" + str(total_amount)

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


# Renders the prompt from the tutorial manager, handles sprite embedding and text sizing modularly (so I can adjust messages)
func set_tutorial_message(template: String, is_fallback: bool = false, extra_fallback_count: int = 0) -> void:

	# early exit if we're setting the same thing, needed cuz I have the shit in _process() instead of polling
	if (template == last_tutorial_template and is_fallback == last_tutorial_is_fallback
		and extra_fallback_count == last_tutorial_extra_fallbacks):
		return

	last_tutorial_template = template
	last_tutorial_is_fallback = is_fallback
	last_tutorial_extra_fallbacks = extra_fallback_count

	# init regex, any [...] part of the tutorial prompt is considered for sprite embeds
	if tutorial_token_regex == null:
		tutorial_token_regex = RegEx.new()
		tutorial_token_regex.compile("\\[([a-z0-9_]+)\\]")

	# text coloring based on if the step is sequential or fallback 
	var text_color := Color(1.0, 0.84, 0.56, 1.0) if is_fallback else Color.WHITE
	tutorial_label.add_theme_color_override("default_color", text_color)

	var max_h := tutorial_label.size.y if tutorial_label.size.y > 0.0 else 186.0
	var font_size := TUTORIAL_MAX_FONT_SIZE

	# STILL SUSCEPTIBLE TO OVERFLOWING, decreases font size until it fits in the rich text label
	while font_size >= TUTORIAL_MIN_FONT_SIZE:
		_render_tutorial_message_at_size(template, is_fallback, extra_fallback_count, font_size)
		if tutorial_label.get_content_height() <= int(max_h) - 4:
			break
		font_size -= 2


# Helper for the function above
func _render_tutorial_message_at_size(template: String, is_fallback: bool, extra_fallback_count: int, font_size: int) -> void:
	tutorial_label.add_theme_font_size_override("normal_font_size", font_size)
	tutorial_label.add_theme_constant_override("outline_size", clampi(int(round(font_size * 0.2)), 4, 8))
	var icon_size := maxi(16, int(round(font_size * 0.95)))

	tutorial_label.clear()

	# regex 
	var regex_index := 0
	for m in tutorial_token_regex.search_all(template):
		var regex_start := m.get_start()
		if regex_start > regex_index:
			tutorial_label.add_text(template.substr(regex_index, regex_start - regex_index))
		var token := m.get_string(1)
		if TUTORIAL_SPRITES.has(token):
			var entry: Dictionary = TUTORIAL_SPRITES[token]
			tutorial_label.add_image(entry["texture"], icon_size,
				icon_size, entry["color"], INLINE_ALIGNMENT_CENTER)
		# if we get here something went wrong
		else:
			tutorial_label.add_text(m.get_string(0))
		regex_index = m.get_end()

	if regex_index < template.length():
		tutorial_label.add_text(template.substr(regex_index))

	# handle the very frequent case where there are multiple fallback steps active
	if is_fallback and extra_fallback_count > 0:
		var suffix := "\n(+1 other issue to fix)" if extra_fallback_count == 1 else "\n(+%d other issues to fix)" % extra_fallback_count
		tutorial_label.push_font_size(maxi(14, font_size - 6))
		tutorial_label.push_color(Color(1.0, 0.68, 0.52, 1.0))
		tutorial_label.add_text(suffix)
		tutorial_label.pop()
		tutorial_label.pop()

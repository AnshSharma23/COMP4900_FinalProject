class_name Order extends Node2D

const caesar_salad_time = 120.0
const banh_mi_time = 180.0
const pasta_time = 160.0

var order:BowlPlate.Meal
var ingredients = []
var ingredients_strings = []

@onready var ui_title = $UI/MealTitle
@onready var ui_time = $UI/TimeMeasure
@onready var ui_ing1 = $UI/ING1
@onready var ui_ing2 = $UI/ING2
@onready var ui_ing3 = $UI/ING3
@onready var ui_ing4 = $UI/ING4
@onready var ui_ing5 = $UI/ING5
@onready var ui_gain = $UI/Gain

@onready var timer:Timer = $Timer


const cooked_cut_chicken = preload("res://assets/chicken_cooked_cut.png")
const cooked_cut_beef = preload("res://assets/beef_raw_whole.png")
const cooked_cut_pork = preload("res://assets/pork_raw_whole.png")
const cut_lettuce = preload("res://assets/lettuce_chopped.png")
const cut_carrot = preload("res://assets/carrot_whole.png")
const whole_tomato = preload("res://assets/tomato_whole.png")
const cut_cucumber = preload("res://assets/cucumber_whole.png")
const whole_bread = preload("res://assets/bread_whole.png")
const cooked_pasta = preload("res://assets/pasta_dry.png")
const cut_cheese = preload("res://assets/cheese_cut.png")



var order_type = "None"

var gain = 0
var tip = 1

var expired = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var nGenerator = RandomNumberGenerator.new()
	order = BowlPlate.Meal.NONE
	
	while order == BowlPlate.Meal.NONE || order == BowlPlate.Meal.RUINED:
		var n = (nGenerator.randi() % 3)
		if  n == 0:
			order  = BowlPlate.Meal.CaesarSalad
			
			var CookedChicken = Food.Item.Chicken
			var Lettuce = Food.Item.Lettuce
			var Cheese = Food.Item.Cheese
			
			ingredients.append(CookedChicken)
			ingredients.append(Lettuce)
			ingredients.append(Cheese)
			
			ingredients_strings.append("Cut & Cooked Chicken")
			ingredients_strings.append("Cut Lettuce")
			ingredients_strings.append("Cut Cheese")
			
			order_type = "Caesar Salad"
			
			gain = 40
			
			ui_ing1.texture = cut_lettuce
			ui_ing1.visible = true
			
			ui_ing1.texture = cooked_cut_chicken
			ui_ing2.visible = true
			
			ui_ing3.texture = cut_cheese
			ui_ing3.visible = true
			
			ui_ing4.visible = false
			
			ui_ing5.visible = false
			
			
			timer.wait_time = caesar_salad_time
			timer.start()
			
		elif n == 1:
			order  = BowlPlate.Meal.BanhMi
			
			var CookedPork = Food.Item.Pork
			var Carrot = Food.Item.Carrot
			var Cucumber = Food.Item.Cucumber
			var Bread = Food.Item.Bread
			
			ingredients.append(CookedPork)
			ingredients.append(Carrot)
			ingredients.append(Cucumber)
			ingredients.append(Bread)
			
			ingredients_strings.append("Cut & Cooked Pork")
			ingredients_strings.append("Carrot")
			ingredients_strings.append("Cucumber")
			ingredients_strings.append("Bread")
			
			order_type = "Banh Mi"
			
			gain = 50
			
			
			ui_ing1.texture = whole_bread
			ui_ing1.visible = true
			
			ui_ing2.texture = cut_cucumber
			ui_ing2.visible = true
			
			ui_ing3.texture = cut_carrot
			ui_ing3.visible = true
			
			ui_ing4.texture = cooked_cut_pork
			ui_ing4.visible = true
			
			ui_ing5.visible = false
			
			
			timer.wait_time = banh_mi_time
			timer.start()
			
		elif n == 2:
			order  = BowlPlate.Meal.Pasta
			
			var CookedPasta = Food.Item.Pasta
			var Tomato = Food.Item.Tomato
			
			ingredients.append(CookedPasta)
			ingredients.append(Tomato)
			
			ingredients_strings.append("Cooked Pasta")
			ingredients_strings.append("Tomato Sauce")
			
			order_type = "Pasta"
			
			gain = 45
			
			
			ui_ing1.texture = cooked_pasta
			ui_ing1.visible = true
			
			ui_ing2.texture = whole_tomato
			ui_ing2.visible = true
			
			ui_ing3.visible = false
			
			ui_ing4.visible = false
			
			ui_ing5.visible = false
			
			timer.wait_time = pasta_time
			timer.start()
		ui_title.text = order_type


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	update_interface_time_bar()
	ui_gain.text = "+ $"+str(get_gain())+ "  x"+str(tip)+" TIP"
	pass 

func get_gain() -> int:
	if timer.time_left > (timer.wait_time*4)/5:
		tip = 2
	elif timer.time_left > (timer.wait_time*3)/5:
		tip = 1.8
	elif timer.time_left > (timer.wait_time*2)/5:
		tip = 1.5
	elif timer.time_left > (timer.wait_time*1)/5:
		tip = 1.2
	else:
		tip = 1
	return gain * tip;

func get_effecieny() -> float:
	if timer.time_left >= (timer.wait_time*4)/5:
		return 5.00
	elif timer.time_left >= (timer.wait_time*3)/5:
		return 4.00
	elif timer.time_left >= (timer.wait_time*2)/5:
		return 3.00
	elif timer.time_left >= (timer.wait_time*1)/5:
		return 2.00
	else:
		return 1.00

func update_interface_time_bar():
	if order == BowlPlate.Meal.CaesarSalad:
		ui_time.value = (timer.time_left/caesar_salad_time) * 100
	elif order == BowlPlate.Meal.BanhMi:
		ui_time.value = (timer.time_left/banh_mi_time) * 100
	elif order == BowlPlate.Meal.Pasta:
		ui_time.value = (timer.time_left/pasta_time) * 100
	
	if ui_time.value <= 20:
		ui_time.modulate = Color(0.679, 0.2, 0.249, 1.0)
	elif ui_time.value <= 40:
		ui_time.modulate = Color(0.615, 0.325, 0.055, 1.0)
	elif ui_time.value <= 60:
		ui_time.modulate = Color(0.591, 0.515, 0.07, 1.0)
	elif ui_time.value <= 80:
		ui_time.modulate = Color(0.394, 0.449, 0.056, 1.0)
	else:
		ui_time.modulate = Color(0.278, 0.424, 0.153, 1.0)



func check_expired() -> bool:
	return expired

func _on_order_timer_timeout() -> void:
	expired = true

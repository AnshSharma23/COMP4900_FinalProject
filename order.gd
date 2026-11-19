extends Node2D
class_name Order

const caesar_salad_time = 120.0
const banh_mi_time = 180.0
const pasta_time = 160.0

var order:BowlPlate.Meal
var ingredients = []
var ingredients_strings = []

@onready var timer:Timer = $Timer

var order_type = "None"

var gain = 0

var expired = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var nGenerator = RandomNumberGenerator.new()
	order = BowlPlate.Meal.NONE
	
	while order == BowlPlate.Meal.NONE || order == BowlPlate.Meal.RUINED:
		var n = (nGenerator.randi() % 1)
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
			
			timer.wait_time = banh_mi_time
			timer.start()
			
		elif n == 3:
			order  = BowlPlate.Meal.Pasta
			
			var CookedPasta = Food.Item.Pasta
			var Tomato = Food.Item.Tomato
			
			ingredients.append(CookedPasta)
			ingredients.append(Tomato)
			
			ingredients_strings.append("Cooked Pasta")
			ingredients_strings.append("Tomato Sauce")
			
			order_type = "Pasta"
			
			gain = 45
			
			timer.wait_time = pasta_time
			timer.start()
			
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass 

func get_gain()->int:
	if timer.time_left > timer.wait_time/2:
		return gain * 2
	return gain;

func check_expired() -> bool:
	return expired


func _on_order_timer_timeout() -> void:
	expired = true
	pass # Replace with function body.

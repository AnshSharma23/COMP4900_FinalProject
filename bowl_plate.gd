extends ContainerHolder
class_name BowlPlate

enum Meal {NONE, RUINED, PROGRESSING, CaesarSalad, BanhMi, Pasta}
var meal_type; 
var completed:bool = false;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	meal_type = Meal.NONE;
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func check_meal():
	check_CaesarSalad();
	check_BanhMi();
	check_Pasta();
	
func check_CaesarSalad() -> bool:
	if held_food.contains(Food.Item.Chicken) && held_food.contains(Food.Item.Lettuce) && held_food.contains(Food.Item.Cheese) && held_food.size() == 3:
		meal_type = Meal.CaesarSalad;
		completed = true;
		return true;
	return false;

func check_BanhMi() -> bool:
	var cut_pork = false
	var cooked_pork = false
	
	var bread = false

	var washed_carrot = false
	var cut_carrot = false
	
	var washed_cucumber = false
	var cut_cucumber = false
	
	var washed_tomato = false
	var cooked_tomato = false
	
	var cooked_pasta = false
	
	for f:Food in held_food:
		if f.item == Food.Item.Tomato:
			if f.cooked:
				cooked_tomato = true;
				if meal_type == Meal.NONE || meal_type == Meal.Pasta:
					meal_type = Meal.Pasta;
				else:
					meal_type = Meal.RUINED;
		if f.item == Food.Item.Pasta:
			if f.cooked:
				cooked_pasta = true;
				if meal_type == Meal.NONE || meal_type == Meal.Pasta:
					meal_type = Meal.Pasta;
				else:
					meal_type = Meal.RUINED;
		
			
		if cooked_tomato && cooked_pasta && held_food.size() == 2 && meal_type == Meal.Pasta:
			completed = true;
			return true;
	return false

func check_Pasta() -> bool:
	var cooked_tomato = false
	var cooked_pasta = false
	
	for f:Food in held_food:
		if f.item == Food.Item.Tomato:
			if f.cooked:
				cooked_tomato = true;
				if meal_type == Meal.NONE || meal_type == Meal.Pasta:
					meal_type = Meal.Pasta;
				else:
					meal_type = Meal.RUINED;
		
		if f.item == Food.Item.Pasta:
			if f.cooked:
				cooked_pasta = true;
				if meal_type == Meal.NONE || meal_type == Meal.Pasta:
					meal_type = Meal.Pasta;
				else:
					meal_type = Meal.RUINED;
		
			
		if cooked_tomato && cooked_pasta && held_food.size() == 2 && meal_type == Meal.Pasta:
			completed = true;
			return true;
		
	return false;

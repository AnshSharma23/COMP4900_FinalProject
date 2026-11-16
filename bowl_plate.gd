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
	check_contaminated()
	check_meal()
	pass

func check_meal():
	check_CaesarSalad();
	check_BanhMi();
	check_Pasta();
	
func check_CaesarSalad() -> bool:
	#var washed_lettuce = false
	var cut_lettuce = false
	
	#var cooked_chicken = false
	var cut_chicken = false
	
	var cut_cheese = false
	
	for f:Food in held_item:
		if f.item == Food.Item.Chicken:
			if f.cut:
				cut_chicken = true;
				if meal_type == Meal.NONE || meal_type == Meal.CaesarSalad:
					meal_type = Meal.CaesarSalad;
				else:
					meal_type = Meal.RUINED;
		
		if f.item == Food.Item.Cheese:
			if f.cut:
				cut_cheese = true;
				if meal_type == Meal.NONE || meal_type == Meal.CaesarSalad:
					meal_type = Meal.CaesarSalad;
				else:
					meal_type = Meal.RUINED;
					
		if f.item == Food.Item.Lettuce:
			if f.cut:
				cut_lettuce = true;
				if meal_type == Meal.NONE || meal_type == Meal.CaesarSalad:
					meal_type = Meal.CaesarSalad;
				else:
					meal_type = Meal.RUINED;
		
			
	if cut_lettuce && cut_chicken && cut_cheese && held_item.size() == 3 && meal_type == Meal.CaesarSalad:
		completed = true;
		return true;
	if meal_type == Meal.CaesarSalad:
		return true
	else:
		return false;
	
	#if held_item.contains(Food.Item.Chicken) && held_item.contains(Food.Item.Lettuce) && held_item.contains(Food.Item.Cheese) && held_item.size() == 3:
		#meal_type = Meal.CaesarSalad;
		#completed = true;
		#return true;
	#return false;

func check_BanhMi() -> bool:
	var cut_pork = false
	#var cooked_pork = false

	var bread = false
	
	#var washed_carrot = false
	var cut_carrot = false
	
	#var washed_cucumber = false
	var cut_cucumber = false
	
	for f:Food in held_item:
		if f.item == Food.Item.Pork:
			if f.cut:
				#cooked_pork = true;
				cut_pork = true;
				
				if meal_type == Meal.NONE || meal_type == Meal.BanhMi:
					meal_type = Meal.BanhMi;
				else:
					meal_type = Meal.RUINED;
		if f.item == Food.Item.Carrot:
			if f.washed && f.cut:
				#washed_carrot = true
				cut_carrot = true;
				
				if meal_type == Meal.NONE || meal_type == Meal.BanhMi:
					meal_type = Meal.BanhMi;
				else:
					meal_type = Meal.RUINED;

		if f.item == Food.Item.Cucumber:
			if f.washed && f.cut:
				#washed_cucumber = true
				cut_cucumber = true;
				
				if meal_type == Meal.NONE || meal_type == Meal.BanhMi:
					meal_type = Meal.BanhMi;
				else:
					meal_type = Meal.RUINED;
		
		if f.item == Food.Item.Bread:
				if meal_type == Meal.NONE || meal_type == Meal.BanhMi:
					meal_type = Meal.BanhMi;
				else:
					meal_type = Meal.RUINED;
		
			
	if cut_pork && cut_cucumber && cut_carrot && bread & meal_type == Meal.BanhMi && held_item.size() == 4:
		completed = true;
		return true;
		
	if meal_type == Meal.BanhMi:
		return true
	else:
		return false;

func check_Pasta() -> bool:
	var cooked_tomato = false
	var cooked_pasta = false
	
	for f:Food in held_item:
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
		
			
	if cooked_tomato && cooked_pasta && held_item.size() == 2 && meal_type == Meal.Pasta:
		completed = true;
		return true;
		
	if meal_type == Meal.Pasta:
		return true
	else:
		return false;

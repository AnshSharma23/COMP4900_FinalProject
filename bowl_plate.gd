class_name BowlPlate extends ContainerHolder


enum Meal {NONE, RUINED, CaesarSalad, BanhMi, Pasta}
var meal_type : Meal
var completed:bool = false;

var safe_meal = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	$ObjectSprite/Pasta/component_pasta.visible = false
	$ObjectSprite/Pasta/component_tomato.visible = false
	
	$ObjectSprite/CaesarSalad/component_lettuce.visible = false
	$ObjectSprite/CaesarSalad/component_chicken.visible = false
	$ObjectSprite/CaesarSalad/component_cheese.visible = false
	
	$ObjectSprite/BahnMi/component_bread.visible = false
	$ObjectSprite/BahnMi/component_pork.visible = false
	$ObjectSprite/BahnMi/component_cucumber.visible = false
	$ObjectSprite/BahnMi/component_carrot.visible = false
	
	$ObjectSprite/MealRuined/component_ruined.visible = false
	
	$ObjectSprite/CaesarSalad/component_full.visible = false
	
	meal_type = Meal.NONE;
	
	super._ready()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_contaminated()
	check_meal()
	if meal_type == Meal.RUINED:
		$ObjectSprite/Pasta/component_pasta.visible = false
		$ObjectSprite/Pasta/component_tomato.visible = false

		$ObjectSprite/CaesarSalad/component_lettuce.visible = false
		$ObjectSprite/CaesarSalad/component_chicken.visible = false
		$ObjectSprite/CaesarSalad/component_cheese.visible = false

		$ObjectSprite/BahnMi/component_bread.visible = false
		$ObjectSprite/BahnMi/component_pork.visible = false
		$ObjectSprite/BahnMi/component_cucumber.visible = false
		$ObjectSprite/BahnMi/component_carrot.visible = false
		
		$ObjectSprite/CaesarSalad/component_full.visible = false
	
		
		$ObjectSprite/MealRuined/component_ruined.visible = true
	
	else:
		$ObjectSprite/MealRuined/component_ruined.visible = false
	
	if completed:
		check_safe_to_eat_meal()
	
	super._process(delta)
	pass
	
func clear_food():
	#clear all the food from the list
	$ObjectSprite/Pasta/component_pasta.visible = false
	$ObjectSprite/Pasta/component_tomato.visible = false
	
	$ObjectSprite/CaesarSalad/component_lettuce.visible = false
	$ObjectSprite/CaesarSalad/component_chicken.visible = false
	$ObjectSprite/CaesarSalad/component_cheese.visible = false
	
	$ObjectSprite/BahnMi/component_bread.visible = false
	$ObjectSprite/BahnMi/component_pork.visible = false
	$ObjectSprite/BahnMi/component_cucumber.visible = false
	$ObjectSprite/BahnMi/component_carrot.visible = false
	
	$ObjectSprite/MealRuined/component_ruined.visible = false
	
	$ObjectSprite/CaesarSalad/component_full.visible = false
	
	completed = false
	meal_type = Meal.NONE;
	
	super.container_dirty()
	
	super.clear_food()

func check_safe_to_eat_meal() -> bool:
	for f in held_item:
		if f is Food:
			var food_item = f as Food
			if !food_item.safe_to_eat:
				return false
		else:
			return false
	
	safe_meal = true
	return true;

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
					$ObjectSprite/CaesarSalad/component_chicken.visible = true
					if !f.cooked:
						$ObjectSprite/CaesarSalad/component_chicken.modulate = Color.HOT_PINK
					else:
						$ObjectSprite/CaesarSalad/component_chicken.modulate = Color(0.898, 0.647, 0.518)
						
			else:
				meal_type = Meal.RUINED;
		
		if f.item == Food.Item.Cheese:
			if f.cut:
				cut_cheese = true;
				if meal_type == Meal.NONE || meal_type == Meal.CaesarSalad:
					meal_type = Meal.CaesarSalad;
					$ObjectSprite/CaesarSalad/component_cheese.modulate = Color(0.839, 0.816, 0.537)
					$ObjectSprite/CaesarSalad/component_cheese.visible = true
					
			else:
				meal_type = Meal.RUINED;
					
		if f.item == Food.Item.Lettuce:
			if f.cut:
				cut_lettuce = true;
				if meal_type == Meal.NONE || meal_type == Meal.CaesarSalad:
					meal_type = Meal.CaesarSalad;
					$ObjectSprite/CaesarSalad/component_lettuce.visible = true
					if !f.washed:
						$ObjectSprite/CaesarSalad/component_lettuce.modulate = Color.DARK_OLIVE_GREEN
					else:
						$ObjectSprite/CaesarSalad/component_lettuce.modulate = Color(0.529, 0.808, 0.216)
					
			else:
				meal_type = Meal.RUINED;
		
			
	if cut_lettuce && cut_chicken && cut_cheese && held_item.size() == 3 && meal_type == Meal.CaesarSalad:
		completed = true;
		
		$ObjectSprite/CaesarSalad/component_lettuce.visible = false
		$ObjectSprite/CaesarSalad/component_chicken.visible = false
		$ObjectSprite/CaesarSalad/component_cheese.visible = false
		$ObjectSprite/CaesarSalad/component_full.visible = true
		
		return true;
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
					$ObjectSprite/BahnMi/component_pork.visible = true
					if !f.cooked:
						$ObjectSprite/BahnMi/component_pork.modulate = Color.HOT_PINK
					
				else:
					meal_type = Meal.RUINED;
		if f.item == Food.Item.Carrot:
			if f.washed && f.cut:
				#washed_carrot = true
				cut_carrot = true;
				
				if meal_type == Meal.NONE || meal_type == Meal.BanhMi:
					meal_type = Meal.BanhMi;
					$ObjectSprite/BahnMi/component_carrot.visible = true
					if !f.washed:
						$ObjectSprite/BahnMi/component_carrot.modulate = Color.CHOCOLATE
							
				else:
					meal_type = Meal.RUINED;

		if f.item == Food.Item.Cucumber:
			if f.washed && f.cut:
				#washed_cucumber = true
				cut_cucumber = true;
				
				if meal_type == Meal.NONE || meal_type == Meal.BanhMi:
					meal_type = Meal.BanhMi;
					$ObjectSprite/BahnMi/component_cucumber.visible = true
					if !f.washed:
						$ObjectSprite/BahnMi/component_cucumber.modulate = Color.DARK_OLIVE_GREEN
						
				else:
					meal_type = Meal.RUINED;
		
		if f.item == Food.Item.Bread:
				if meal_type == Meal.NONE || meal_type == Meal.BanhMi:
					meal_type = Meal.BanhMi;
					$ObjectSprite/BahnMi/component_bread.visible = true
					
				else:
					meal_type = Meal.RUINED;
		
			
	if cut_pork && cut_cucumber && cut_carrot && bread & meal_type == Meal.BanhMi && held_item.size() == 4:
		completed = true;
		return true;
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
					$ObjectSprite/Pasta/component_tomato.visible = true
				else:
					meal_type = Meal.RUINED;
		
		if f.item == Food.Item.Pasta:
			if f.cooked:
				cooked_pasta = true;
				if meal_type == Meal.NONE || meal_type == Meal.Pasta:
					meal_type = Meal.Pasta;
					$ObjectSprite/Pasta/component_pasta.visible = true
					#if !f.cooked:
						#$ObjectSprite/Pasta/component_pasta.modulate = Color.DARK_GOLDENROD
					
				else:
					meal_type = Meal.RUINED;
		
			
	if cooked_tomato && cooked_pasta && held_item.size() == 2 && meal_type == Meal.Pasta:
		completed = true;
		return true;
		
	else:
		return false;

# helper to make the trash work
func clear_plate() -> void:
	for food in held_item:
		if is_instance_valid(food):
			food.queue_free()
	held_item.clear()

	meal_type = Meal.NONE
	completed = false
	safe_meal = false

	var components := [
		$ObjectSprite/Pasta/component_pasta,
		$ObjectSprite/Pasta/component_tomato,
		$ObjectSprite/CaesarSalad/component_lettuce,
		$ObjectSprite/CaesarSalad/component_chicken,
		$ObjectSprite/CaesarSalad/component_cheese,
		$ObjectSprite/BahnMi/component_bread,
		$ObjectSprite/BahnMi/component_pork,
		$ObjectSprite/BahnMi/component_cucumber,
		$ObjectSprite/BahnMi/component_carrot,
	]
	for comp in components:
		comp.visible = false
		comp.modulate = Color.WHITE
	clear_food()
	

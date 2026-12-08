class_name BowlPlate extends ContainerHolder


enum Meal {NONE, RUINED, CaesarSalad, BanhMi, Pasta}
var meal_type : Meal
var completed:bool = false;

var burnt_item = false
var undercooked_chicken = false
var undercooked_pork = false

var last_added_food_item:Food = null
var already_ruined = false
var last_item_default_texture

var safe_meal = false

var ownedBy = null

var meal_name = ""
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	last_item_default_texture = $ObjectSprite/MealRuined/component_item.texture
	meal_type = Meal.NONE;
	super._ready()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_contaminated()
	check_meal()
	if burnt_item:
		$ObjectSprite/BurntBits.visible = true
	else:
		$ObjectSprite/BurntBits.visible = false
		
	if meal_type == Meal.RUINED:
		meal_name = "Ruined Meal"
		$ObjectSprite/MealRuined/component_ruined.visible = true
		if already_ruined == false:
			#clear_food()
			#state_clean()
			$ObjectSprite/MealRuined/component_item.texture = last_added_food_item.get_sprite()
			$ObjectSprite/MealRuined/component_item.visible = true
			already_ruined = true
		
	elif meal_type == Meal.CaesarSalad:
		meal_name = "Caesar Salad"
	elif meal_type == Meal.BanhMi:
		meal_name = "Banh Mi"
	elif meal_type == Meal.Pasta:
		meal_name = "Pasta"
	else:
		meal_name = "Empty PLate"
		
	if completed:
		check_safe_to_eat_meal()
	
	super._process(delta)
	pass
	
func AssignPlate(chef: Chef):
	if ownedBy != null:
		print("plate owned by " + ownedBy.name + " stolen by " + chef.name)
	if ownedBy != chef && ownedBy != null:
		ownedBy.PlateStolen()
	ownedBy = chef
	
func clear_food():
	#clear all the food from the list
	$ObjectSprite/Pasta/component_pasta.visible = false
	$ObjectSprite/Pasta/component_tomato.visible = false
	
	$ObjectSprite/CaesarSalad/component_lettuce.visible = false
	$ObjectSprite/CaesarSalad/component_chicken.visible = false
	$ObjectSprite/CaesarSalad/component_cheese.visible = false
	
	$ObjectSprite/BanhMi/component_bread.visible = false
	$ObjectSprite/BanhMi/component_pork.visible = false
	$ObjectSprite/BanhMi/component_cucumber.visible = false
	$ObjectSprite/BanhMi/component_carrot.visible = false
	
	$ObjectSprite/MealRuined/component_ruined.visible = false
	$ObjectSprite/MealRuined/component_item.visible = false
	$ObjectSprite/MealRuined/component_item.texture = last_item_default_texture
	already_ruined = false
	
	$ObjectSprite/CaesarSalad/component_full.visible = false
	$ObjectSprite/Pasta/component_full.visible = false
	$ObjectSprite/BanhMi/component_full.visible = false
	
	burnt_item = false
	completed = false
	undercooked_chicken = false
	undercooked_pork = false
	meal_type = Meal.NONE;
	
	super.container_dirty()

func check_safe_to_eat_meal() -> bool:
	for f in held_item:
		if f is Food:
			var food_item = f as Food
			if !food_item.check_safe_to_eat():
				#print(food_item.item)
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
						undercooked_chicken = true
					elif f.burnt:
						$ObjectSprite/CaesarSalad/component_chicken.modulate = Color.BLACK
						burnt_item = true
					else:
						$ObjectSprite/CaesarSalad/component_chicken.modulate = Color(0.898, 0.647, 0.518)
				else:
					meal_type = Meal.RUINED;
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
			else:
				meal_type = Meal.RUINED;
		
			if meal_type == Meal.CaesarSalad && !((f.item == Food.Item.Lettuce) || (f.item == Food.Item.Chicken) || (f.item == Food.Item.Cheese)):
				meal_type = Meal.RUINED;
		
			
	if cut_lettuce && cut_chicken && cut_cheese && meal_type == Meal.CaesarSalad:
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
					$ObjectSprite/BanhMi/component_pork.visible = true
					if !f.cooked:
						$ObjectSprite/BanhMi/component_pork.modulate = Color.HOT_PINK
						undercooked_pork = true
					elif f.burnt:
						$ObjectSprite/BanhMi/component_pork.modulate = Color.BLACK
						burnt_item = true
					else:
						$ObjectSprite/BanhMi/component_pork.modulate = Color(0.82, 0.62, 0.549)
				else:
					meal_type = Meal.RUINED
			else:
				meal_type = Meal.RUINED;

		if f.item == Food.Item.Carrot:
			if f.cut:
				#washed_carrot = true
				cut_carrot = true;
				
				if meal_type == Meal.NONE || meal_type == Meal.BanhMi:
					meal_type = Meal.BanhMi;
					$ObjectSprite/BanhMi/component_carrot.visible = true
					if !f.washed:
						$ObjectSprite/BanhMi/component_carrot.modulate = Color.CHOCOLATE
					else:
						$ObjectSprite/BanhMi/component_carrot.modulate = Color(0.788, 0.447, 0.106)
				else:
					meal_type = Meal.RUINED;
			else:
				meal_type = Meal.RUINED;

		if f.item == Food.Item.Cucumber:
			if f.cut:
				#washed_cucumber = true
				cut_cucumber = true;
				
				if meal_type == Meal.NONE || meal_type == Meal.BanhMi:
					meal_type = Meal.BanhMi;
					$ObjectSprite/BanhMi/component_cucumber.visible = true
					if !f.washed:
						$ObjectSprite/BanhMi/component_cucumber.modulate = Color.DARK_OLIVE_GREEN
					else:
						$ObjectSprite/BanhMi/component_cucumber.modulate = Color(0.439, 0.612, 0.059)
				else:
					meal_type = Meal.RUINED;
			else:
				meal_type = Meal.RUINED;
		
		if f.item == Food.Item.Bread:
				bread = true
				if meal_type == Meal.NONE || meal_type == Meal.BanhMi:
					meal_type = Meal.BanhMi;
					$ObjectSprite/BanhMi/component_bread.visible = true
					$ObjectSprite/BanhMi/component_bread.modulate = Color(0.639, 0.525, 0.357)
				else:
					meal_type = Meal.RUINED;
		
		if meal_type == Meal.BanhMi && !((f.item == Food.Item.Pork) || (f.item == Food.Item.Carrot) || (f.item == Food.Item.Cucumber) || (f.item == Food.Item.Bread)):
				meal_type = Meal.RUINED;
		
			
	if cut_pork && cut_cucumber && cut_carrot && bread && meal_type == Meal.BanhMi:
		completed = true;
		$ObjectSprite/BanhMi/component_bread.visible = false
		$ObjectSprite/BanhMi/component_carrot.visible = false
		$ObjectSprite/BanhMi/component_cucumber.visible = false
		$ObjectSprite/BanhMi/component_pork.visible = false
		$ObjectSprite/BanhMi/component_full.visible = true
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
					if f.cooked:
						$ObjectSprite/Pasta/component_tomato.visible = true
						$ObjectSprite/Pasta/component_tomato.modulate = Color(0.624, 0.204, 0.161)
					elif f.burnt:
						$ObjectSprite/Pasta/component_tomato.modulate = Color.BLACK
						burnt_item = true
				else:
					meal_type = Meal.RUINED;
			else:
				meal_type = Meal.RUINED;
		
		if f.item == Food.Item.Pasta:
			if f.cooked:
				cooked_pasta = true;
				if meal_type == Meal.NONE || meal_type == Meal.Pasta:
					meal_type = Meal.Pasta;
					$ObjectSprite/Pasta/component_pasta.visible = true
					if !f.cooked:
						$ObjectSprite/Pasta/component_pasta.modulate = Color.DARK_GOLDENROD
					elif f.burnt:
						$ObjectSprite/Pasta/component_pasta.modulate = Color.BLACK
						burnt_item = true
					else:
						$ObjectSprite/Pasta/component_pasta.modulate = Color(0.824, 0.733, 0.298)
				else:
					meal_type = Meal.RUINED;
			else:
				meal_type = Meal.RUINED;
		
		if meal_type == Meal.Pasta && !((f.item == Food.Item.Pasta) || (f.item == Food.Item.Tomato)):
			meal_type = Meal.RUINED;
	
	if cooked_tomato && cooked_pasta && meal_type == Meal.Pasta:
		completed = true;
		$ObjectSprite/Pasta/component_pasta.visible = false
		$ObjectSprite/Pasta/component_tomato.visible = false
		$ObjectSprite/Pasta/component_full.visible = true
		return true;
		
	else:
		return false;

#Overrides the parent method
func add_item(i: usable_object):
	if i is Food:
		var f = i as Food
		last_added_food_item = f
	return super.add_item(i)

# helper to make the trash work
func clear_plate() -> void:
	for food in held_item:
		if is_instance_valid(food):
			food.queue_free()
	held_item.clear()

	meal_type = Meal.NONE
	completed = false
	safe_meal = false
	burnt_item = false
	undercooked_chicken = false
	undercooked_pork = false

	var components := [
		$ObjectSprite/Pasta/component_pasta,
		$ObjectSprite/Pasta/component_tomato,
		$ObjectSprite/CaesarSalad/component_lettuce,
		$ObjectSprite/CaesarSalad/component_chicken,
		$ObjectSprite/CaesarSalad/component_cheese,
		$ObjectSprite/BanhMi/component_bread,
		$ObjectSprite/BanhMi/component_pork,
		$ObjectSprite/BanhMi/component_cucumber,
		$ObjectSprite/BanhMi/component_carrot,
	]
	for comp in components:
		comp.visible = false
		comp.modulate = Color.WHITE
	clear_food()
	

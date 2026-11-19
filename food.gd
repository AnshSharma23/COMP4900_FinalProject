extends usable_object
class_name Food;

const FRIDGE_TEMP = 0
const CHICKEN_WHOLE_SAFE_TEMP = 74.0
const CHICKEN_CUT_SAFE_TEMP = 78.0
const BEEF_PORK_WHOLE_SAFE_TEMP = 63.0
const BEEF_PORK_CUT_SAFE_TEMP = 71.0 #Technically ground
const PASTA_SAFE_TEMP = 71.0 
const TOMATO_SAUCE_OPTIMAL_TEMP = 88.0
 
enum FoodTypes {Vegetable, Dairy, Meat, Grain};

enum Item {Chicken, Beef, Pork, 
Lettuce, Bell_Pepper, Carrot, Tomato, Cucumber,
Bread, Tortilla, Pasta,
Cheese, Cream};

@export var item: Item
var food_type: FoodTypes

var washable = false
var cuttable = false
var cookable = false

var cut= false
var cooked = false
var washed = false

var temp = 0; #CELSIUS

#MIGHT KEEP, MIGHT NOT
var rest_timer = 3; #MINUTES
var rested = false

var safe_to_eat = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	initialize_food()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_safe_to_eat()
	pass

func checked_washed():
	if clean_level >= 1:
		washed = true;
		
	else:
		washed = false

func check_safe_to_eat():
	check_cooked_temps()
	check_bacteria()
	if item == Item.Chicken:
		if !contaminated && cooked:
			safe_to_eat = true
		else:
			safe_to_eat = false
		
	elif item == Item.Beef:
		if !contaminated  && cooked:
			safe_to_eat = true
		else:
			safe_to_eat = false
			
	elif item == Item.Pork:
		if !contaminated  && cooked:
			safe_to_eat = true
		else:
			safe_to_eat = false
			
	elif item == Item.Lettuce || item == Item.Bell_Pepper || item == Item.Carrot || item == Item.Tomato || item == Item.Cucumber:
		if !contaminated:# && clean_level == 1:
			safe_to_eat = true
		else:
			safe_to_eat = false
			
	elif item == Item.Bread || item == Item.Tortilla || Item.Cheese || Item.Cream:
		if !contaminated:
			safe_to_eat = true
		else:
			safe_to_eat = false
			
	elif item == Item.Pasta:
		if !contaminated && cooked:
			safe_to_eat = true
		else:
			safe_to_eat = false

func cross_salmonella():
	salmonella = true
	contaminated = true
	$ObjectSprite/Contaminated/salmonella.visible = true

func cross_ecoli():
	e_coli = true
	contaminated = true
	$ObjectSprite/Contaminated/e_coli.visible = true

func wash_cleanable() -> bool:
	if item == Item.Chicken || item == Item.Beef || item == Item.Pork || (salmonella || e_coli || contaminated):
		return false
	else:
		return true

#CUT value functions
func food_cut():
	cut = true
	$ObjectSprite/CUT.visible = true

func food_is_cut() ->bool:
	return cut

#CLEAN_LEVEL value functions
func food_wash():
	if wash_cleanable() && washable:
		clean_level = 1
		washed = true

func food_dirty(clean_input:float = 0):
	clean_level = clean_input
	washed = false

func food_is_clean() -> bool:
	if clean_level == 1 && washed:
		return true
	else:
		return false

#TEMP value functions
func food_set_temp(temp_input: float):
	temp = temp_input
	check_cooked_temps()

func food_increment_temp(value = 0.1):
	food_set_temp(temp + value)
	check_cooked_temps()

func food_decrement_temp(value = 0.1):
	food_set_temp(temp - value)

func food_get_temp() -> float:
	return temp

#CONTAMINATED value functions
func food_contaminate():
	contaminated = true

func food_decontaminate():
	contaminated = false


func check_cooked_temps():
	if item == Item.Chicken && cut && temp >= CHICKEN_CUT_SAFE_TEMP:
		cooked = true
		
	elif item == Item.Chicken && !cut && temp >= CHICKEN_WHOLE_SAFE_TEMP:
		cooked = true
	
	elif (item == Item.Beef || item == Item.Pork) && cut && temp >= BEEF_PORK_CUT_SAFE_TEMP:
		cooked = true
	
	elif (item == Item.Beef || item == Item.Pork) && !cut && temp >= BEEF_PORK_WHOLE_SAFE_TEMP:
		cooked = true
	
	elif item == Item.Pasta && temp >= PASTA_SAFE_TEMP:
		cooked = true
	
	elif item == Item.Pasta && temp >= TOMATO_SAUCE_OPTIMAL_TEMP:
		cooked = true
	
	check_bacteria()
	
	if cooked:
		$ObjectSprite/COOK.visible = true
		#print("cooked food")
	
func check_bacteria():
	if cut && temp >= CHICKEN_CUT_SAFE_TEMP:
		salmonella = false
		$ObjectSprite/Contaminated/salmonella.visible = false

	if !cut && temp >= CHICKEN_WHOLE_SAFE_TEMP:
		salmonella = false
		$ObjectSprite/Contaminated/salmonella.visible = false
		
	if cut && temp >= BEEF_PORK_CUT_SAFE_TEMP:
		e_coli = false
		$ObjectSprite/Contaminated/e_coli.visible = false

	if !cut && temp >= BEEF_PORK_WHOLE_SAFE_TEMP:
		e_coli = false
		$ObjectSprite/Contaminated/e_coli.visible = false
	
	if !(salmonella || e_coli):
		contaminated = false


func initialize_food():
	cut = false
	cooked = false
	temp = FRIDGE_TEMP
	$ObjectSprite/CUT.visible = false
	$ObjectSprite/COOK.visible = false
	$ObjectSprite/Contaminated/salmonella.visible = false
	$ObjectSprite/Contaminated/e_coli.visible = false
	
	
	if item == Item.Chicken:
		#washable = false;
		cuttable = true
		cookable = true
		
		salmonella = true
		$ObjectSprite/Contaminated/salmonella.visible = true
		contaminated = true
		
	elif item == Item.Beef:
		#washable = false;
		cuttable = true
		cookable = true

		e_coli = true
		$ObjectSprite/Contaminated/e_coli.visible = true
		contaminated = true
		
	elif item == Item.Pork:
		#washable = false
		cuttable = true
		cookable = true
		
		e_coli = true
		$ObjectSprite/Contaminated/e_coli.visible = true
		contaminated = true
		
	elif item == Item.Lettuce:
		washable = true
		cuttable = true
		cookable = false
		
		clean_level = 0
		washed = false
		contaminated = false
		contaminated = false
		
	elif item == Item.Bell_Pepper:
		washable = true
		cuttable = true
		#cookable = true
		
		clean_level = 0
		washed = false
		contaminated = false
		
	elif item == Item.Carrot:
		washable = true
		cuttable = true
		#cookable = true
		
		clean_level = 0
		washed = false
		contaminated = false
		
	elif item == Item.Tomato:
		washable = true
		cuttable = true
		cookable = true
		
		clean_level = 0
		washed = false
		contaminated = false
		
	elif item == Item.Cucumber:
		washable = true
		cuttable = true
		cookable = false
		
		clean_level = 0
		washed = false
		contaminated = false
	
	elif item == Item.Bread:
		washable = false
		cuttable = true
		cookable = true
		
		cut = false
		clean_level = 1
		contaminated = false
		
	elif item == Item.Tortilla:
		washable = false
		cuttable = true
		cookable = true
		
		clean_level = 1
		contaminated = false
		
	elif item == Item.Pasta:
		washable = false
		cuttable = false
		cookable = true
		
		clean_level = 0
		
	elif item == Item.Cheese:
		washable = false
		cuttable = true
		cookable = true
		
		clean_level = 1
		contaminated = false
		
	elif item == Item.Cream:
		washable = false
		cuttable = false
		cookable = true
		
		clean_level = 1
		contaminated = false

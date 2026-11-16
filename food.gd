extends usable_object
class_name Food;

const FRIDGE_TEMP = 0
const CHICKEN_WHOLE_SAFE_TEMP = 74.0
const CHICKEN_CUT_SAFE_TEMP = 78.0
const BEEF_PORK_WHOLE_SAFE_TEMP = 63.0
const BEEF_PORK_CUT_SAFE_TEMP = 71.0 #Technically ground
const PASTA_SAFE_TEMP = 71.0 #Technically ground
 
enum FoodTypes {Vegetable, Dairy, Meat, Grain};

enum Item {Chicken, Beef, Pork, 
Lettuce, Bell_Pepper, Carrot, Tomato, Cucumber,
Bread, Tortilla, Pasta,
Cheese, Cream};

@export var item: Item;
var food_type: FoodTypes;

var washable = false;
var cuttable = false;
var cookable = false;

var salmonella = false;
var e_coli = false;


var cut= false;
var cooked = false;

var temp = 0; #CELSIUS

#MIGHT KEEP, MIGHT NOT
var rest_timer = 3; #MINUTES
var rested = false;

var safe_to_eat = false;


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	initialize_food();
	check_safe_to_eat();
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func check_safe_to_eat():
	check_bacteria();
	if item == Item.Chicken:
		if !contaminated && !cut:
			safe_to_eat = true;
		else:
			safe_to_eat = false
		
	elif item == Item.Beef:
		if !contaminated  && cooked:
			safe_to_eat = true;
		else:
			safe_to_eat = false

	elif item == Item.Pork:
		if !contaminated  && cooked:
			safe_to_eat = true;
		else:
			safe_to_eat = false
	elif item == Item.Lettuce || item == Item.Bell_Pepper || item == Item.Carrot || item == Item.Tomato || item == Item.Cucumber:
		if !contaminated && clean_level == 1:
			safe_to_eat = true;
		else:
			safe_to_eat = false

	elif item == Item.Bread && item == Item.Tortilla && Item.Cheese && Item.Cream:
		if !contaminated:
			safe_to_eat = true;
		else:
			safe_to_eat = false
	elif item == Item.Pasta:
		if !contaminated && cooked:
			safe_to_eat = true;
		else:
			safe_to_eat = false;


#CUT value functions
func food_cut():
	cut = true;

func food_is_cut() ->bool:
	return cut;

#CLEAN_LEVEL value functions
func food_wash():
	clean_level = 1;

func food_dirty(clean_input:float = 0):
	clean_level = clean_input;

func food_is_clean() -> bool:
	if clean_level == 1:
		return true;
	else:
		return false;

#TEMP value functions
func food_set_temp(temp_input: float):
	temp = temp_input;
	check_cooked_temps();

func food_increment_temp():
	food_set_temp(temp + 0.1);

func food_decrement_temp():
	food_set_temp(temp - 0.1);

func food_get_temp() -> float:
	return temp;

#CONTAMINATED value functions
func food_contaminate():
	contaminated = true;

func food_decontaminate():
	contaminated = false;


func check_cooked_temps():
	if item == Item.Chicken && cut && temp == CHICKEN_CUT_SAFE_TEMP:
		cooked = true
		
	if item == Item.Chicken && !cut && temp == CHICKEN_WHOLE_SAFE_TEMP:
		cooked = true
	
	if (item == Item.Beef || item == Item.Pork) && cut && temp == BEEF_PORK_CUT_SAFE_TEMP:
		cooked = true
	
	if (item == Item.Beef || item == Item.Pork) && !cut && temp == BEEF_PORK_WHOLE_SAFE_TEMP:
		cooked = true
	
func check_bacteria():
	if cut && temp == CHICKEN_CUT_SAFE_TEMP:
		salmonella = false;
	if !cut && temp == CHICKEN_WHOLE_SAFE_TEMP:
		salmonella = false;
	if cut && temp == BEEF_PORK_CUT_SAFE_TEMP:
		e_coli = false;
	if !cut && temp == BEEF_PORK_WHOLE_SAFE_TEMP:
		e_coli = false;
	
	if !(salmonella || e_coli):
		contaminated = false;


func initialize_food():
	if item == Item.Chicken:
		#washable = false;
		cuttable = true;
		cookable = true;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		salmonella = true;
		temp = FRIDGE_TEMP;
	elif item == Item.Beef:
		#washable = false;
		cuttable = true;
		cookable = true;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		e_coli = true;
		temp = FRIDGE_TEMP;
	elif item == Item.Pork:
		#washable = false;
		cuttable = true;
		cookable = true;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		e_coli = true;
		temp = FRIDGE_TEMP;
	elif item == Item.Lettuce:
		washable = true;
		cuttable = true;
		cookable = false;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		contaminated = false;
		temp = FRIDGE_TEMP;
	elif item == Item.Bell_Pepper:
		washable = true;
		cuttable = true;
		cookable = true;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		contaminated = false;
		temp = FRIDGE_TEMP;
	elif item == Item.Carrot:
		washable = false;
		cuttable = true;
		cookable = true;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		contaminated = false;
		temp = FRIDGE_TEMP;
	elif item == Item.Tomato:
		washable = true;
		cuttable = true;
		cookable = true;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		contaminated = false;
		temp = FRIDGE_TEMP;
	elif item == Item.Cucumber:
		washable = true;
		cuttable = true;
		cookable = true;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		contaminated = false;
		temp = FRIDGE_TEMP;
	elif item == Item.Bread:
		washable = false;
		cuttable = true;
		cookable = true;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		contaminated = false;
		temp = FRIDGE_TEMP;
	elif item == Item.Tortilla:
		washable = false;
		cuttable = true;
		cookable = true;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		contaminated = false;
		temp = FRIDGE_TEMP;
	elif item == Item.Pasta:
		washable = false;
		cuttable = true;
		cookable = true;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		contaminated = false;
		temp = FRIDGE_TEMP;
	elif item == Item.Cheese:
		washable = false;
		cuttable = true;
		cookable = true;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		contaminated = false;
		temp = FRIDGE_TEMP;
	elif item == Item.Cream:
		washable = false;
		cuttable = true;
		cookable = true;
		
		cut = false;
		cooked = false;
		clean_level = 0;
		contaminated = false;
		temp = FRIDGE_TEMP;

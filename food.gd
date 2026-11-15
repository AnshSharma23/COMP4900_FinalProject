extends usable_object
class_name Food;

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

var cut= false;
var cooked = false;

var temp = 0;

var safe_to_eat = false;


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if item == Item.Chicken:
		cut = false;
		cooked = false;
		clean_level = 0;
		temp = 0;
	elif item == Item.Beef:
		cut = false;
		cooked = false;
		clean_level = 0;
		temp = 0;
	elif item == Item.Pork:
		temp = 0;
	elif item == Item.Lettuce:
		temp = 0
	elif item == Item.Bell_Pepper:
		temp = 0;
	elif item == Item.Carrot:
		temp = 0
	elif item == Item.Tomato:
		temp = 0;
	elif item == Item.Carrot:
		temp = 0
	elif item == Item.Cucumber:
		temp = 0
	elif item == Item.Bread:
		temp = 0
	elif item == Item.Tortilla:
		temp = 0;
	elif item == Item.Pasta:
		temp = 0
	elif item == Item.Cheese:
		temp = 0;
	elif item == Item.Cream:
		temp = 0
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

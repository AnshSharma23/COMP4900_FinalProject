extends usable_object
class_name ContainerHolder

@export var held_food = [];


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func add_food(f:Food):
	#Add food to list
	held_food.append(f);
	
	if(f.contaminated):
		state_contaminated(true);

func clear_food():
	#clear all the food from the list
	held_food.clear();


func state_contaminated(state:bool):
	contaminated = state;

func state_clean(clean_level:int):
	contaminated = clean_level;

func container_wash():
	state_contaminated(1);

func container_disinfect():
	state_contaminated(false);

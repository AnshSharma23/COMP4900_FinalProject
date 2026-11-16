extends usable_object
class_name ContainerHolder

@export var held_item = [];


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_food(f:Food):
	#Add food to list
	held_item.append(f);
	
	if(f.contaminated):
		state_contaminated(true);

func clear_food():
	#clear all the food from the list
	held_item.clear();

func check_contaminated():
	for f:Food in held_item:
		if f.salmonella:
			$ObjectSprite/Contaminated/salmonella.visible = true
			state_contaminated(true)
		if f.e_coli:
			$ObjectSprite/Contaminated/e_coli.visible = true
			state_contaminated(true)

	if !contaminated:
		$ObjectSprite/Contaminated/salmonella.visible = false
		$ObjectSprite/Contaminated/e_coli.visible = false

func state_contaminated(state:bool):
	contaminated = state;

func state_clean(clean_level:int):
	contaminated = clean_level;

func container_wash():
	state_contaminated(1);

func container_disinfect():
	state_contaminated(false);

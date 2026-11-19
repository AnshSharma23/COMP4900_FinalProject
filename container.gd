class_name ContainerHolder extends usable_object


@export var held_item = [];


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	check_contaminated()
	super._ready()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	pass

func add_food(f:Food):
	#Add food to list
	held_item.append(f);
	
	if(f.contaminated):
		state_contaminated(true);
	
	if salmonella:
		f.cross_salmonella()
	
	if e_coli:
		f.cross_ecoli()

func clear_food():
	#clear all the food from the list
	held_item.clear();

func check_contaminated():
	for f:Food in held_item:
		if f.salmonella:
			salmonella = true
			$ObjectSprite/Contaminated/salmonella.visible = true
			state_contaminated(true)
		
		if f.e_coli:
			e_coli = true
			$ObjectSprite/Contaminated/e_coli.visible = true
			state_contaminated(true)

	if !contaminated:
		$ObjectSprite/Contaminated/salmonella.visible = false
		$ObjectSprite/Contaminated/e_coli.visible = false

func state_contaminated(state:bool):
	contaminated = state;

func state_clean(clean_level_input:int):
	clean_level = clean_level_input;

func container_dirty(dirty_value:float = 0.0):
	clean_level = dirty_value

func container_wash():
	state_contaminated(1);

func container_disinfect():
	state_contaminated(false);

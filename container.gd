class_name ContainerHolder extends usable_object

@export var held_item = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	check_contaminated()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)


func add_food(f:Food):
	#Add food to list
	held_item.append(f);
	
	if f.contaminated: state_contaminated(true);

	if f.salmonella: salmonella = true
	if f.e_coli: e_coli = true
	if f.floor_debris: floor_debris = true

	if salmonella: f.cross_salmonella()
	if e_coli: f.cross_ecoli()
	if floor_debris: f.cross_floor_debris()
	
	check_contaminated()

#clear all the food from the list
func clear_food():
	held_item.clear()

func contaminate_floor_debris() -> void:
	super.contaminate_floor_debris()
	for f in held_item:
		if f is usable_object:
			f.contaminate_floor_debris()

func check_contaminated():
	for f in held_item:
		if f is usable_object:
			if f.salmonella:
				salmonella = true
				state_contaminated(true)
			if f.e_coli:
				e_coli = true
				state_contaminated(true)
			if f.floor_debris:
				container_dirty(0.0)
				floor_debris = true
				state_contaminated(true)

	var sal_node = get_node_or_null("ObjectSprite/Contaminated/salmonella")
	var ecoli_node = get_node_or_null("ObjectSprite/Contaminated/e_coli")
	var debris_node = get_node_or_null("ObjectSprite/Contaminated/floor_debris")
	
	if sal_node: sal_node.visible = salmonella
	if ecoli_node: ecoli_node.visible = e_coli
	if debris_node: debris_node.visible = floor_debris

func state_contaminated(state:bool):
	contaminated = state

func state_clean(clean_level_input:float = 1.0):
	clean_level = clean_level_input

func container_dirty(dirty_value:float = 0.0):
	clean_level = dirty_value
	floor_debris = true
	contaminated = true

func container_wash():
	floor_debris = false
	state_clean()
	check_contaminated()
	
func container_disinfect():
	salmonella = false
	e_coli = false
	floor_debris = false
	$ObjectSprite/Contaminated/salmonella.visible = false
	$ObjectSprite/Contaminated/floor_debris.visible = false
	$ObjectSprite/Contaminated/e_coli.visible = false
	state_clean()
	state_contaminated(false)
	check_contaminated()

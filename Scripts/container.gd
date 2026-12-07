class_name ContainerHolder extends usable_object

@export var held_item: Array[usable_object] = []
@export var capacity = 1

@onready var interactionPoints = $InteractionPoints

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	if interactionPoints != null:
		interactionPoints.station = self
	for item in held_item:
		if is_instance_valid(item):
			item.container = self

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	for f in held_item:
		if is_instance_valid(f) and f is usable_object and not (f is BowlPlate):
			# Contaminate self
			if f.salmonella: self.salmonella = true
			if f.e_coli: self.e_coli = true
			if f.floor_debris: self.floor_debris = true
			if f.blood: self.blood = true
	
	for f in held_item:
		if is_instance_valid(f) and f is usable_object:
			# Contaminate held objects
			if self.salmonella: f.salmonella = true
			if self.e_coli: f.e_coli = true
			if self.floor_debris:
				container_dirty(0.0)
				f.floor_debris = true
			if self.blood: f.blood = true

func add_item(i: usable_object):
	# changed from <= to <, was letting multiple items be added to a container
	if held_item.size() < capacity:
		held_item.append(i)
		return true
	return false

func remove_item() -> usable_object:
	print("removing")
	if held_item.is_empty():
		print("empty")
		return null

	var item := held_item.pop_at(0) as usable_object
	if item:
		item.container = null
		if item.get_parent() == self:
			remove_child(item)
		
	print(item.name + " removed from " + name)
	return item

func state_clean(clean_level_input:float = 1.0):
	floor_debris = false
	clean_level = clean_level_input

func container_dirty(dirty_value:float = 0.0):
	clean_level = dirty_value
	floor_debris = true

func container_wash():
	floor_debris = false
	salmonella = false
	e_coli = false
	blood = false
	state_clean()
	
func container_disinfect():
	salmonella = false
	e_coli = false
	floor_debris = false
	blood = false
	state_clean()

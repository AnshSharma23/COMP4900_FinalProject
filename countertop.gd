class_name Countertop extends ContainerHolder

func _ready() -> void:
	movable_item = false
	super._ready()

func _process(delta: float) -> void:
	check_contaminated()
	super._process(delta)

func can_place_item(item: usable_object) -> bool:
	return held_item.is_empty() and item != null

func can_remove_item() -> bool:
	return not held_item.is_empty()

func get_placed_item() -> usable_object:
	if held_item.is_empty():
		return null
	return held_item[0] as usable_object

func place_item(item: usable_object) -> void:
	if not can_place_item(item):
		return

	held_item.append(item)

	if item.get_parent():
		item.get_parent().remove_child(item)
	add_child(item)

	# compensate for the countertop's 0.2 scale and draw above the counter surface
	item.position = Vector2.ZERO
	item.scale = Vector2.ONE / scale
	item.z_index = 2
	var col = item.get_node_or_null("CollisionShape2D")
	if col:
		col.disabled = true

	#_cross_contaminate(item)
	#check_contaminated()


func remove_item() -> usable_object:
	if not can_remove_item():
		return null
	var item := held_item.pop_at(0) as usable_object
	if item and item.get_parent() == self:
		remove_child(item)
	return item


func _cross_contaminate(item: usable_object) -> void:
	
	# handle an item cross contaminating the countertop
	if item.salmonella:
		salmonella = true
		state_contaminated(true)
	if item.e_coli:
		e_coli = true
		state_contaminated(true)
	if item.floor_debris:
		floor_debris = true
		state_contaminated(true)

	# handle the countertop cross contaminating an item
	if item is Food:
		var food_item := item as Food
		if salmonella:
			food_item.cross_salmonella()
		if e_coli:
			food_item.cross_ecoli()
		if floor_debris:
			food_item.cross_floor_debris()
	elif item is ContainerHolder:
		var holder := item as ContainerHolder
		if salmonella:
			holder.salmonella = true
			holder.state_contaminated(true)
		if e_coli:
			holder.e_coli = true
			holder.state_contaminated(true)
		if floor_debris:
			holder.contaminate_floor_debris()
		holder.check_contaminated()

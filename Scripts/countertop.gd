class_name Countertop extends ContainerHolder

func _ready() -> void:
	super._ready()
	if %StationManager != null:
		print(%StationManager.name)
		%StationManager.AddCounter(self)

func _process(delta: float) -> void:
	super._process(delta)

func place_item(item: usable_object) -> bool:
	if not held_item.is_empty():
		return false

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

	return true

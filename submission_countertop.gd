class_name SubmissionCountertop extends Countertop

const SUBMISSION_DELAY := 0.5
var is_submitting := false

func can_place_item(item: usable_object) -> bool:
	if is_submitting or not held_item.is_empty():
		return false
	return item is BowlPlate and not (item as BowlPlate).held_item.is_empty()

func can_remove_item() -> bool:
	return not is_submitting and not held_item.is_empty()

func place_item(item: usable_object) -> void:
	if not can_place_item(item):
		return
	super.place_item(item)
	_process_submission(item as BowlPlate)

func _process_submission(plate: BowlPlate) -> void:
	is_submitting = true
	await get_tree().create_timer(SUBMISSION_DELAY).timeout

	if not is_instance_valid(plate):
		is_submitting = false
		return

	var order_manager = get_tree().get_first_node_in_group("order_manager")
	if order_manager and order_manager.has_method("check_order_submission"):
		order_manager.check_order_submission(plate)

	# Clear the plate after processing (matching TrashCan behavior)
	plate.clear_plate()
	is_submitting = false

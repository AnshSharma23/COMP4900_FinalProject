class_name SubmissionCountertop extends Countertop

const SUBMISSION_DELAY := 0.5
var is_submitting := false

func place_item(item: usable_object) -> bool:
	if is_submitting or not held_item.is_empty():
		return false

	super.place_item(item)
	if item is BowlPlate and item.held_item.is_empty():
		return false
	_process_submission(item as BowlPlate)
	return true
	
func remove_item() -> usable_object:
	if not is_submitting:
		return super.remove_item()
	return null
	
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

class_name CameraController extends Camera2D

# tune these in the inspector for a diff camera feel
@export var default_zoom: float = 2.2
@export var min_zoom: float = 1.4
@export var zoom_smoothing: float = 2.0
@export var player_padding: Vector2 = Vector2(200.0, 160.0)


func _ready() -> void:
	zoom = Vector2(default_zoom, default_zoom)
	call_deferred("_set_initial_position")


func _process(delta: float) -> void:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty(): # error check
		return

	var target_pos: Vector2
	var target_zoom: float = default_zoom

	# get camera position and zoom based on player count
	if players.size() == 1:
		target_pos = players[0].global_position
	elif players.size() == 2:
		var p1_pos: Vector2 = players[0].global_position
		var p2_pos: Vector2 = players[1].global_position
		target_pos = (p1_pos + p2_pos) * 0.5	# midpoint between both players
		target_zoom = _get_2p_zoom(p1_pos, p2_pos)
	else:
		push_error("More than 2 players exist! Camera cannot properly move/zoom.")

	global_position = target_pos	# smoothed automatically since Camera2D alr has that set up
	var zoom_vector := Vector2(target_zoom, target_zoom)
	zoom = zoom.lerp(zoom_vector, 1.0 - exp(-zoom_smoothing * delta))	# smoothed zooming


# Compute the zoom we need to have both players on screen with padding
func _get_2p_zoom(p1: Vector2, p2: Vector2) -> float:
	var viewport_size := get_viewport_rect().size 				# handles window resizes
	var new_width := absf(p1.x - p2.x) + player_padding.x * 2.0
	var new_height := absf(p1.y - p2.y) + player_padding.y * 2.0

	var zoom_x := viewport_size.x / new_width
	var zoom_y := viewport_size.y / new_height

	return clampf(minf(zoom_x, zoom_y), min_zoom, default_zoom) # don't zoom too far in or out


# Ensure the camera starts at the proper position
func _set_initial_position() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if players.size() == 1:
		global_position = players[0].global_position
	elif players.size() == 2:
		global_position = (players[0].global_position + players[1].global_position) * 0.5
	else:
		push_error("More than 2 players exist! Camera cannot setup properly.")
	reset_smoothing()

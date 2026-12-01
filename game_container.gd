extends Node2D

var game_scene = preload("res://Scenes/main_game.tscn")
var game_paused = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var game = game_scene.instantiate()
	get_tree().root.add_child(game)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# quit game by pressing 'ESC', REMOVE FOR THE WEB EXPORT since it freezes the game instead.
# better implementation could be pausing or returning to the main menu
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("exit_game"):
		get_tree().quit()
	if event.is_action_pressed("pause_game"):
		print("paused pressed")
		if !game_paused:
			game_paused = true
		else:
			game_paused = false
		get_tree().paused = game_paused

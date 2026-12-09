class_name MainMenu extends Control

const MAIN_GAME_SCENE := preload("res://Scenes/main_game.tscn")

@onready var title: Label = $Title
@onready var bg_sprite: Sprite2D = $BackgroundSprite

const TITLE_SWAY_ANGLE := deg_to_rad(3.0)
const TITLE_SCALE_CHANGE := 0.05
const TITLE_SWAY_SPEED := 1.2 # tune this however
const TITLE_SCALE_SPEED := 0.65 # tune this however

const BG_OFFSET := 48.0
const BG_MOVE_SPEED := 0.7 # tune this however
var bg_original_x := 0.0

var elapsed_time := 0.0


# Setup for dynamic menu elements
func _ready() -> void:
	title.pivot_offset = title.size / 2.0
	bg_original_x = bg_sprite.position.x


# Dynamic menu effect stuff
func _process(delta: float) -> void:
	elapsed_time += delta

	# title rotation
	var title_sway_lerp := 0.5 * (sin(elapsed_time * TITLE_SWAY_SPEED) + 1.0)
	title.rotation = lerpf(-TITLE_SWAY_ANGLE, TITLE_SWAY_ANGLE, title_sway_lerp)

	# title scaling
	var title_scale_lerp := 0.5 * (sin(elapsed_time * TITLE_SCALE_SPEED) + 1.0)
	var lerp_scale := lerpf((1.0 - TITLE_SCALE_CHANGE), (1.0 + TITLE_SCALE_CHANGE), title_scale_lerp)
	title.scale = Vector2(lerp_scale, lerp_scale)

	# background left/right translation
	var bg_lerp := 0.5 * (sin(elapsed_time * BG_MOVE_SPEED) + 1.0)
	bg_sprite.position.x = lerpf(bg_original_x + BG_OFFSET, bg_original_x - BG_OFFSET, bg_lerp)


# tutorial button signal
func _on_start_game_tutorial() -> void:
	_launch_main_game(1, true)

# 1p button signal
func _on_start_game_1p() -> void:
	_launch_main_game(1)

# 2p button signal
func _on_start_game_2p() -> void:
	_launch_main_game(2)

# Initializes the main game scene with a given number of players
func _launch_main_game(players: int, tutorial_flag: bool = false) -> void:
	var game := MAIN_GAME_SCENE.instantiate()
	game.player_count = players
	game.is_tutorial = tutorial_flag

	# make main game the current scene
	var tree := get_tree()
	tree.root.add_child(game)
	tree.current_scene.queue_free()
	tree.current_scene = game

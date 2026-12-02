class_name SprayBottle extends usable_object


func _ready() -> void:
	pass

# Spray bottle should never get dirty
func _process(_delta: float) -> void:
	salmonella = false
	e_coli = false
	floor_debris = false
	blood = false
	clean_level = 1
	washable = false

# Connects to player so the attached SFX actually plays
func _play_spray_sfx() -> void:
	$SpraySFX.pitch_scale = randf_range(0.9, 1.1)
	$SpraySFX.play()

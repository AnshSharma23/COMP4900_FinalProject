extends MarginContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$OrderText/Time.text = str(snapped($Timer.time_left, 1))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$OrderText/Time.text = str(snapped($Timer.time_left, 1))
	if $Timer.time_left <= 0:
		self.queue_free()

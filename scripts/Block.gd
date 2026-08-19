extends Area2D
## Falling block obstacle. Emits "dodged" when it passes below the screen.

signal dodged

var fall_speed: float = 200.0

func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta
	var vp_height: float = get_viewport_rect().size.y
	if position.y > vp_height + 60.0:
		dodged.emit()
		queue_free()

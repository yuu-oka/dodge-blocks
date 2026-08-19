extends Area2D
## Player character: moves left/right along the bottom of the screen.

@export var speed: float = 520.0

var half_width: float = 25.0

func _ready() -> void:
	add_to_group("player")

func _process(delta: float) -> void:
	var dir := 0.0
	if Input.is_action_pressed("move_left"):
		dir -= 1.0
	if Input.is_action_pressed("move_right"):
		dir += 1.0

	var vp_width: float = get_viewport_rect().size.x
	position.x += dir * speed * delta
	position.x = clamp(position.x, half_width, vp_width - half_width)

extends Node2D
## Core game loop for the "dodge falling blocks" prototype.
## States: TITLE -> PLAYING -> GAME_OVER -> (retry) PLAYING ...

const PLAYER_SCENE: PackedScene = preload("res://scenes/Player.tscn")
const BLOCK_SCENE: PackedScene = preload("res://scenes/Block.tscn")

enum State { TITLE, PLAYING, GAME_OVER }

var state: State = State.TITLE
var score: int = 0
var survive_time: float = 0.0
var spawn_interval: float = 1.0
var min_speed: float = 150.0
var max_speed: float = 300.0
var player: Area2D = null

@onready var game_layer: Node2D = $GameLayer
@onready var score_label: Label = $HUD/ScoreLabel
@onready var title_layer: CanvasLayer = $TitleLayer
@onready var game_over_layer: CanvasLayer = $GameOverLayer
@onready var final_score_label: Label = $GameOverLayer/CenterContainer/VBoxContainer/FinalScoreLabel
@onready var high_score_label: Label = $GameOverLayer/CenterContainer/VBoxContainer/HighScoreLabel
@onready var spawn_timer: Timer = $SpawnTimer


func _ready() -> void:
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	game_layer.process_mode = Node.PROCESS_MODE_DISABLED
	_show_title()


func _process(delta: float) -> void:
	if state == State.PLAYING:
		survive_time += delta
		score = int(survive_time * 10.0)
		score_label.text = "SCORE: %d" % score
		_update_difficulty()


func _update_difficulty() -> void:
	min_speed = clamp(150.0 + survive_time * 8.0, 150.0, 500.0)
	max_speed = clamp(300.0 + survive_time * 10.0, 300.0, 720.0)
	var new_interval: float = clamp(1.0 - survive_time * 0.02, 0.28, 1.0)
	if absf(new_interval - spawn_interval) > 0.001:
		spawn_interval = new_interval
		spawn_timer.wait_time = spawn_interval


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_start"):
		if state == State.TITLE or state == State.GAME_OVER:
			_start_game()


func _start_game() -> void:
	for c in game_layer.get_children():
		c.queue_free()

	score = 0
	survive_time = 0.0
	spawn_interval = 1.0
	min_speed = 150.0
	max_speed = 300.0
	spawn_timer.wait_time = spawn_interval

	player = PLAYER_SCENE.instantiate()
	var vp_size: Vector2 = get_viewport_rect().size
	player.position = Vector2(vp_size.x / 2.0, vp_size.y - 90.0)
	player.area_entered.connect(_on_player_hit)
	game_layer.add_child(player)

	title_layer.visible = false
	game_over_layer.visible = false
	game_layer.process_mode = Node.PROCESS_MODE_INHERIT
	score_label.text = "SCORE: 0"

	state = State.PLAYING
	spawn_timer.start()


func _on_spawn_timer_timeout() -> void:
	if state != State.PLAYING:
		return
	var block: Area2D = BLOCK_SCENE.instantiate()
	var vp_size: Vector2 = get_viewport_rect().size
	var margin: float = 40.0
	block.position = Vector2(randf_range(margin, vp_size.x - margin), -40.0)
	block.fall_speed = randf_range(min_speed, max_speed)
	block.dodged.connect(_on_block_dodged)
	game_layer.add_child(block)


func _on_block_dodged() -> void:
	if state != State.PLAYING:
		return
	score += 5
	score_label.text = "SCORE: %d" % score


func _on_player_hit(_area: Area2D) -> void:
	if state != State.PLAYING:
		return
	_game_over()


func _game_over() -> void:
	state = State.GAME_OVER
	spawn_timer.stop()
	game_layer.process_mode = Node.PROCESS_MODE_DISABLED

	GameState.report_score(score)
	final_score_label.text = "SCORE: %d" % score
	high_score_label.text = "HIGH SCORE: %d" % GameState.high_score
	game_over_layer.visible = true


func _show_title() -> void:
	state = State.TITLE
	title_layer.visible = true
	game_over_layer.visible = false
	score_label.text = "SCORE: 0"

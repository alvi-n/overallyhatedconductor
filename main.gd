extends Node2D

@export var seconds_per_level := 8
@export var starting_lives := 3
@export var speed := 1.0
@export var head_start := 3

var thrown_scene = preload("res://thrown_object.tscn")
var level := 1
var lives := 3
var time_in_level := 0.0
var game_over := false

func _ready():
	var screen = get_viewport_rect().size

	$UI/InfoLabel.position = Vector2(20, 15)
	$UI/InfoLabel.add_theme_font_size_override("font_size", 32)

	$UI/MessageLabel.position = Vector2(0, 200)
	$UI/MessageLabel.size = Vector2(screen.x, 100)
	$UI/MessageLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	$UI/MessageLabel.add_theme_font_size_override("font_size", 64)
	$UI/MessageLabel.text = ""

	$UI/RestartButton.text = "Restart"
	$UI/RestartButton.size = Vector2(200, 60)
	$UI/RestartButton.position = Vector2(screen.x / 2 - 100, 330)
	$UI/RestartButton.hide()
	$UI/RestartButton.pressed.connect(restart)

	lives = starting_lives
	$BeatTimer.one_shot = true
	$BeatTimer.timeout.connect(spawn)
	$Music.finished.connect($Music.play)
	$Music.play()
	start_level()
	$BeatTimer.start(1.0)

func update_text():
	$UI/InfoLabel.text = "Level " + str(level) + " / 11     Lives: " + str(lives)

func start_level():
	$Music.pitch_scale = 1.0 + 0.05 * (level - 1)
	print("LEVEL ", level)
	update_text()

func hardness() -> int:
	return level + head_start

func pick_origin() -> float:
	var r = randi() % 3
	if r == 0:
		return randf_range(0.08, 0.25)
	if r == 1:
		return randf_range(0.75, 0.92)
	return randf_range(0.42, 0.58)

func throw_one(h: int):
	var obj = thrown_scene.instantiate()
	var base = max(0.9, 2.2 - 0.12 * (h - 1))
	obj.fly_time = randf_range(base, base + 0.6) / speed
	obj.origin_x = pick_origin()
	obj.start_x = randf_range(0.2, 0.8)
	obj.missed.connect(on_missed)
	add_child(obj)

func spawn():
	if game_over:
		return
	var h = hardness()

	var slowest = max(0.6, 2.0 - 0.15 * (h - 1))
	var fastest = max(0.25, 0.8 - 0.05 * (h - 1))
	$BeatTimer.start(randf_range(fastest, slowest))

	var count = 1
	if h >= 4 and randf() < 0.5:
		count += 1
	if h >= 8 and randf() < 0.4:
		count += 1
	for i in range(count):
		throw_one(h)

func on_missed():
	if game_over:
		return
	lives -= 1
	update_text()
	if lives <= 0:
		end_game("GAME OVER")

func _process(delta):
	if game_over:
		return
	time_in_level += delta
	if time_in_level >= seconds_per_level:
		time_in_level = 0.0
		next_level()

func next_level():
	if level >= 11:
		end_game("CRANKED TO 11!")
		return
	level += 1
	start_level()

func end_game(message: String):
	game_over = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$BeatTimer.stop()
	$Music.stop()
	for obj in get_tree().get_nodes_in_group("thrown"):
		obj.queue_free()
	$UI/MessageLabel.text = message
	$UI/RestartButton.show()

func restart():
	get_tree().reload_current_scene()

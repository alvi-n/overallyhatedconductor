extends Control

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var screen = get_viewport_rect().size
	position = Vector2.ZERO
	size = screen

	if has_node("Background"):
		$Background.position = Vector2.ZERO
		$Background.size = screen

	$PlayButton.text = "PLAY"
	$PlayButton.size = Vector2(260, 70)
	$PlayButton.position = Vector2(screen.x / 2 - 130, screen.y * 0.5)
	$PlayButton.add_theme_font_size_override("font_size", 32)

	$CreditsButton.text = "CREDITS"
	$CreditsButton.size = Vector2(260, 70)
	$CreditsButton.position = Vector2(screen.x / 2 - 130, screen.y * 0.5 + 90)
	$CreditsButton.add_theme_font_size_override("font_size", 32)

	$CreditsPanel.position = Vector2.ZERO
	$CreditsPanel.size = screen
	$CreditsPanel.color = Color(0, 0, 0, 0.9)

	$CreditsPanel/CreditsLabel.position = Vector2(100, 60)
	$CreditsPanel/CreditsLabel.size = Vector2(screen.x - 200, screen.y - 220)
	$CreditsPanel/CreditsLabel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	$CreditsPanel/CreditsLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	$CreditsPanel/CreditsLabel.add_theme_font_size_override("font_size", 28)
	$CreditsPanel/CreditsLabel.text = "OVERLY HATED CONDUCTOR\n\nAlvin Nguyen Made This!!\n\nMusic: \"Russian Dance\" (Tchaikovsky) by PM Music, CC BY 3.0, tempo changed\n\nBuilt with Godot Engine"

	$CreditsPanel/BackButton.text = "BACK"
	$CreditsPanel/BackButton.size = Vector2(200, 60)
	$CreditsPanel/BackButton.position = Vector2(screen.x / 2 - 100, screen.y - 120)

	$CreditsPanel.hide()

	$PlayButton.pressed.connect(on_play)
	$CreditsButton.pressed.connect(on_credits)
	$CreditsPanel/BackButton.pressed.connect(on_back)

func on_play():
	get_tree().change_scene_to_file("res://main.tscn")

func on_credits():
	$CreditsPanel.show()

func on_back():
	$CreditsPanel.hide()

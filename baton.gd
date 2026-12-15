extends Node2D

@export var follow_speed := 25.0
@export_range(0.01, 0.3) var hit_fraction := 0.07
@export var min_hit_radius := 10.0
@export var tilt_amount := 0.0006
@export var max_tilt := 0.5
@export var show_hit_area := false

var last_center := Vector2.ZERO
var dir := Vector2.DOWN
var hit_length := 14.0
var hit_radius := 10.0

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	z_index = 10
	global_position = get_global_mouse_position()

	var tip = $Tip.position
	$Sprite2D.position -= tip
	$Handle.position -= tip
	$Tip.position = Vector2.ZERO

	var along = $Handle.position
	var baton_length = along.length()
	if baton_length > 0.0:
		dir = along / baton_length

	hit_length = baton_length * hit_fraction
	hit_radius = max(hit_length / 2.0, min_hit_radius)
	last_center = hit_center()

func hit_center() -> Vector2:
	return global_position + dir.rotated(rotation) * hit_length / 2.0

func _process(delta):
	if delta <= 0.0:
		return

	var old_pos = global_position
	var mouse = get_global_mouse_position()
	global_position = old_pos.lerp(mouse, 1.0 - exp(-follow_speed * delta))

	var vel = (global_position - old_pos) / delta
	var tilt = clamp(vel.x * tilt_amount, -max_tilt, max_tilt)
	rotation = lerp_angle(rotation, tilt, 1.0 - exp(-12.0 * delta))

	var center = hit_center()
	var moved = center - last_center
	if moved.length() >= 1.0:
		for obj in get_tree().get_nodes_in_group("thrown"):
			if not obj.can_be_hit():
				continue
			var closest = Geometry2D.get_closest_point_to_segment(obj.global_position, last_center, center)
			if closest.distance_to(obj.global_position) < hit_radius + obj.get_radius():
				obj.knock(moved / delta)
	last_center = center
	queue_redraw()

func _draw():
	if show_hit_area:
		draw_circle(dir * hit_length / 2.0, hit_radius, Color(1, 0.2, 0.2, 0.5))

extends Control

const CAT_SHEET := preload("res://assets/menu/cat-poses.webp")
const CAT_CELL := Vector2(176, 134)
const PANES := [
	Rect2(0.292, 0.216, 0.167, 0.213),
	Rect2(0.489, 0.215, 0.271, 0.218),
	Rect2(0.790, 0.214, 0.205, 0.222),
]

var art: Rect2
var cat_feet: Vector2
var cat_pose := 0
var lamp_level := 1.0
var animated := true
var _seconds := 0.0
var _flakes := PackedVector3Array()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var source := RandomNumberGenerator.new()
	source.seed = 2086
	for index in range(63):
		_flakes.append(Vector3(source.randf(), source.randf(), source.randf()))


func _process(delta: float) -> void:
	if animated:
		_seconds += minf(delta, 0.06)
		queue_redraw()


func _draw() -> void:
	if art.size.x <= 0.0:
		return
	_draw_snow()
	_draw_monitor()
	_draw_cat()


func _draw_snow() -> void:
	for index in range(_flakes.size()):
		var flake := _flakes[index]
		var pane: Rect2 = PANES[index % PANES.size()]
		var depth := flake.z
		var fall := fposmod(flake.y + _seconds * (0.13 + depth * 0.14), 1.0)
		var drift := fposmod(flake.x + _seconds * (0.07 + depth * 0.10) + sin(_seconds * 0.66 + index) * 0.020, 1.0)
		var point := _image_point(pane.position + pane.size * Vector2(drift, fall))
		var fade := smoothstep(0.0, 0.07, fall) * (1.0 - smoothstep(0.90, 1.0, fall))
		draw_circle(point, 0.45 + depth * 1.30, Color(0.68, 0.84, 1.0, (0.19 + depth * 0.46) * fade), true, -1.0, true)


func _draw_monitor() -> void:
	var light := 0.039 + sin(_seconds * 1.35) * 0.018
	var center := _image_point(Vector2(0.675, 0.477))
	for band in range(6, 0, -1):
		var span := art.size.x * (0.09 + float(band) * 0.026)
		draw_set_transform(center, 0, Vector2(1.0, 0.48))
		draw_circle(Vector2.ZERO, span, Color(0.17, 0.62, 1.0, light / 6.0), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_cat() -> void:
	var anchor := _image_point(cat_feet)
	var width := art.size.x * 0.258
	var breathing := 1.0 + sin(_seconds * 2.1) * 0.014 if cat_pose == 0 else 1.0
	var height := width * CAT_CELL.y / CAT_CELL.x * breathing
	draw_set_transform(anchor - Vector2(0, 1), 0, Vector2(1.0, 0.21))
	draw_circle(Vector2.ZERO, width * 0.45, Color(0.017, 0.013, 0.026, 0.53), true, -1, true)
	draw_set_transform(Vector2.ZERO)
	var destination := Rect2(anchor - Vector2(width / 2.0, height), Vector2(width, height))
	var source := Rect2(Vector2(cat_pose * CAT_CELL.x, 0), CAT_CELL)
	var shade := Color(0.75, 0.82, 0.98).lerp(Color(1.0, 0.97, 0.94), lamp_level)
	draw_texture_rect_region(CAT_SHEET, destination, source, shade)


func _image_point(point: Vector2) -> Vector2:
	return art.position + art.size * point

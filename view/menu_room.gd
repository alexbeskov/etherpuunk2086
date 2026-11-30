extends Control

const ROOM_IMAGE := preload("res://assets/menu/lower-sector-room.webp")
const RoomEffects := preload("res://view/menu_room_fx.gd")
const LIGHTING_SHADER := preload("res://view/menu_lighting.gdshader")

signal framed

@export var lamp_anchor := Vector2(0.396, 0.448)
@export var cat_anchor := Vector2(0.257, 0.689)
@export_range(0.0, 1.0, 0.01) var cinematic_strength := 0.76:
	set(value):
		cinematic_strength = value
		if _lighting != null:
			_lighting.set_shader_parameter("cinematic_strength", value)

@export var lamp_level := 1.0:
	set(value):
		lamp_level = value
		if _lighting != null:
			_lighting.set_shader_parameter("lamp_level", value)
		if _effects != null:
			_effects.lamp_level = value
			_effects.queue_redraw()

@export var cat_pose := 0:
	set(value):
		cat_pose = value
		if _effects != null:
			_effects.cat_pose = value
			_effects.queue_redraw()

@onready var _lamp_player: AnimationPlayer = $LampAnimation
@onready var _cat_player: AnimationPlayer = $CatAnimation

var lamp_is_on := true
var motion_enabled := true
var _lighting: ShaderMaterial
var _plate: TextureRect
var _effects: RoomEffects
var _frame := Rect2()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	_plate = TextureRect.new()
	_plate.name = "RoomArtwork"
	_plate.texture = ROOM_IMAGE
	_plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_plate.mouse_filter = MOUSE_FILTER_IGNORE
	_plate.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_lighting = ShaderMaterial.new()
	_lighting.shader = LIGHTING_SHADER
	_lighting.set_shader_parameter("cinematic_strength", cinematic_strength)
	_plate.material = _lighting
	add_child(_plate)
	_effects = RoomEffects.new()
	_effects.name = "RoomEffects"
	add_child(_effects)
	resized.connect(_fit)
	_fit()


func lamp_position() -> Vector2:
	return _frame.position + _frame.size * lamp_anchor


func cat_position() -> Vector2:
	return _frame.position + _frame.size * cat_anchor


func artwork_left() -> float:
	return _frame.position.x


func toggle_lamp() -> void:
	var duration := _lamp_player.get_animation(&"lamp").length
	var at := 0.0 if lamp_is_on else duration
	if _lamp_player.is_playing():
		at = _lamp_player.current_animation_position
	lamp_is_on = not lamp_is_on
	if not motion_enabled:
		lamp_level = float(lamp_is_on)
		return
	if lamp_is_on:
		_lamp_player.play_backwards(&"lamp")
	else:
		_lamp_player.play(&"lamp")
	_lamp_player.seek(at, true)


func greet_cat() -> void:
	if not motion_enabled:
		cat_pose = 2 if cat_pose == 0 else 0
		return
	if not _cat_player.is_playing():
		_cat_player.play(&"greet")


func set_motion(enabled: bool) -> void:
	motion_enabled = enabled
	_effects.animated = enabled
	if not enabled:
		_lamp_player.stop()
		_cat_player.stop()
		lamp_level = float(lamp_is_on)
		cat_pose = 0


func _fit() -> void:
	var area := Rect2(Vector2.ZERO, size)
	var wide := size.x > size.y * 1.12
	if wide:
		area.size.x = minf(size.x * 0.55, size.y * 0.89)
		area.position.x = size.x - area.size.x
	var zoom := maxf(area.size.x / ROOM_IMAGE.get_width(), area.size.y / ROOM_IMAGE.get_height())
	var drawn := ROOM_IMAGE.get_size() * zoom
	var focal_y := 1.0 if not wide and size.x > size.y * 0.53 else 0.62
	_frame = Rect2(area.position + (area.size - drawn) * Vector2(0.5, focal_y), drawn)
	_plate.position = _frame.position
	_plate.size = _frame.size
	_effects.art = _frame
	_effects.cat_feet = cat_anchor
	_effects.queue_redraw()
	framed.emit()

extends Control

const Style := preload("res://ui/menu_style.gd")
const Glyph := preload("res://ui/menu_glyph.gd")
const Room := preload("res://view/menu_room.gd")

@export var district_label := ""
@export var brand := ""
@export var year := ""
@export var actions := PackedStringArray()
@export var dock_items := PackedStringArray()
@export var preferences_path := "user://main_menu.cfg"

@onready var _room: Room = $LivingRoom
@onready var _music: AudioStreamPlayer = $MenuMusic

var _vertical_veil: TextureRect
var _side_veil: TextureRect
var _district: Label
var _brand: VBoxContainer
var _continue_note: Label
var _actions: VBoxContainer
var _dock: HBoxContainer
var _lamp: Button
var _lamp_marker: Label
var _cat: Button
var _dialog: CenterContainer
var _profile: VBoxContainer
var _settings: VBoxContainer
var _draft_input: LineEdit
var _motion_option: CheckButton
var _music_option: CheckButton
var _close: Button
var _active_panel: VBoxContainer
var _preferences := ConfigFile.new()
var _draft_name := ""
var _music_enabled := true
var _audio_unlocked := false


func _ready() -> void:
	_add_shading()
	_build_heading()
	_build_actions()
	_build_dock()
	_build_room_targets()
	_build_dialog()
	_preferences.load(preferences_path)
	var motion := bool(_preferences.get_value("presentation", "motion", true))
	_music_enabled = bool(_preferences.get_value("presentation", "music", true))
	_motion_option.set_pressed_no_signal(motion)
	_music_option.set_pressed_no_signal(_music_enabled)
	var track := _music.stream as AudioStreamMP3
	if track != null:
		track = track.duplicate() as AudioStreamMP3
		track.loop = true
		_music.stream = track
	_room.set_motion(motion)
	_room.framed.connect(_layout)
	resized.connect(_layout)
	_layout()


func _add_shading() -> void:
	var dark := Color("#090811")
	var background := ColorRect.new()
	background.color = dark
	background.mouse_filter = MOUSE_FILTER_IGNORE
	_full_rect(background)
	move_child(background, 0)
	_vertical_veil = Style.gradient([0.0, 0.22, 0.39, 0.57, 0.69, 0.85, 1.0],
		[Color(dark, 0.7), Color(dark, 0.13), Color(dark, 0.0), Color(dark, 0.0),
			Color(dark, 0.09), Color(dark, 0.90), Color(dark, 0.99)])
	_full_rect(_vertical_veil)
	_side_veil = Style.gradient([0.0, 1.0], [dark, Color(dark, 0)], true)
	add_child(_side_veil)


func _build_heading() -> void:
	_district = Style.label(district_label, 12, Style.ICE)
	add_child(_district)
	_brand = VBoxContainer.new()
	_brand.add_theme_constant_override("separation", -13)
	var title := Style.label(brand, 56)
	title.add_theme_font_override("font", Style.LOGO)
	title.add_theme_color_override("font_shadow_color", Color("#100d18d9"))
	title.add_theme_constant_override("shadow_offset_y", 2)
	_brand.add_child(title)
	var edition := Style.label(year, 53, Style.AMBER)
	edition.add_theme_font_override("font", Style.LOGO)
	_brand.add_child(edition)
	add_child(_brand)


func _build_actions() -> void:
	_actions = VBoxContainer.new()
	_actions.add_theme_constant_override("separation", 7)
	add_child(_actions)
	var new_game := _action_button(actions[0], "NewGame", "play", true)
	new_game.pressed.connect(func(): _open_dialog(_profile))
	var resume := _action_button(actions[1], "ContinueGame", "resume")
	resume.disabled = true
	resume.tooltip_text = "Нет сохранения"
	var note_inset := MarginContainer.new()
	note_inset.mouse_filter = MOUSE_FILTER_IGNORE
	note_inset.add_theme_constant_override("margin_right", 13)
	resume.add_child(note_inset)
	note_inset.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_continue_note = Style.label("Нет сохранения", 11, Style.MUTED)
	_continue_note.size_flags_horizontal = SIZE_SHRINK_END
	_continue_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	note_inset.add_child(_continue_note)
	var settings := _action_button(actions[2], "OpenSettings", "settings")
	settings.pressed.connect(func(): _open_dialog(_settings))


func _action_button(copy: String, node_name: String, icon: String, primary := false) -> Button:
	var button := Style.button(copy, node_name, primary)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
		var frame: StyleBox = button.get_theme_stylebox(style_name)
		frame.content_margin_left = 47
		frame.content_margin_right = 14
	_actions.add_child(button)
	var glyph := _glyph(icon, Color("#26151d") if primary else Style.ICE)
	button.add_child(glyph)
	glyph.set_anchors_and_offsets_preset(PRESET_CENTER_LEFT)
	glyph.offset_left = 15.0
	glyph.offset_right = 34.0
	glyph.offset_top = -9.5
	glyph.offset_bottom = 9.5
	if primary:
		var arrow := Style.label("›", 24, Color("#3d2027"))
		arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		button.add_child(arrow)
		arrow.set_anchors_and_offsets_preset(PRESET_RIGHT_WIDE)
		arrow.offset_left = -27
		arrow.offset_right = -9
	return button


func _build_dock() -> void:
	_dock = HBoxContainer.new()
	_dock.add_theme_constant_override("separation", 5)
	add_child(_dock)
	var icons := ["profile", "map", "contracts", "pack"]
	for index in range(dock_items.size()):
		var button := Style.button(dock_items[index], String(icons[index]).capitalize() + "Tab")
		button.custom_minimum_size = Vector2(65, 56)
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 12)
		button.disabled = index != 0
		for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
			var frame: StyleBox = button.get_theme_stylebox(style_name)
			frame.content_margin_top = 23
			frame.content_margin_bottom = 3
		_dock.add_child(button)
		var glyph := _glyph(icons[index], Style.AMBER if index == 0 else Style.MUTED)
		button.add_child(glyph)
		glyph.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
		glyph.offset_left = -8
		glyph.offset_right = 8
		glyph.offset_top = 8
		glyph.offset_bottom = 24
		if index == 0:
			button.pressed.connect(func(): _open_dialog(_profile))
		else:
			button.tooltip_text = "Откроется в кампании"


func _build_room_targets() -> void:
	_lamp = _touch_target("LampTouch", "Свет", Vector2(118, 53), Vector2(6, 12))
	_lamp_marker = _lamp.find_child("Caption", true, false) as Label
	_lamp.pressed.connect(func():
		_room.toggle_lamp()
		_lamp_marker.add_theme_color_override("font_color", Style.AMBER if _room.lamp_is_on else Style.ICE)
	)
	_cat = _touch_target("CatTouch", "Кот", Vector2(151, 65), Vector2(96, 28))
	_cat.pressed.connect(_room.greet_cat)


func _touch_target(node_name: String, caption: String, hit_size: Vector2, chip_position: Vector2) -> Button:
	var button := Button.new()
	button.name = node_name
	button.tooltip_text = caption
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.size = hit_size
	button.clip_contents = false
	for style_name in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	button.add_theme_stylebox_override("focus", Style.box(Color.TRANSPARENT, Style.ICE))
	add_child(button)
	var chip := PanelContainer.new()
	chip.position = chip_position
	chip.mouse_filter = MOUSE_FILTER_IGNORE
	var surface := Style.box(Color("#191520ee"), Color("#b2867b97"), 4)
	surface.content_margin_left = 7
	surface.content_margin_right = 7
	surface.content_margin_top = 4
	surface.content_margin_bottom = 4
	chip.add_theme_stylebox_override("panel", surface)
	var label := Style.label(caption, 12, Style.AMBER)
	label.name = "Caption"
	chip.add_child(label)
	button.add_child(chip)
	return button


func _build_dialog() -> void:
	_dialog = CenterContainer.new()
	_dialog.name = "MenuDialog"
	_dialog.z_index = 5
	var veil := ColorRect.new()
	veil.color = Color("#070610dd")
	veil.z_index = 4
	_full_rect(veil)
	_full_rect(_dialog)
	_dialog.visibility_changed.connect(func(): veil.visible = _dialog.visible)

	var surface := PanelContainer.new()
	surface.custom_minimum_size.x = 305
	var frame := Style.box(Color("#171321"), Color("#9b736f"), 8)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		frame.set_content_margin(side, 15.0)
	surface.add_theme_stylebox_override("panel", frame)
	_dialog.add_child(surface)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 10)
	surface.add_child(stack)

	_profile = VBoxContainer.new()
	_profile.name = "Profile"
	_profile.add_theme_constant_override("separation", 10)
	_profile.add_child(Style.label("Создание персонажа", 22))
	var resume_note := Style.label("Имя пригодится, когда начнётся история.", 13, Style.MUTED)
	resume_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_profile.add_child(resume_note)
	_draft_input = LineEdit.new()
	_draft_input.name = "CharacterName"
	_draft_input.placeholder_text = "Имя героя"
	_draft_input.max_length = 24
	_draft_input.custom_minimum_size.y = 49
	_draft_input.add_theme_stylebox_override("normal", Style.box(Color("#110f1b"), Style.AMBER))
	_draft_input.text_submitted.connect(func(_value): _close_dialog())
	_profile.add_child(_draft_input)
	stack.add_child(_profile)

	_settings = VBoxContainer.new()
	_settings.name = "Settings"
	_settings.add_theme_constant_override("separation", 10)
	_settings.add_child(Style.label("Настройки", 22))
	_motion_option = CheckButton.new()
	_motion_option.name = "AnimateRoom"
	_motion_option.text = "Анимация окружения"
	_motion_option.custom_minimum_size.y = 49
	_motion_option.toggled.connect(_set_motion)
	_settings.add_child(_motion_option)
	_music_option = CheckButton.new()
	_music_option.name = "PlayMusic"
	_music_option.text = "Фоновая музыка"
	_music_option.custom_minimum_size.y = 49
	_music_option.toggled.connect(_set_music)
	_settings.add_child(_music_option)
	stack.add_child(_settings)

	_close = Style.button("Готово", "CloseDialog", true)
	_close.pressed.connect(_close_dialog)
	stack.add_child(_close)
	_dialog.hide()


func _open_dialog(panel: VBoxContainer) -> void:
	_active_panel = panel
	_profile.visible = panel == _profile
	_settings.visible = panel == _settings
	if panel == _profile:
		_draft_input.text = _draft_name
	_dialog.modulate.a = 1.0
	_dialog.show()
	_close.grab_focus()


func _close_dialog() -> void:
	if _active_panel == _profile:
		_draft_name = _draft_input.text.strip_edges()
	_dialog.hide()


func _set_motion(enabled: bool) -> void:
	_room.set_motion(enabled)
	_preferences.set_value("presentation", "motion", enabled)
	var error := _preferences.save(preferences_path)
	if error != OK:
		push_warning("Could not save menu preferences: %s" % error_string(error))


func _set_music(enabled: bool) -> void:
	_music_enabled = enabled
	if enabled and _audio_unlocked:
		_music.play()
	else:
		_music.stop()
	_preferences.set_value("presentation", "music", enabled)
	var error := _preferences.save(preferences_path)
	if error != OK:
		push_warning("Could not save menu preferences: %s" % error_string(error))


func _input(event: InputEvent) -> void:
	if _audio_unlocked:
		return
	var gesture: bool = (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed) or (event is InputEventKey and event.pressed and not event.echo)
	if gesture:
		_audio_unlocked = true
		if _music_enabled:
			_music.play()


func _unhandled_key_input(event: InputEvent) -> void:
	if _dialog.visible and event.is_action_pressed("ui_cancel"):
		_close_dialog()
		get_viewport().set_input_as_handled()


func _full_rect(node: Control) -> void:
	add_child(node)
	node.set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func _glyph(icon: String, tint: Color) -> Glyph:
	var shape := Glyph.new()
	shape.glyph = icon
	shape.ink = tint
	return shape


func _layout() -> void:
	var wide := size.x > size.y * 1.12
	var device_scale := maxf(get_viewport().get_stretch_transform().get_scale().y, 0.2)
	var tap_height := 44.0 / device_scale
	var action_height := maxf(49.0, tap_height)
	var dock_height := maxf(56.0, tap_height)
	var action_type := maxi(16, ceili(13.0 / device_scale))
	var dock_type := maxi(12, ceili(9.5 / device_scale))
	for button in _actions.get_children():
		button.custom_minimum_size.y = action_height
		button.add_theme_font_size_override("font_size", action_type)
	for button in _dock.get_children():
		button.custom_minimum_size.y = dock_height
		button.add_theme_font_size_override("font_size", dock_type)
	for control in [_close, _draft_input, _motion_option, _music_option]:
		control.custom_minimum_size.y = action_height
	_district.add_theme_font_size_override("font_size", maxi(12, ceili(9.0 / device_scale)))
	_continue_note.add_theme_font_size_override("font_size", maxi(11, ceili(9.0 / device_scale)))

	var inset := clampf(size.x * (0.105 if wide else 0.066), 24.0, 136.0)
	var column := minf(381.0, _room.artwork_left() - inset * 1.3) if wide else size.x - inset * 2.0
	var stack_height := action_height * 3.0 + 14.0
	_district.position = Vector2(inset, 37.0 if wide else 29.0)
	_brand.position = Vector2(inset, size.y * 0.22 if wide else 63.0)
	_brand.size.x = column
	_dock.size.x = column
	_actions.size.x = column
	var dock_y := size.y - 19.0 - dock_height
	var action_y := _brand.position.y + 150.0 if wide else dock_y - stack_height - 13.0
	_actions.position = Vector2(inset, action_y)
	_dock.position = Vector2(inset, action_y + stack_height + 21.0 if wide else dock_y)
	_side_veil.visible = wide
	if wide:
		_side_veil.position = Vector2(_room.artwork_left(), 0)
		_side_veil.size = Vector2(128, size.y)
	_lamp.size.y = maxf(53.0, tap_height)
	_cat.size.y = maxf(65.0, tap_height)
	_lamp.position = _room.lamp_position() + Vector2(-87.0, -18.0)
	_cat.position = _room.cat_position() + Vector2(-55.0, -61.0)

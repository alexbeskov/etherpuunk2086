extends RefCounted

const TEXT := Color("#fff1e8")
const MUTED := Color("#b9b7c7")
const AMBER := Color("#ebba9e")
const ICE := Color("#afcee4")
const LOGO := preload("res://assets/opening/ChakraPetch-BoldItalic.ttf")


static func label(copy: String, font_size: int, tint: Color = TEXT) -> Label:
	var node := Label.new()
	node.text = copy
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", tint)
	return node


static func box(fill: Color, edge: Color, radius: int = 6) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	return style


static func button(copy: String, node_name: String, primary := false) -> Button:
	var node := Button.new()
	node.name = node_name
	node.text = copy
	node.custom_minimum_size.y = 49
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.add_theme_font_size_override("font_size", 16)
	node.add_theme_color_override("font_color", Color("#21131a") if primary else TEXT)
	node.add_theme_color_override("font_hover_color", Color("#21131a") if primary else TEXT)
	node.add_theme_color_override("font_focus_color", Color("#21131a") if primary else TEXT)
	node.add_theme_color_override("font_pressed_color", Color("#21131a") if primary else TEXT)
	node.add_theme_color_override("font_disabled_color", Color("#b3adbd"))
	var base := box(Color("#edb89f") if primary else Color("#12111de8"), Color("#ffd4b7") if primary else Color("#665061"))
	if primary:
		base.shadow_color = Color("#ef9e733a")
		base.shadow_size = 10
	node.add_theme_stylebox_override("normal", base)
	node.add_theme_stylebox_override("hover", box(Color("#ffceb2") if primary else Color("#292132"), AMBER))
	node.add_theme_stylebox_override("pressed", box(Color("#dba18b") if primary else Color("#392438"), AMBER))
	node.add_theme_stylebox_override("disabled", box(Color("#14121ddb"), Color("#4b4052")))
	node.add_theme_stylebox_override("focus", box(Color.TRANSPARENT, ICE))
	return node


static func gradient(stops: PackedFloat32Array, colors: PackedColorArray,
		horizontal := false) -> TextureRect:
	var ramp := Gradient.new()
	ramp.offsets = stops
	ramp.colors = colors
	var texture := GradientTexture2D.new()
	texture.width = 256 if horizontal else 4
	texture.height = 4 if horizontal else 256
	texture.fill_to = Vector2(1, 0) if horizontal else Vector2(0, 1)
	texture.gradient = ramp
	var view := TextureRect.new()
	view.texture = texture
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return view

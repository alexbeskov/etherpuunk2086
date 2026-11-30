extends Control

var glyph := ""
var ink := Color("#eed9d7")


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE


func _draw() -> void:
	var scale_factor := minf(size.x, size.y) / 20.0
	draw_set_transform(size / 2.0 - Vector2.ONE * 10.0 * scale_factor, 0, Vector2.ONE * scale_factor)
	match glyph:
		"play":
			draw_colored_polygon(PackedVector2Array([Vector2(6, 3), Vector2(16, 10), Vector2(6, 17)]), ink)
		"resume":
			_line([Vector2(6, 4), Vector2(15, 4), Vector2(17, 6), Vector2(17, 16), Vector2(4, 16), Vector2(4, 4), Vector2(6, 4)])
			_line([Vector2(7, 4), Vector2(7, 8), Vector2(13, 8), Vector2(13, 4)])
			_line([Vector2(7, 16), Vector2(7, 12), Vector2(14, 12), Vector2(14, 16)])
		"settings":
			for offset in [5, 10, 15]:
				var knob := 7 + posmod(offset, 7)
				draw_line(Vector2(3, offset), Vector2(17, offset), ink, 1.15, true)
				draw_circle(Vector2(knob, offset), 2.1, ink, true, -1.0, true)
		"profile":
			draw_circle(Vector2(10, 6), 3.0, ink, false, 1.35, true)
			draw_arc(Vector2(10, 17.0), 5.5, PI, TAU, 14, ink, 1.35, true)
		"map":
			_line([Vector2(3, 5), Vector2(8, 3), Vector2(13, 5), Vector2(17, 3), Vector2(17, 15),
				Vector2(13, 17), Vector2(8, 15), Vector2(3, 17), Vector2(3, 5)])
			draw_line(Vector2(8, 3), Vector2(8, 15), ink, 1.1, true)
			draw_line(Vector2(13, 5), Vector2(13, 17), ink, 1.1, true)
		"contracts":
			draw_rect(Rect2(5, 4, 10, 13), ink, false, 1.25)
			draw_rect(Rect2(8, 2.5, 4, 3), ink, false, 1.0)
			for offset in [8, 11, 14]:
				draw_line(Vector2(7, offset), Vector2(13, offset), ink, 1.0, true)
		"pack":
			draw_rect(Rect2(5, 6, 10, 11), ink, false, 1.2)
			draw_arc(Vector2(10, 6), 2.5, PI, TAU, 12, ink, 1.1, true)
			draw_rect(Rect2(7, 11, 6, 4), ink, false, 1.0)
	draw_set_transform(Vector2.ZERO)


func _line(points: Array) -> void:
	draw_polyline(PackedVector2Array(points), ink, 1.25, true)

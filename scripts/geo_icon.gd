class_name GeoIcon
extends Control
## Ícones vetoriais auto-explicativos desenhados via _draw() (zero dependência de emoji/fonte).

var icon_id: String = "point"
var icon_color: Color = Color("#e0a81e")


func setup(p_id: String, p_color: Color, p_size: Vector2 = Vector2(28, 28)) -> void:
	icon_id = p_id
	icon_color = p_color
	custom_minimum_size = p_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.36
	var col := icon_color
	var soft := Color(col.r, col.g, col.b, 0.45)

	match icon_id:
		"point":
			draw_circle(c, r * 0.9, Color(col.r, col.g, col.b, 0.2))
			draw_circle(c, r * 0.42, col)
		"line":
			draw_line(c + Vector2(-r * 1.15, r * 0.45), c + Vector2(r * 1.15, -r * 0.45), col, 2.0, true)
			draw_circle(c + Vector2(-r * 0.5, r * 0.2), 2.8, col)
			draw_circle(c + Vector2(r * 0.5, -r * 0.2), 2.8, col)
		"intersection":
			draw_line(c + Vector2(-r, -r * 0.8), c + Vector2(r, r * 0.8), soft, 1.8, true)
			draw_line(c + Vector2(-r, r * 0.8), c + Vector2(r, -r * 0.8), soft, 1.8, true)
			draw_circle(c, 3.6, col)
		"plane":
			draw_line(c + Vector2(-r * 1.1, r * 0.55), c + Vector2(r * 1.1, r * 0.55), soft, 1.8, true)
			draw_circle(c + Vector2(-r * 0.55, r * 0.55), 2.6, col)
			draw_circle(c + Vector2(r * 0.55, r * 0.55), 2.6, col)
			draw_circle(c + Vector2(0, -r * 0.58), 3.2, col)
		"triangle_inc":
			var p1 := c + Vector2(-r * 0.85, r * 0.65)
			var p2 := c + Vector2(r * 0.85, r * 0.65)
			var p3 := c + Vector2(0, -r * 0.85)
			draw_line(p1, p2, col, 1.8, true)
			draw_line(p2, p3, col, 1.8, true)
			draw_line(p3, p1, col, 1.8, true)
			draw_circle(p1, 2.6, col)
			draw_circle(p2, 2.6, col)
			draw_circle(p3, 2.6, col)
		"assume_two":
			draw_arc(c + Vector2(0, r * 0.7), r * 1.15, PI * 1.15, PI * 1.85, 18, soft, 1.6, true)
			draw_arc(c + Vector2(0, -r * 0.7), r * 1.15, PI * 0.15, PI * 0.85, 18, soft, 1.6, true)
			draw_circle(c + Vector2(-r * 0.62, 0), 3.1, col)
			draw_circle(c + Vector2(r * 0.62, 0), 3.1, col)
		"ax1":
			draw_line(c + Vector2(-r * 1.1, 0), c + Vector2(r * 1.1, 0), col, 2.2, true)
			draw_circle(c + Vector2(-r * 0.58, 0), 3.2, Color("#faf6ee"))
			draw_circle(c + Vector2(r * 0.58, 0), 3.2, Color("#faf6ee"))
			draw_arc(c + Vector2(-r * 0.58, 0), 4.6, 0.0, TAU, 16, col, 1.2, true)
			draw_arc(c + Vector2(r * 0.58, 0), 4.6, 0.0, TAU, 16, col, 1.2, true)
		"coincident":
			draw_line(c + Vector2(-r * 1.05, -2.5), c + Vector2(r * 1.05, -2.5), col, 1.9, true)
			draw_line(c + Vector2(-r * 1.05, 2.5), c + Vector2(r * 1.05, 2.5), col, 1.9, true)
		"contradiction":
			draw_line(c + Vector2(-r * 0.75, -r * 0.75), c + Vector2(r * 0.75, r * 0.75), col, 2.4, true)
			draw_line(c + Vector2(-r * 0.75, r * 0.75), c + Vector2(r * 0.75, -r * 0.75), col, 2.4, true)
			draw_arc(c, r * 1.05, 0.0, TAU, 24, soft, 1.4, true)
		"collinear":
			draw_line(c + Vector2(-r * 1.1, 0), c + Vector2(r * 1.1, 0), soft, 1.8, true)
			draw_circle(c + Vector2(-r * 0.72, 0), 2.8, col)
			draw_circle(c, 2.8, col)
			draw_circle(c + Vector2(r * 0.72, 0), 2.8, col)
		"assume_eq":
			draw_line(c + Vector2(-r * 0.9, r * 0.5), c + Vector2(0, -r * 0.7), soft, 1.8, true)
			draw_line(c + Vector2(0, -r * 0.7), c + Vector2(r * 0.9, r * 0.5), soft, 1.8, true)
			draw_line(c + Vector2(-r * 0.35, -1.5), c + Vector2(r * 0.35, -1.5), col, 1.9, true)
			draw_line(c + Vector2(-r * 0.35, 3.0), c + Vector2(r * 0.35, 3.0), col, 1.9, true)
		_:
			draw_circle(c, r * 0.5, col)

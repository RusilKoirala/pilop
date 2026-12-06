extends Node2D

var radius := 16.0
var color := Color(1, 0.2, 0.2)
var _t := 0.0


func _ready() -> void:
	z_index = -1

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var a := 0.35 + 0.35 * sin(_t * 22.0)
	var grow := minf(_t / 0.7, 1.0)
	draw_circle(Vector2.ZERO, radius * grow, Color(color, a * 0.5))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 24, Color(color, a + 0.2), 2.0)

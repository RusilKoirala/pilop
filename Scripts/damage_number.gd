class_name DamageNumber

extends Label

static func spawn(parent: Node, pos: Vector2, amount:float, color:= Color.WHITE)-> void:
	var l := DamageNumber.new()
	l.text = str(int(amount))
	l.modulate = color
	l.z_index = 100
	l.add_theme_font_override("font", load("res://Assets/Fonts/Silkscreen-Bold.ttf"))
	l.add_theme_font_size_override("font_size", 14)
	parent.add_child(l)
	l.global_position = pos + Vector2(randf_range(-8,8), -20)
	l._animate()
	
func _animate() -> void: 
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "position:y", position.y -24, 0.6).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", 0.0,0.6).set_delay(0.2)
	tw.chain().tween_callback(queue_free)

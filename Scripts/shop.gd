extends CanvasLayer 


var _box: VBoxContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	var bg = ColorRect.new()
	bg.color = Color(0,0,0,0.85)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	add_child(center)
	_box = VBoxContainer.new()
	
	_box.add_theme_constant_override("separation", 8)
	center.add_child(_box)
	_refresh()
	
func _refresh() -> void:
	for c in _box.get_children():
		c.queue_free()
	var title := Label.new()
	title.text = "Gold: %d Best Wave: %d" % [GameData.gold, GameData.best_wave]
	_box.add_child(title)
	for key in GameData.PERM_COST:
		var b := Button.new()
		var lvl: int = GameData.perm[key] 
		if lvl >= GameData.PERM_MAX:
			b.text = "%s (MAX)" % GameData.PERM_NAMES[key]
		else: 
			b.text = "%s Lv %d - %d gold"% [GameData.PERM_NAMES[key], lvl, GameData.cost_of(key)]
		b.disabled = not GameData.can_buy(key)
		b.pressed.connect(_on_buy.bind(key))
		_box.add_child(b)
	var play := Button.new()
	play.text = "Play Again"
	play.pressed.connect(_on_play)
	_box.add_child(play)
	
func _on_buy(key: String) -> void:
	if GameData.buy(key):
		Audio.play(&"buy")
		_refresh()

func _on_play() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
	
	

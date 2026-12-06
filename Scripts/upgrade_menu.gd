extends CanvasLayer


signal chosen


var upgrades := [
	{"name": "+20 Max HP", "fn":func(p):p.health.set_max_health(p.health.max_health + 20, true)},
	{"name":"+15% Speed", "fn":func(p):p.move_speed *= 1.15},
	{"name": "+5 Damage", "fn":func(p): p.attack_hitbox.damage += 5},
	{"name":"Faster Attack", "fn": func(p): p.attack_cooldown *= 0.85},
	{"name":"Dash Cooldown -20%", "fn":func(p): p.dash_cooldown *= 0.8},
	{"name":"Heal full", "fn":func(p): p.health.heal(9999)}
]


@onready var buttons := [ $Center/HBox/Btn1, $Center/HBox/Btn2, $Center/HBox/Btn3]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	
func open() -> void:
	var picks := upgrades.duplicate()
	picks.shuffle()
	for i in 3:
		var b: Button = buttons[i]
		var up = picks[i]
		b.text = up.name
		for c in b.pressed.get_connections():
			b.pressed.disconnect(c.callable)
		b.pressed.connect(func(): _pick(up))
	Audio.play(&"upgrade_open")
	show()
	get_tree().paused = true
	
func _pick(up)-> void:
	var p = get_tree().get_first_node_in_group("player")
	if p:
		up.fn.call(p)
	Audio.play(&"upgrade_pick")
	hide()
	get_tree().paused = false
	chosen.emit()

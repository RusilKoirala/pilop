extends Node2D

const TEX := preload("res://Assets/Tiles/tile_0103.png")

var _t := 0.0
var _sprite: Sprite2D
var _taken := false


func _ready() -> void:
	z_index = 5
	_sprite = Sprite2D.new()
	_sprite.texture = TEX
	_sprite.scale = Vector2(2.5, 2.5)
	add_child(_sprite)


func _process(delta: float) -> void:
	_t += delta
	_sprite.position.y = sin(_t * 4.0) * 4.0
	_sprite.rotation = sin(_t * 2.0) * 0.3
	_sprite.modulate = Color(1.5, 1.4, 0.8) if int(_t * 6.0) % 2 == 0 else Color.WHITE

	var p := get_tree().get_first_node_in_group("player") as Node2D
	if p == null or _taken:
		return
	var dist := global_position.distance_to(p.global_position)
	if dist < 140.0:
		global_position = global_position.move_toward(p.global_position, 300.0 * delta)
	if dist < 16.0:
		_grab()


func _grab() -> void:
	_taken = true
	GameData.daggers = true
	GameData.save_game()
	Audio.play(&"upgrade_pick")
	var hud = get_tree().current_scene.get_node_or_null("hud")
	if hud and hud.has_method("toast"):
		hud.toast("THROWING DAGGERS unlocked!\nRight Click to throw")
	queue_free()

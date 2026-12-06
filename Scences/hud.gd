

extends CanvasLayer


@onready var hp_bar: ProgressBar = $Margin/VBox/HPBar
@onready var dash_bar: ProgressBar = $Margin/VBox/DashBar
@onready var wave_label: Label = $Margin/VBox/WaveLabel


var player: PlayerController
var dagger_bar: ProgressBar
var boss_bar: ProgressBar
var boss_label: Label

func _ready() -> void:
	dagger_bar = dash_bar.duplicate()
	dagger_bar.modulate = Color(1, 0.85, 0.4)
	dash_bar.add_sibling(dagger_bar)

	var top := CenterContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = 14
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(box)

	boss_label = Label.new()
	boss_label.text = "THE CYCLOPS"
	boss_label.add_theme_font_size_override("font_size", 20)
	boss_label.add_theme_color_override("font_color", Color(1, 0.35, 0.35))
	boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(boss_label)

	boss_bar = hp_bar.duplicate()
	boss_bar.custom_minimum_size = Vector2(420, 18)
	boss_bar.modulate = Color(1, 0.4, 0.4)
	box.add_child(boss_bar)
	boss_label.hide()
	boss_bar.hide()

	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var hp: HealthComponent = player.health
	hp_bar.max_value = hp.max_health
	hp_bar.value = hp.current_health
	hp.damaged.connect(_on_hp_changed)
	hp.healed.connect(_on_hp_changed)
	
	var spawner = get_tree().current_scene.get_node_or_null("WaveSpawner")
	if spawner:
		spawner.wave_started.connect(func(n): wave_label.text = "Wave %d"% n)
	
func _on_hp_changed(_amount: float, current: float, maximum:float) -> void:
	hp_bar.max_value = maximum
	var tw := create_tween()
	tw.tween_property(hp_bar, "value", current, 0.15)


func _process(delta: float) -> void:
	if is_instance_valid(player):
		dash_bar.value = player.get_dash_ratio() * 100.0
		dagger_bar.visible = GameData.daggers
		dagger_bar.value = player.get_throw_ratio() * 100.0

	var boss = get_tree().get_first_node_in_group("boss")
	boss_bar.visible = boss != null
	boss_label.visible = boss != null
	if boss:
		boss_bar.max_value = boss.health.max_health
		boss_bar.value = boss.health.current_health


func toast(text: String) -> void:
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.offset_bottom = -200
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 26)
	l.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(l)
	c.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(c, "modulate:a", 1.0, 0.25)
	tw.tween_interval(2.5)
	tw.tween_property(c, "modulate:a", 0.0, 0.5)
	tw.tween_callback(c.queue_free)

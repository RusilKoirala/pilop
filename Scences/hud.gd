

extends CanvasLayer


@onready var hp_bar: ProgressBar = $Margin/VBox/HPBar
@onready var dash_bar: ProgressBar = $Margin/VBox/DashBar
@onready var wave_label: Label = $Margin/VBox/WaveLabel


var player: PlayerController

func _ready() -> void:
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

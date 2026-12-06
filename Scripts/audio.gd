extends Node

@export var round_calls: Array[AudioStream] = []
@export var fight_call: AudioStream
@export var menu_music: AudioStream
@export var game_music: AudioStream

@onready var _music_a: AudioStreamPlayer = $MusicA
@onready var _music_b: AudioStreamPlayer = $MusicB
@onready var _announcer: AudioStreamPlayer = $Announcer
@onready var _drone: AudioStreamPlayer = $Drone
@onready var _pulse: AudioStreamPlayer = $Pulse
@onready var _heart: AudioStreamPlayer = $Heart

var _current: AudioStreamPlayer
var _music_bus := 0


func _ready() -> void:
	_music_bus = AudioServer.get_bus_index("Music")
	get_tree().node_added.connect(_on_node_added)


func _process(delta: float) -> void:
	var muffled := get_tree().paused
	if AudioServer.is_bus_effect_enabled(_music_bus, 0) != muffled:
		AudioServer.set_bus_effect_enabled(_music_bus, 0, muffled)
	_update_pressure(delta)


func _update_pressure(delta: float) -> void:
	var drone := -60.0
	var pulse := -60.0
	var heart := -60.0
	var player = get_tree().get_first_node_in_group("player")
	if player and player.visible:
		var spawner = get_tree().current_scene.get_node_or_null("WaveSpawner")
		var wave: int = spawner.wave if spawner else 0
		var enemies := get_tree().get_nodes_in_group("enemies").size()
		var pressure := clampf(enemies / 10.0 + wave * 0.04, 0.0, 1.0)
		drone = lerpf(-24.0, -8.0, pressure)
		if pressure > 0.45:
			pulse = lerpf(-28.0, -8.0, (pressure - 0.45) / 0.55)
		var hp: float = player.health.current_health / player.health.max_health
		if hp < 0.35:
			heart = lerpf(-4.0, -18.0, hp / 0.35)
	_drone.volume_db = move_toward(_drone.volume_db, drone, 25.0 * delta)
	_pulse.volume_db = move_toward(_pulse.volume_db, pulse, 25.0 * delta)
	_heart.volume_db = move_toward(_heart.volume_db, heart, 40.0 * delta)


func play(sfx: StringName) -> void:
	var p := get_node_or_null(NodePath(sfx)) as AudioStreamPlayer
	if p:
		p.play()


func music(stream: AudioStream, fade: float = 0.8) -> void:
	if _current and _current.stream == stream and _current.playing:
		return
	var old := _current
	_current = null
	if old:
		var tw := create_tween()
		tw.tween_property(old, "volume_db", -40.0, fade)
		tw.tween_callback(old.stop)
	if stream == null:
		return
	var next := _music_b if old == _music_a else _music_a
	next.stream = stream
	next.volume_db = -40.0
	next.play()
	create_tween().tween_property(next, "volume_db", 0.0, fade)
	_current = next


func announce_wave(n: int) -> void:
	_announcer.stream = round_calls[n - 1] if n <= round_calls.size() else fight_call
	_announcer.play()


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		node.pressed.connect(play.bind(&"click"))
		node.mouse_entered.connect(func():
			if not node.disabled:
				play(&"hover"))

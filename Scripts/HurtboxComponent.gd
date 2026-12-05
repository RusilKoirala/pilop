class_name HurtboxComponent
extends Area2D

signal hurt(amount: float, source)

@export var damage_multiplier: float = 1.0
@export var invulnerable: bool = false
@export var tick_time: float = 0.5

var health: HealthComponent
var _body: Node
var _tick := 0.0

func _ready() -> void:
	_body = get_parent()
	health = _body.get_node_or_null("Health")
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0 or invulnerable:
		return
	for area in get_overlapping_areas():
		if area.is_in_group("hitbox"):
			_take_hit(area)
			return

func _on_area_entered(area: Area2D) -> void:
	if invulnerable or not area.is_in_group("hitbox"):
		return
	_take_hit(area)

func _take_hit(area: Area2D) -> void:
	if invulnerable:
		return
	_tick = tick_time
	var incoming: float = area.damage * damage_multiplier
	if health:
		health.damage(incoming)
	hurt.emit(incoming, area.source_node)
	if area.has_method("on_hit"):
		area.on_hit()

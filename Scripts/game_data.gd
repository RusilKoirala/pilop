extends Node

const SAVE_PATH := "user://save.cfg"

const PERM_MAX := 10

const PERM_NAMES :=  {
	"max_hp": "+10 Max HP",
	"damage": "+2 Damage",
	"speed": "+5% Speed",
	"gold_gain": "+20% Gold",
	"start_heal":"Better Pickups",
}


const PERM_COST :=  {
	"max_hp": 30,
	"damage": 40,
	"speed": 35,
	"gold_gain": 50,
	"start_heal": 25,
}

var gold := 0
var best_wave := 0
var run_gold := 0
var perm := {}
var daggers := false

func _ready() -> void:
	for k in PERM_COST:
		perm[k]=0
	load_game()

func add_gold(amount: int)-> void:
	var g := int(round(amount * (1.0 + perm.gold_gain * 0.2)))
	run_gold += g
	gold += g

func end_run(wave:int)-> void:
	best_wave = maxi(best_wave, wave)
	run_gold = 0
	save_game()



func cost_of(key: String)-> int:
	return int(PERM_COST[key] * pow(1.5, perm[key]))


func can_buy(key: String) -> bool:
	return perm[key] < PERM_MAX and gold >= cost_of(key)

func buy(key: String)-> bool:
	if not can_buy(key):
		return false 
	gold -= cost_of(key)
	perm[key] += 1 
	save_game()
	return true

func apply_to_player(p) -> void:
	p.health.set_max_health(p.health.max_health + perm.max_hp * 10 , true)
	p.attack_hitbox.damage += perm.damage * 2 
	p.move_speed *= 1.0 + perm.speed * 0.05
	

func save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "gold", gold)
	cfg.set_value("meta", "best_wave", best_wave)
	cfg.set_value("meta", "perm", perm)
	cfg.set_value("meta", "daggers", daggers)
	cfg.save(SAVE_PATH)

func load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	gold = cfg.get_value("meta", "gold", 0)
	best_wave = cfg.get_value("meta", "best_wave", 0)
	daggers = cfg.get_value("meta", "daggers", false)
	var saved: Dictionary = cfg.get_value("meta", "perm", {})
	for k in saved:
		if perm.has(k):
			perm[k]= saved[k]

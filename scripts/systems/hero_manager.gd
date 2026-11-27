extends Node

signal hero_hired(hero: Hero)

const HIRE_PRICE_STEP := 200

@onready var heroes_database := load("res://resources/hero_database.tres") as HeroDatabase
@onready var guild_heroes : Array[Hero]

var hero_panel : HeroPanel
var _hired_count := 0

func _ready() -> void:
	
	for hero_data in heroes_database.heroes:
		guild_heroes.append(Hero.create_from_data(hero_data))

func get_hire_price() -> int:
	return HIRE_PRICE_STEP * (_hired_count + 1)

func hire_hero() -> void:
	var price := get_hire_price()
	if GameState.gold < price:
		return

	_hired_count += 1
	var hero := Hero.new()
	hero.name = "Новобранец %d" % _hired_count
	hero.intelligence = randi_range(1, 6)
	guild_heroes.append(hero)
	GameState.gold -= price
	hero_hired.emit(hero)

func set_hero_panel(panel : HeroPanel) -> void:
	hero_panel = panel

func return_hero_into_stuck(hero : Hero) -> void:
	make_hero_available(hero, true)

func make_hero_available(hero: Hero, available: bool) -> void:
	if is_instance_valid(hero_panel):
		hero_panel.set_hero_available(hero, available)

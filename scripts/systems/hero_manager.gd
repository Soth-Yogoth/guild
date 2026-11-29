extends Node

signal hero_hired(hero: Hero)
signal dungeon_party_changed

const HIRE_PRICE_STEP := 200

@onready var heroes_database := load("res://resources/hero_database.tres") as HeroDatabase
@onready var guild_heroes : Array[Hero]

var _hired_count := 0
var _dungeon_party: Array[Hero]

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

func is_hero_available(hero: Hero) -> bool:
	return hero != null and hero not in _dungeon_party and hero not in QuestManager.current_party \
		and not QuestManager.is_hero_on_mission(hero)

func replace_dungeon_hero(previous: Hero, replacement: Hero) -> void:
	if previous == replacement or (replacement != null and not is_hero_available(replacement)):
		return
	_dungeon_party.erase(previous)
	if replacement != null:
		_dungeon_party.append(replacement)
	dungeon_party_changed.emit()

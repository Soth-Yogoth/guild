extends Node

signal hero_hired()
signal hero_died()

@onready var heroes_database := load("res://resources/hero_database.tres") as HeroDatabase
@onready var guild_heroes : Array[Hero]

var hero_candidate : Hero

func _ready() -> void:
	
	for hero_data in heroes_database.heroes:
		guild_heroes.append(Hero.create_from_data(hero_data))

func is_hero_available(hero: Hero) -> bool:
	return hero != null and hero in guild_heroes and not DungeonManager.is_hero_assigned(hero) \
		and hero not in QuestManager.current_party \
		and not QuestManager.is_hero_on_mission(hero)

func remove_dead_hero(hero: Hero) -> void:
	
	if hero not in guild_heroes:
		return
		
	guild_heroes.erase(hero)
	hero_died.emit()
	
func generate_hero_candidate() -> Hero:
	
	hero_candidate = Hero.new()
	
	hero_candidate.name = "Герой"
	hero_candidate.hp_max = 8
	hero_candidate.hp_current = hero_candidate.hp_max
	hero_candidate.energy = 8

	var stats: Array[int] = [1, 1, 1]
	var bonus_points := randi_range(3, 5)
	for _point in range(bonus_points):
		stats[randi_range(0, stats.size() - 1)] += 1
		
	hero_candidate.atk = stats[0]
	hero_candidate.luck = stats[1]
	hero_candidate.intelligence = stats[2]

	return hero_candidate
	
func has_hiring_capacity() -> bool:
	return guild_heroes.size() < GameState.hero_limit

func hire_candidate() -> bool:
	
	if hero_candidate == null or not has_hiring_capacity():
		return false

	guild_heroes.append(hero_candidate)
	hero_candidate = null
	hero_hired.emit()
	return true

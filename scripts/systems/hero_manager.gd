extends Node

signal hero_hired()
signal hero_died()
signal activities_changed

enum Activity { NONE, TRAINING, STUDY }

const ACTIVITY_BONUS := 2

@onready var heroes_database := load("res://resources/hero_database.tres") as HeroDatabase
@onready var guild_heroes : Array[Hero]

var hero_candidate : Hero
var _activities: Dictionary[Hero, Activity]

func _ready() -> void:
	
	for hero_data in heroes_database.heroes:
		guild_heroes.append(Hero.create_from_data(hero_data))

func is_hero_available(hero: Hero) -> bool:
	return hero != null and hero in guild_heroes and not DungeonManager.is_hero_assigned(hero) \
		and hero not in _activities \
		and hero not in QuestManager.current_party \
		and not QuestManager.is_hero_on_mission(hero)

func get_activity(hero: Hero) -> Activity:
	return _activities.get(hero, Activity.NONE)

func can_start_activity(hero: Hero) -> bool:
	return is_hero_available(hero) and hero.fatique == Hero.FATIQUE.NO

func start_activity(hero: Hero, activity: Activity) -> void:
	if activity == Activity.NONE or not can_start_activity(hero):
		return
	_activities[hero] = activity
	activities_changed.emit()

func complete_daily_activities() -> void:
	var had_activities := not _activities.is_empty()
	for hero in guild_heroes:
		# Active outings clear their bonuses after calculating the result.
		if QuestManager.is_hero_on_mission(hero) or DungeonManager.is_hero_on_expedition(hero):
			continue

		match get_activity(hero):
			Activity.TRAINING:
				hero.set_activity_bonuses(ACTIVITY_BONUS, 0)
			Activity.STUDY:
				hero.set_activity_bonuses(0, ACTIVITY_BONUS)
			Activity.NONE:
				hero.set_activity_bonuses(0, 0)

	_activities.clear()
	if had_activities:
		activities_changed.emit()

func update_daily_energy(amount: int) -> void:
	
	for hero in guild_heroes:
		if QuestManager.is_hero_on_mission(hero) or DungeonManager.is_hero_on_expedition(hero):
			hero.energy -= 1
		elif is_hero_available(hero):
			hero.energy += amount

func restore_daily_health(amount: int) -> void:
	
	if amount <= 0:
		return
		
	for hero in guild_heroes:
		if not is_hero_available(hero):
			continue
		var max_health := mini(hero.hp_max, HeroData.max_value)
		if hero.hp_current < max_health:
			hero.hp_current = mini(hero.hp_current + amount, max_health)

func remove_dead_hero(hero: Hero) -> void:
	
	if hero not in guild_heroes:
		return
		
	guild_heroes.erase(hero)
	_activities.erase(hero)
	hero_died.emit()
	
func generate_hero_candidate() -> Hero:
	
	hero_candidate = Hero.new()
	
	hero_candidate.name = "Герой"
	hero_candidate.hp_max = 8
	hero_candidate.hp_current = hero_candidate.hp_max

	var stats: Array[int] = [1, 1, 1]
	var bonus_points := randi_range(3, 5)
	for _point in range(bonus_points):
		stats[randi_range(0, stats.size() - 1)] += 1
		
	hero_candidate.atk = stats[0]
	hero_candidate.luck = stats[1]
	hero_candidate.intellect = stats[2]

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

extends Node

signal day_started

var day := 0
var quests_per_day := 2

func start_new_day() -> void:
	
	day += 1
	
	GameState.gold -= GameState.get_daily_meal_cost()
	GameState.fame = move_toward(GameState.fame, 0, 1)
	
	var meal_healing := GameState.get_daily_meal_healing()
	HeroManager.restore_daily_health(meal_healing)
	HeroManager.update_daily_energy(meal_healing)
	HeroManager.complete_daily_activities()
	
	QuestManager.advance_quest_deadlines()
	QuestManager.advance_missions()
	DungeonManager.advance_expeditions()
	
	QuestManager.update_available_quests(quests_per_day)
	day_started.emit()

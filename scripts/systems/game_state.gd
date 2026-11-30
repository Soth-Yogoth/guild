extends Node

signal gold_changed(amount: int)
signal meal_changed
signal famous_changed(amount: int)
signal hero_limit_changed(amount: int)

enum Meal { NONE, MODEST, HEARTY, LUXURIOUS }

const MEAL_COSTS := {
	Meal.NONE: 0,
	Meal.MODEST: 20,
	Meal.HEARTY: 80,
	Meal.LUXURIOUS: 250,
}
const MEAL_HEALING := {
	Meal.NONE: 0,
	Meal.MODEST: 1,
	Meal.HEARTY: 2,
	Meal.LUXURIOUS: 8,
}

var famous := 10:
	set(value):
		famous = value
		famous_changed.emit(famous)

var gold := 100:
	set(value):
		if value == gold:
			return
		gold = value
		gold_changed.emit(gold)

var guild_meal := Meal.MODEST:
	set(value):
		if value == guild_meal:
			return
		guild_meal = value
		meal_changed.emit()
		
var hero_limit := 10:
	set(value):
		hero_limit = value
		hero_limit_changed.emit(hero_limit)

func get_daily_meal_cost() -> int:
	return MEAL_COSTS[guild_meal]

func get_daily_meal_healing() -> int:
	return MEAL_HEALING[guild_meal]

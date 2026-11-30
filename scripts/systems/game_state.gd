extends Node

signal gold_changed(amount: int)
signal meal_changed

enum Meal { NONE, MODEST, HEARTY, LUXURIOUS }

const MEAL_COSTS := {
	Meal.NONE: 0,
	Meal.MODEST: 20,
	Meal.HEARTY: 80,
	Meal.LUXURIOUS: 250,
}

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

func get_daily_meal_cost() -> int:
	return MEAL_COSTS[guild_meal]

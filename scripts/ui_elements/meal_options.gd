extends HBoxContainer

@onready var _buttons: Dictionary[GameState.Meal, TextureButton] = {
	GameState.Meal.NONE: $NoMeal/VBoxContainer/MealButton,
	GameState.Meal.MODEST: $ModestMeal/VBoxContainer/MealButton,
	GameState.Meal.HEARTY: $HeartyMeal/VBoxContainer/MealButton,
	GameState.Meal.LUXURIOUS: $LuxuriousMeal/VBoxContainer/MealButton,
}

func _ready() -> void:
	var button_group := ButtonGroup.new()
	for meal in _buttons:
		var button := _buttons[meal]
		button.button_group = button_group
		button.pressed.connect(_select_meal.bind(meal))
	GameState.meal_changed.connect(_refresh_selection)
	_refresh_selection()

func _select_meal(meal: GameState.Meal) -> void:
	GameState.guild_meal = meal

func _refresh_selection() -> void:
	for meal in _buttons:
		_buttons[meal].set_pressed_no_signal(meal == GameState.guild_meal)

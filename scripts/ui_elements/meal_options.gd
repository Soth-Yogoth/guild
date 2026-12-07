extends HBoxContainer

@onready var _icons: Dictionary[GameState.Meal, TextureRect] = {
	GameState.Meal.NONE: $NoMeal,
	GameState.Meal.MODEST: $ModestMeal,
	GameState.Meal.HEARTY: $HeartyMeal,
	GameState.Meal.LUXURIOUS: $LuxuriousMeal,
}
@onready var _selection_frame: TextureRect = %SelectionFrame

func _ready() -> void:
	for meal in _icons:
		var icon := _icons[meal]
		icon.gui_input.connect(_on_meal_input.bind(meal))
		icon.tooltip_text = "%s\nСтоимость в день: %d" % [icon.tooltip_text, GameState.MEAL_COSTS[meal]]
	GameState.meal_changed.connect(_refresh_selection)
	_refresh_selection()

func _on_meal_input(event: InputEvent, meal: GameState.Meal) -> void:
	var mouse_event := event as InputEventMouseButton
	var mouse_click := mouse_event != null \
		and mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.is_pressed()
	if mouse_click or event.is_action_pressed(&"ui_accept"):
		_icons[meal].accept_event()
		GameState.guild_meal = meal

func _refresh_selection() -> void:
	var selected := _icons[GameState.guild_meal]
	if _selection_frame.get_parent() != selected:
		_selection_frame.reparent(selected, false)

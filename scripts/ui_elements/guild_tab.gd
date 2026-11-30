extends Control

@onready var expenses_label: RichTextLabel = %ExpensesLabel
@onready var start_button: Button = %StartDayButton

func _ready() -> void:
	GameState.meal_changed.connect(_refresh_expenses)
	GameManager.day_started.connect(_refresh_start_button_text)
	_refresh_expenses()
	_refresh_start_button_text()

func _refresh_expenses() -> void:
	expenses_label.text = "Расходы: %d[img=28x28]res://assets/img/icons/coin.png[/img]/день" \
		% GameState.get_daily_meal_cost()

func _refresh_start_button_text() -> void:
	start_button.text = "Начать день" if GameManager.day == 0 else "Следующий день"

func _on_start_day_pressed() -> void:
	GameManager.start_new_day()

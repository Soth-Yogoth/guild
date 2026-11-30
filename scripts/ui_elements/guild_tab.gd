extends Control

@onready var gold_label: RichTextLabel = %GoldLabel
@onready var start_button: Button = %StartDayButton

func _on_start_day_pressed() -> void:
	GameManager.start_new_day()
	start_button.text = "Следующий день"

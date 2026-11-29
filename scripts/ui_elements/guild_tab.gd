extends Control

@onready var gold_label: RichTextLabel = %GoldLabel
@onready var start_button: Button = %StartDayButton

func _ready() -> void:
	GameState.gold_changed.connect(_on_gold_changed)
	_on_gold_changed(GameState.gold)

func _on_gold_changed(amount: int) -> void:
	gold_label.text = "[img=56x56]res://assets/img/icons/coin.png[/img]: %d" % amount

func _on_start_day_pressed() -> void:
	GameManager.start_new_day()
	start_button.text = "Следующий день"

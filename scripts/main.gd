extends Control

@onready var new_quest_info_panel := %NewQuestView as NewQuestView
@onready var start_button := %StartDayButton
@onready var gold_label: RichTextLabel = %GoldLabel

var _first_day_pending := true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	GameManager.start_new_day()
	GameState.gold_changed.connect(_on_gold_changed)
	_on_gold_changed(GameState.gold)

func _on_gold_changed(amount: int) -> void:
	gold_label.text = ": %d" % amount

func _on_button_pressed() -> void:
	if not _first_day_pending:
		GameManager.start_new_day()
	_first_day_pending = false
	start_button.text = "Следующий день"
	new_quest_info_panel.try_update_quest()

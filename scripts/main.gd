extends Control

@onready var new_quest_info_panel := %NewQuestView as NewQuestView
@onready var start_button := %StartDayButton
@onready var gold_label: RichTextLabel = %GoldLabel
@onready var tutorial_overlay: TextureRect = %TutorialOverlay

var _first_day_pending := true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	GameManager.start_new_day()
	GameState.gold_changed.connect(_on_gold_changed)
	_on_gold_changed(GameState.gold)

func _on_gold_changed(amount: int) -> void:
	gold_label.text = ": %d (ежедневные расходы: 0)" % amount

func _on_button_pressed() -> void:
	if tutorial_overlay.visible:
		return

	if _first_day_pending:
		tutorial_overlay.show()
		start_button.release_focus()
	else:
		GameManager.start_new_day()
	_first_day_pending = false
	start_button.text = "Следующий день"
	new_quest_info_panel.try_update_quest()

func _on_tutorial_overlay_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		tutorial_overlay.accept_event()
		tutorial_overlay.hide()

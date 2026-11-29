class_name NewQuestView extends Control

@onready var new_quest_info_panel := %NewQuestInfoPanel
@onready var person := %Person
var quest : Quest
var _offer_transition: Tween

func _ready() -> void:
	GameManager.day_started.connect(try_update_quest)

func _on_quest_answered() -> void:
	try_update_quest()

func try_update_quest() -> bool:
	if _offer_transition != null:
		_offer_transition.kill()

	new_quest_info_panel.set_interactive(false)
	new_quest_info_panel.modulate = Color.TRANSPARENT
	person.modulate = Color.TRANSPARENT

	quest = QuestManager.take_available()
	if quest == null:
		return false

	_offer_transition = create_tween()
	_offer_transition.tween_interval(0.5)
	_offer_transition.tween_callback(new_quest_info_panel.fill.bind(quest))
	_offer_transition.tween_property(new_quest_info_panel, "modulate", Color.WHITE, 1.0)
	_offer_transition.parallel().tween_property(person, "modulate", Color.WHITE, 1.0)
	_offer_transition.tween_callback(new_quest_info_panel.set_interactive.bind(true))
	return true

extends Control

@onready var quest_view: QuestView = %QuestView
@onready var detail_container: PanelContainer = %QuestDeatailContainer

func _ready() -> void:
	UiManager.quest_selected.connect(_show_quest)
	QuestManager.on_quest_removed.connect(_on_quest_removed)
	detail_container.set_drag_forwarding(Callable(), _can_drop_quest, _drop_quest)

func _show_quest(quest: Quest) -> void:
	if not is_visible_in_tree() or quest not in QuestManager.get_accepted_quests():
		return
	QuestManager.set_current_quest(quest)
	quest_view.fill(quest)
	quest_view.show()

func _close_quest() -> void:
	quest_view.hide()
	QuestManager.set_current_quest(null)

func _on_quest_removed(quest: Quest) -> void:
	if quest == QuestManager.current_quest:
		_close_quest()

func _can_drop_quest(_position: Vector2, data: Variant) -> bool:
	return data is Quest and data in QuestManager.get_accepted_quests()

func _drop_quest(_position: Vector2, quest: Quest) -> void:
	_show_quest(quest)

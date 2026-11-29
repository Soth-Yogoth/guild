extends PanelContainer

signal quest_selected(quest: Quest)

const QUEST_CARD := preload("res://scenes/preview/quest_preview.tscn")

@onready var accepted: VBoxContainer = %AcceptedQuests
@onready var started: VBoxContainer = %StartedQuests
@onready var completed: VBoxContainer = %CompletedQuests

var _cards: Dictionary[Quest, QuestPreview] = {}

func _ready() -> void:
	QuestManager.on_quest_accepted.connect(_add_quest)
	QuestManager.on_quest_started.connect(_move_quest.bind(started))
	QuestManager.on_quest_finished.connect(_move_quest.bind(completed))
	QuestManager.on_quest_removed.connect(_remove_quest)
	for quest in QuestManager.get_accepted_quests():
		_add_quest(quest)

func _add_quest(quest: Quest) -> void:
	var list := accepted
	match quest.status:
		Quest.IN_PROGRESS: list = started
		Quest.COMPLETED: list = completed
	var card := QUEST_CARD.instantiate() as QuestPreview
	card.quest_selected.connect(quest_selected.emit)
	list.add_child(card)
	card.fill(quest)
	_cards[quest] = card

func _move_quest(quest: Quest, list: VBoxContainer) -> void:
	var card: QuestPreview = _cards.get(quest)
	if card != null:
		card.reparent(list, false)

func _remove_quest(quest: Quest) -> void:
	var card: QuestPreview = _cards.get(quest)
	if card != null:
		_cards.erase(quest)
		card.get_parent().remove_child(card)
		card.queue_free()

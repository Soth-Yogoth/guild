extends Control

@onready var container := %QuestItemsContainer
const quest_menu_item_scene := preload("res://scenes/preview/quest_preview.tscn")

func _ready() -> void:
	
	var quests = QuestManager.get_accepted_quests()
	QuestManager.on_quest_accepted.connect(add_quest)
	QuestManager.on_quest_reward_claimed.connect(remove_quest)
	
	for quest in quests:
		add_quest(quest)
		
func add_quest(quest) -> void:
	
	var quest_preview := quest_menu_item_scene.instantiate() as QuestPreview
	
	container.add_child(quest_preview)
	quest_preview.fill(quest)

func remove_quest(quest: Quest) -> void:
	for card in container.get_children():
		if card is QuestPreview and card.quest == quest:
			container.remove_child(card)
			card.queue_free()
			return

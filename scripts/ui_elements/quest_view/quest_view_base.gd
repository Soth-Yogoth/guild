class_name QuestView extends Control

@onready var title_label: RichTextLabel = %TitleLabel
@onready var description_label := get_node_or_null("%ContentLabel") as RichTextLabel
@onready var deadline_label: RichTextLabel = %DeadlineLabel
@onready var status_label := get_node_or_null("%StatusLabel") as Label

var quest : Quest

func _format_completion_reward(reward: Quest.Reward, compact: bool = false) -> String:
	var parts := PackedStringArray()
	if reward.money != 0:
		var money_suffix := "[img=12x12]res://assets/img/icons/coin.png[/img]" if compact else " зол."
		parts.append(str(reward.money) + money_suffix)
	if reward.fame != 0:
		parts.append("%+d изв." % reward.fame if compact else "%+d к известности" % reward.fame)
	if reward.exp != 0:
		parts.append("%+d оп." % reward.exp if compact else "%+d к опыту каждого героя" % reward.exp)
	return ", ".join(parts) if not parts.is_empty() else "нет"

func fill(quest: Quest) -> void:
	
	if quest == null:
		print("quest is null")
		return
	
	if self.quest != quest:
		if self.quest != null:
			self.quest.progress_changed.disconnect(_refresh_quest_state)
		self.quest = quest
		quest.progress_changed.connect(_refresh_quest_state)
	
	title_label.text = quest.title
	if description_label != null:
		description_label.text = quest.description
	_refresh_quest_state()

func _refresh_quest_state() -> void:
	deadline_label.text = "Осталось %d дн." % quest.deadline
	if status_label == null:
		return

	deadline_label.visible = quest.status == Quest.ACCEPTED
	match quest.status:
		Quest.ACCEPTED:
			status_label.text = "Принято"
		Quest.IN_PROGRESS:
			status_label.text = "Выполняется"
		Quest.COMPLETED:
			status_label.text = "Завершено"

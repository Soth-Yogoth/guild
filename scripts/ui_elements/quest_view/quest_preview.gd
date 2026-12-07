class_name QuestPreview extends QuestView

signal quest_selected(quest: Quest)

const DRAG_PREVIEW := "res://assets/img/hidden_object.png"
var _click_pending := false

@onready var reward_label: RichTextLabel = %RewardLabel

func _get_drag_data(_position: Vector2) -> Variant:
	_click_pending = false
	if quest == null:
		return null
		
	var preview := TextureRect.new()
	preview.texture = load(DRAG_PREVIEW)
	
	set_drag_preview(preview)
	
	return quest
	
func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return

	if event.pressed:
		_click_pending = quest != null
		return

	var open_details: bool = _click_pending and not event.canceled and quest != null \
		and Rect2(Vector2.ZERO, size).has_point(event.position)
	_click_pending = false
	if open_details:
		accept_event()
		quest_selected.emit(quest)
		
func _refresh_quest_state() -> void:
	super._refresh_quest_state()
	if quest.status == Quest.COMPLETED:
		var reward := quest.get_completion_reward()
		reward_label.text = "Награда: " + _format_completion_reward(reward, true)
		tooltip_text = "Награда: " + _format_completion_reward(reward)
	else:
		reward_label.text = "Награда: %d[img=12x12]res://assets/img/icons/coin.png[/img]" % quest.reward_money
		tooltip_text = ""
	match quest.status:
		Quest.ACCEPTED: %Panel.self_modulate = Color(0.75, 0.5, 0.275, 1.0)
		Quest.IN_PROGRESS: %Panel.self_modulate = Color(0.5, 0.275, 0.275, 1.0)
		Quest.COMPLETED: %Panel.self_modulate = Color(0.275, 0.5, 0.275, 1.0)

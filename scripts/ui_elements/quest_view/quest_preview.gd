class_name QuestPreview extends QuestView

signal quest_selected(quest: Quest)

var preview_dragable_scene = preload("res://scenes/preview/quest_preview_dragged.tscn")
var _click_pending := false

@onready var reward_label: RichTextLabel = %RewardLabel

func _ready() -> void:
	title_label = %TitleLabel
	deadline_label = %DeadlineLabel

func _get_drag_data(pos) -> Variant:
	_click_pending = false
	if quest == null:
		return null
	var preview_dragable_instance := preview_dragable_scene.instantiate() as QuestPreviewDragged
	set_drag_preview(preview_dragable_instance)
	preview_dragable_instance.fill(quest)
	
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
	var reward := quest.get_completion_reward() if quest.status == Quest.COMPLETED else quest.reward
	reward_label.text = "Награда: %d[img=12x12]res://assets/img/icons/coin.png[/img]" % reward
	match quest.status:
		Quest.ACCEPTED: %Panel.self_modulate = Color(0.75, 0.5, 0.275, 1.0)
		Quest.IN_PROGRESS: %Panel.self_modulate = Color(0.5, 0.275, 0.275, 1.0)
		Quest.COMPLETED: %Panel.self_modulate = Color(0.275, 0.5, 0.275, 1.0)

extends PanelContainer

const DIFFICULTY_LABELS := {
	Dungeon.Difficulty.LOW: "низкая",
	Dungeon.Difficulty.MEDIUM: "средняя",
	Dungeon.Difficulty.HIGH: "высокая",
}
const ICON_SIZE := Vector2(60, 60)
const UNKNOWN_ARTIFACT := preload("res://assets/img/hidden_object.png")

@onready var title_label: RichTextLabel = %DungeonTitleLabel
@onready var description_label: RichTextLabel = %DungeonDescription
@onready var difficulty_label: RichTextLabel = %DifficultLabel
@onready var time_label: RichTextLabel = %TimeLabel
@onready var research_label: RichTextLabel = %ResearchPercent
@onready var artifact_scroll: ScrollContainer = %ScrollContainer
@onready var artifact_grid: GridContainer = %GridContainer
@onready var status_label: Label = %ExpeditionStatus
@onready var start_button: Button = %StartExpeditionButton
@onready var _default_title := title_label.text
@onready var _default_description := description_label.text

var _dungeon: Dungeon

func _ready() -> void:
	start_button.pressed.connect(_start_expedition)
	DungeonManager.party_changed.connect(_refresh_start_button)

func fill(dungeon: Dungeon) -> void:
	if _dungeon != dungeon:
		artifact_scroll.scroll_vertical = 0
		_dungeon = dungeon

	title_label.text = _default_title if dungeon.title.is_empty() else dungeon.title
	description_label.text = _default_description if dungeon.description.is_empty() else dungeon.description
	difficulty_label.text = "Сложность: %s" % DIFFICULTY_LABELS[dungeon.difficulty]
	time_label.text = "Время в пути: %d дн." % dungeon.travel_time if dungeon.travel_time > 0 \
		else "Время в пути: —"
	_show_artifacts(dungeon)
	status_label.text = _get_expedition_status(dungeon)
	status_label.visible = not status_label.text.is_empty()
	start_button.visible = DungeonManager.is_open(dungeon)
	_refresh_start_button()

func _refresh_start_button() -> void:
	start_button.disabled = not DungeonManager.can_start_expedition(_dungeon)

func _start_expedition() -> void:
	DungeonManager.start_expedition(_dungeon)

func _show_artifacts(dungeon: Dungeon) -> void:
	var artifact_count := dungeon.artifacts.size()
	artifact_scroll.visible = artifact_count > 0
	while artifact_grid.get_child_count() < artifact_count:
		artifact_grid.add_child(TextureRect.new())

	var discovered_count := 0
	for index in range(artifact_grid.get_child_count()):
		var icon := artifact_grid.get_child(index) as TextureRect
		icon.visible = index < artifact_count
		if not icon.visible:
			continue
		var artifact := dungeon.artifacts[index]
		var copies := DungeonManager.get_artifact_count(dungeon, artifact)
		icon.custom_minimum_size = ICON_SIZE
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_PASS
		icon.texture = artifact.sprite if copies > 0 else UNKNOWN_ARTIFACT
		icon.tooltip_text = "%s ×%d" % [artifact.title, copies] if copies > 0 \
			else "Неизвестный артефакт"
		if copies > 0:
			discovered_count += 1
	var percent := roundi(100.0 * discovered_count / artifact_count) if artifact_count > 0 else 0
	research_label.text = "Исследовано: %d%%" % percent

func _get_expedition_status(dungeon: Dungeon) -> String:
	if dungeon.is_lock:
		return "Подземелье закрыто."
	var expedition := DungeonManager.get_expedition(dungeon)
	if expedition != null:
		return "Экспедиция в пути. Осталось дней: %d." % expedition.days_remaining
	return ""

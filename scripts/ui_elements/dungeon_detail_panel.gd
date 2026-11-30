extends PanelContainer

const DIFFICULTY_LABELS := {
	Dungeon.Difficulty.LOW: "низкая",
	Dungeon.Difficulty.MEDIUM: "средняя",
	Dungeon.Difficulty.HIGH: "высокая",
}
const RARE_LABELS := {
	Artifact.rare.ORDINARY: "обычный",
	Artifact.rare.UNUSUAL: "[color=green]необычный[/color]",
	Artifact.rare.RARE: "[color=blue]редкий[/color]",
	Artifact.rare.EPIC: "[color=violet]эпический[/color]",
	Artifact.rare.LEGENDARY: "[color=orange]легендарный[/color]",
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

@onready var get_access_button: Button = %GetAccessButton
@onready var start_button: Button = %StartExpeditionButton
@onready var purchase_dialog: ConfirmationDialog = $PurchaseAccessDialog
@onready var insufficient_funds_dialog: AcceptDialog = $InsufficientFundsDialog

@onready var _default_title := title_label.text
@onready var _default_description := description_label.text

var _dungeon: Dungeon
var _pending_purchase: Dungeon

func _ready() -> void:
	get_access_button.pressed.connect(_get_access_dungeon)
	purchase_dialog.confirmed.connect(_confirm_purchase)
	purchase_dialog.canceled.connect(_cancel_purchase)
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
	
	get_access_button.visible = DungeonManager.can_buy_access(dungeon)

func _get_access_dungeon() -> void:
	if not DungeonManager.can_buy_access(_dungeon):
		return
	if GameState.gold < _dungeon.unlock_price:
		_show_insufficient_funds(_dungeon)
		return
	_pending_purchase = _dungeon
	purchase_dialog.dialog_text = "Вы хотите купить разрешение на экспедиции в %s? Это будет стоить вам %d" \
		% [_dungeon.title, _dungeon.unlock_price]
	purchase_dialog.popup_centered()

func _confirm_purchase() -> void:
	var dungeon := _pending_purchase
	_pending_purchase = null
	if not DungeonManager.can_buy_access(dungeon):
		return
	if not DungeonManager.buy_access(dungeon):
		_show_insufficient_funds.call_deferred(dungeon)

func _cancel_purchase() -> void:
	_pending_purchase = null

func _show_insufficient_funds(dungeon: Dungeon) -> void:
	insufficient_funds_dialog.dialog_text = "У вас недостаточно средств для оплаты разрешения на экспедиции в %s" \
		% dungeon.title
	insufficient_funds_dialog.popup_centered()

func _refresh_start_button() -> void:
	start_button.disabled = not DungeonManager.can_start_expedition(_dungeon)

func _start_expedition() -> void:
	DungeonManager.start_expedition(_dungeon)

func _show_artifacts(dungeon: Dungeon) -> void:
	
	var artifact_count := dungeon.artifacts.size()
	while artifact_grid.get_child_count() < artifact_count:
		artifact_grid.add_child(ArtifactIcon.new())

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
		var artifact_name := artifact.title.replace("[", "[lb]") if copies > 0 else "Неизвестный артефакт"
		icon.tooltip_text = "%s, %s" % [artifact_name, RARE_LABELS[artifact.self_rare]]
			
		if copies > 0:
			discovered_count += 1
			
	var percent := roundi(100.0 * discovered_count / artifact_count) if artifact_count > 0 else 0
	research_label.text = "Исследовано: %d%%" % percent

func _get_expedition_status(dungeon: Dungeon) -> String:
	
	if dungeon.is_lock:
		return "Подземелье закрыто. Повышайте известность Гильдии, чтобы получить доступ к нему."
		
	var expedition := DungeonManager.get_expedition(dungeon)
	if expedition != null:
		return "Экспедиция в пути. Осталось дней: %d." % expedition.days_remaining
	return ""

class ArtifactIcon extends TextureRect:
	func _make_custom_tooltip(for_text: String) -> Control:
		if for_text.is_empty():
			return null
		var label := RichTextLabel.new()
		label.bbcode_enabled = true
		label.fit_content = true
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.scroll_active = false
		label.text = for_text
		return label

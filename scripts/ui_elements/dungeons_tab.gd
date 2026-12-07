extends Control

const DungeonDetailPanel := preload("res://scripts/ui_elements/dungeon_detail_panel.gd")

@onready var details: DungeonDetailPanel = %DungeonDetailPanel
@onready var hero_slots: HBoxContainer = %HeroSlotsContainer
@onready var access_badges: Dictionary[Dungeon, Control] = {
	DungeonManager.DUNGEON_B: %DungeonB.get_node("Button"),
	DungeonManager.DUNGEON_C: %DungeonC.get_node("Button2"),
	DungeonManager.DUNGEON_D: %DungeonD.get_node("Button3"),
}

var _selected_dungeon: Dungeon

func _ready() -> void:
	%DungeonA.pressed.connect(_select_dungeon.bind(DungeonManager.DUNGEON_A))
	%DungeonB.pressed.connect(_select_dungeon.bind(DungeonManager.DUNGEON_B))
	%DungeonC.pressed.connect(_select_dungeon.bind(DungeonManager.DUNGEON_C))
	%DungeonD.pressed.connect(_select_dungeon.bind(DungeonManager.DUNGEON_D))
	DungeonManager.expedition_changed.connect(_on_expedition_changed)
	DungeonManager.dungeon_unlocked.connect(_on_dungeon_unlocked)
	for dungeon in access_badges:
		var badge := access_badges[dungeon]
		badge.get_node("RichTextLabel").text = "%d[img=12x12]res://assets/img/icons/famous.png[/img]" % dungeon.required_fame
		badge.visible = dungeon.is_lock
	_select_dungeon(DungeonManager.DUNGEON_A)

func _select_dungeon(dungeon: Dungeon) -> void:
	if _selected_dungeon == dungeon:
		return
	_selected_dungeon = dungeon
	_refresh_expedition()

func _on_expedition_changed(dungeon: Dungeon) -> void:
	if _selected_dungeon == dungeon:
		_refresh_expedition()

func _on_dungeon_unlocked(dungeon: Dungeon) -> void:
	if dungeon in access_badges:
		access_badges[dungeon].hide()
	if _selected_dungeon == dungeon:
		_refresh_expedition()

func _refresh_expedition() -> void:
	details.fill(_selected_dungeon)
	hero_slots.visible = DungeonManager.is_open(_selected_dungeon)
	if not hero_slots.visible:
		return
	var expedition := DungeonManager.get_expedition(_selected_dungeon)
	var party := expedition.party if expedition != null else DungeonManager.get_draft_party()
	for index in range(hero_slots.get_child_count()):
		var slot := hero_slots.get_child(index) as QuestHeroSlot
		var hero := party[index] if index < party.size() else null
		slot.show_assignment(hero, expedition != null)

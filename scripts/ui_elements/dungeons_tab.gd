extends Control

const DungeonDetailPanel := preload("res://scripts/ui_elements/dungeon_detail_panel.gd")
const DUNGEON_A := preload("res://resources/dungeons/dungeon_A.tres")
const DUNGEON_B := preload("res://resources/dungeons/dungeon_B.tres")
const DUNGEON_C := preload("res://resources/dungeons/dungeon_C.tres")
const DUNGEON_D := preload("res://resources/dungeons/dungeon_D.tres")

@onready var details: DungeonDetailPanel = %DungeonDetailPanel
@onready var hero_slots: HBoxContainer = %HeroSlotsContainer
@onready var dungeon_b_access_badge: Control = %DungeonB.get_node("Button")

var _selected_dungeon: Dungeon

func _ready() -> void:
	%DungeonA.pressed.connect(_select_dungeon.bind(DUNGEON_A))
	%DungeonB.pressed.connect(_select_dungeon.bind(DUNGEON_B))
	%DungeonC.pressed.connect(_select_dungeon.bind(DUNGEON_C))
	%DungeonD.pressed.connect(_select_dungeon.bind(DUNGEON_D))
	DungeonManager.expedition_changed.connect(_on_expedition_changed)
	DungeonManager.dungeon_unlocked.connect(_on_dungeon_unlocked)
	dungeon_b_access_badge.visible = DUNGEON_B.is_lock
	_select_dungeon(DUNGEON_A)

func _select_dungeon(dungeon: Dungeon) -> void:
	if _selected_dungeon == dungeon:
		return
	_selected_dungeon = dungeon
	_refresh_expedition()

func _on_expedition_changed(dungeon: Dungeon) -> void:
	if _selected_dungeon == dungeon:
		_refresh_expedition()

func _on_dungeon_unlocked(dungeon: Dungeon) -> void:
	if dungeon == DUNGEON_B:
		dungeon_b_access_badge.hide()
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

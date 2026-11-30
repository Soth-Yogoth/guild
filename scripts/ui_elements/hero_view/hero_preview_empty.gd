class_name QuestHeroSlot extends Control

@export var is_dungeon_slot := false

@onready var hero_preview := %HeroPreview as HeroPreview
@onready var _empty_minimum_size := custom_minimum_size

var hero: Hero
var _read_only := false

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	if _read_only:
		return false
	if not is_dungeon_slot:
		var quest := QuestManager.current_quest
		if quest == null or quest.status != Quest.ACCEPTED:
			return false

	if data is Hero:
		return HeroManager.is_hero_available(data)
	if not data is HeroPreview or not data.drag_enabled or data.hero == null:
		return false
	var source_slot := data.get_parent() as QuestHeroSlot
	return source_slot != null and source_slot != self and source_slot.get_parent() == get_parent() \
		and not QuestManager.is_hero_on_mission(data.hero)

func _drop_data(position: Vector2, data: Variant) -> void:
	if not _can_drop_data(position, data):
		return

	var previous_hero := hero
	if data is HeroPreview:
		var source_slot := data.get_parent() as QuestHeroSlot
		_set_hero(data.hero)
		source_slot._set_hero(previous_hero)
		return

	_set_hero(data)
	_update_party(previous_hero, hero)

func _update_party(previous: Hero, replacement: Hero) -> void:
	if is_dungeon_slot:
		DungeonManager.replace_draft_hero(previous, replacement)
	else:
		QuestManager.remove_hero_from_party(previous)
		if replacement != null:
			QuestManager.add_hero_to_party(replacement)

func _set_hero(new_hero: Hero) -> void:
	
	hero = new_hero
	hero_preview.visible = hero != null
	if is_dungeon_slot:
		custom_minimum_size = hero_preview.get_combined_minimum_size() if hero != null else _empty_minimum_size
	if hero == null:
		hero_preview.hero = null
		return

	hero_preview.fill(hero)

func return_hero_to_roster() -> void:
	if _read_only:
		return

	var previous_hero := hero
	_set_hero(null)
	_update_party(previous_hero, null)

func _exit_tree() -> void:
	if is_dungeon_slot and not _read_only and hero != null:
		DungeonManager.replace_draft_hero(hero, null)

func show_assignment(assigned_hero: Hero, read_only: bool) -> void:
	_read_only = read_only
	hero_preview.drag_enabled = not read_only
	hero_preview.remove_button.visible = not read_only
	_set_hero(assigned_hero)

func _on_hero_preview_dragged(preview: HeroPreview) -> void:
	preview.hide()

func _on_hero_preview_drag_lose(preview: HeroPreview) -> void:
	preview.visible = hero != null

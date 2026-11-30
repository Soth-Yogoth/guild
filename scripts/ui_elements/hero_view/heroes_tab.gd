extends Control

const HERO_CARD := preload("res://scenes/ui_elements/hero_view_m.tscn")
const GuildHeroInfo := preload("res://scripts/ui_elements/hero_view/guild_hero_info.gd")

@onready var grid: GridContainer = %GridContainer
@onready var detail_container: PanelContainer = %HeroDetails
@onready var guild_hero_info: GuildHeroInfo = %GuildHeroInfo
@onready var tip_label: RichTextLabel = %TipLabel

func _ready() -> void:
	for hero in HeroManager.guild_heroes:
		_add_hero(hero)
	HeroManager.hero_hired.connect(_add_hero)
	HeroManager.hero_died.connect(_remove_hero)
	DungeonManager.party_changed.connect(_refresh_statuses)
	QuestManager.current_party_reorganised.connect(_refresh_statuses.unbind(1))
	QuestManager.on_quest_finished.connect(_refresh_statuses.unbind(1))
	guild_hero_info.closed.connect(_close_hero)
	detail_container.set_drag_forwarding(Callable(), _can_drop_hero, _drop_hero)

func _add_hero(hero: Hero) -> void:
	var card := HERO_CARD.instantiate() as HeroRosterCard
	card.hero_selected.connect(_show_hero)
	grid.add_child(card)
	card.use_grid_layout()
	card.fill(hero)
	card.show_status(_hero_status(hero))

func _remove_hero(hero: Hero) -> void:
	for card: HeroRosterCard in grid.get_children():
		if card.hero == hero:
			grid.remove_child(card)
			card.queue_free()
			break
	if guild_hero_info.hero == hero:
		_close_hero()

func _show_hero(hero: Hero) -> void:
	tip_label.hide()
	guild_hero_info.fill(hero)
	guild_hero_info.show_status(_hero_status(hero))
	guild_hero_info.show()

func _close_hero() -> void:
	guild_hero_info.clear()
	guild_hero_info.hide()
	tip_label.show()

func _refresh_statuses() -> void:
	for card: HeroRosterCard in grid.get_children():
		card.show_status(_hero_status(card.hero))
	if guild_hero_info.hero != null:
		guild_hero_info.show_status(_hero_status(guild_hero_info.hero))

func _hero_status(hero: Hero) -> String:
	if QuestManager.is_hero_on_mission(hero):
		return "Статус: на задании"
	if DungeonManager.is_hero_on_expedition(hero):
		return "Статус: в экспедиции"
	if not HeroManager.is_hero_available(hero):
		return "Статус: в отряде"
	return "Статус: свободен"

func _can_drop_hero(_position: Vector2, data: Variant) -> bool:
	return data is Hero and data in HeroManager.guild_heroes

func _drop_hero(_position: Vector2, hero: Hero) -> void:
	_show_hero(hero)

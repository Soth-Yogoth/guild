extends Control

const HERO_CARD := preload("res://scenes/ui_elements/hero_view_m.tscn")
const HERO_HIRE_SLOT := preload("res://scenes/ui_elements/hero_empty_m.tscn")

const GuildHeroInfo := preload("res://scripts/ui_elements/hero_view/guild_hero_info.gd")
const HiringHeroInfo := preload("res://scripts/ui_elements/hero_view/hero_detail_view.gd")

@onready var grid: GridContainer = %GridContainer
@onready var detail_container: PanelContainer = %HeroDetails
@onready var guild_hero_info: GuildHeroInfo = %GuildHeroInfo
@onready var hiring_hero_info: HiringHeroInfo = %HiringHeroInfo
@onready var tip_label: RichTextLabel = %TipLabel

func _ready() -> void:
	
	refill_grid()
		
	HeroManager.hero_hired.connect(refill_grid)
	HeroManager.hero_died.connect(refill_grid)
	HeroManager.activities_changed.connect(_refresh_statuses)
	GameState.hero_limit_changed.connect(refill_grid.unbind(1))
	DungeonManager.party_changed.connect(_refresh_statuses)
	QuestManager.current_party_reorganised.connect(_refresh_statuses.unbind(1))
	QuestManager.on_quest_finished.connect(_refresh_statuses.unbind(1))

	detail_container.set_drag_forwarding(Callable(), _can_drop_hero, _drop_hero)

func _add_hero(hero: Hero) -> void:
	
	var card := HERO_CARD.instantiate() as HeroRosterCard
	card.hero_selected.connect(_show_hero)
	grid.add_child(card)
	card.use_grid_layout()
	card.fill(hero)
	card.show_status(_hero_status(hero))

func refill_grid() -> void:
	
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	
	for hero in HeroManager.guild_heroes:
		_add_hero(hero)

	if not HeroManager.has_hiring_capacity():
		if hiring_hero_info.visible:
			hiring_hero_info.hide()
			tip_label.show()
		return

	var hire_button := HERO_HIRE_SLOT.instantiate() as Button
	hire_button.pressed.connect(_show_hiring_panel)
	grid.add_child(hire_button)

func _show_hero(hero: Hero) -> void:
	tip_label.hide()
	hiring_hero_info.hide()
	guild_hero_info.fill(hero)
	guild_hero_info.show_status(_hero_status(hero))
	guild_hero_info.show()

func _close_hero() -> void:
	guild_hero_info.clear()
	guild_hero_info.hide()
	tip_label.show()
	
func _show_hiring_panel() -> void:
	if not HeroManager.has_hiring_capacity():
		return
	var hero := HeroManager.hero_candidate
	if hero == null:
		hero = HeroManager.generate_hero_candidate()
	
	tip_label.hide()
	guild_hero_info.hide()
	hiring_hero_info.show()
	hiring_hero_info.fill(hero)

func _refresh_statuses() -> void:
	
	for child in grid.get_children():
		var card := child as HeroRosterCard
		if card == null:
			continue
		card.show_status(_hero_status(card.hero))
		
	if guild_hero_info.hero != null:
		guild_hero_info.show_status(_hero_status(guild_hero_info.hero))

func _hero_status(hero: Hero) -> String:
	if QuestManager.is_hero_on_mission(hero):
		return "Статус: на задании"
	if DungeonManager.is_hero_on_expedition(hero):
		return "Статус: в экспедиции"
	match HeroManager.get_activity(hero):
		HeroManager.Activity.TRAINING:
			return "Статус: тренируется"
		HeroManager.Activity.STUDY:
			return "Статус: обучается"
	if not HeroManager.is_hero_available(hero):
		return "Статус: в отряде"
	return "Статус: свободен"

func _can_drop_hero(_position: Vector2, data: Variant) -> bool:
	return data is Hero and data in HeroManager.guild_heroes

func _drop_hero(_position: Vector2, hero: Hero) -> void:
	_show_hero(hero)

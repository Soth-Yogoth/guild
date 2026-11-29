extends PanelContainer

const HERO_CARD := preload("res://scenes/ui_elements/hero_view_m.tscn")

@onready var hero_list: VBoxContainer = %HeroList

var _cards: Dictionary[Hero, HeroRosterCard] = {}

func _ready() -> void:
	for hero_card in hero_list.get_children():
		hero_list.remove_child(hero_card)
		hero_card.queue_free()

	HeroManager.hero_hired.connect(_add_hero)
	QuestManager.current_party_reorganised.connect(_refresh_availability)
	QuestManager.on_quest_finished.connect(_on_quest_finished)
	
	for hero in HeroManager.guild_heroes:
		_add_hero(hero)

func _add_hero(hero: Hero) -> void:
	var card := HERO_CARD.instantiate() as HeroRosterCard
	hero_list.add_child(card)
	card.fill(hero)
	_cards[hero] = card
	card.visible = hero not in QuestManager.current_party and not QuestManager.is_hero_on_mission(hero)

func _refresh_availability(party: Array[Hero]) -> void:
	for hero in _cards:
		_cards[hero].visible = hero not in party and not QuestManager.is_hero_on_mission(hero)

func _on_quest_finished(_quest: Quest) -> void:
	_refresh_availability(QuestManager.current_party)

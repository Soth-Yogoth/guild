extends PanelContainer

const HERO_CARD := preload("res://scenes/ui_elements/hero_view_m.tscn")

@onready var hero_list: VBoxContainer = %HeroList

var _cards: Dictionary[Hero, HeroRosterCard] = {}

func _ready() -> void:
	for hero_card in hero_list.get_children():
		hero_list.remove_child(hero_card)
		hero_card.queue_free()

	HeroManager.hero_hired.connect(_sync_roster)
	HeroManager.hero_died.connect(_sync_roster)
	HeroManager.activities_changed.connect(_refresh_availability)
	DungeonManager.party_changed.connect(_refresh_availability)
	QuestManager.current_party_reorganised.connect(_on_quest_party_changed)
	QuestManager.on_quest_finished.connect(_on_quest_finished)
	_sync_roster()

func _sync_roster() -> void:
	for hero in _cards.keys():
		if hero not in HeroManager.guild_heroes:
			_remove_hero(hero)
	for hero in HeroManager.guild_heroes:
		if hero not in _cards:
			_add_hero(hero)

func _add_hero(hero: Hero) -> void:
	var card := HERO_CARD.instantiate() as HeroRosterCard
	hero_list.add_child(card)
	card.fill(hero)
	_cards[hero] = card
	card.visible = HeroManager.is_hero_available(hero)

func _remove_hero(hero: Hero) -> void:
	var card: HeroRosterCard = _cards[hero]
	_cards.erase(hero)
	hero_list.remove_child(card)
	card.queue_free()

func _refresh_availability() -> void:
	for hero in _cards:
		_cards[hero].visible = HeroManager.is_hero_available(hero)

func _on_quest_party_changed(_party: Array[Hero]) -> void:
	_refresh_availability()

func _on_quest_finished(_quest: Quest) -> void:
	_refresh_availability()

extends Control

const HeroTraitsView := preload("res://scripts/ui_elements/hero_view/hero_traits_view.gd")

@onready var hero_name: RichTextLabel = %HeroName
@onready var energy_bar: TextureProgressBar = %EnergyBar
@onready var fatique_indicator: FatiqueIndicator = %FatiqueIndicator
@onready var atk_bonus_icon: TextureRect = %AtkBonusIcon
@onready var intellect_bonus_icon: TextureRect = %IntellectBonusIcon
@onready var level_label: RichTextLabel = %LevelLabel
@onready var experience_bar: TextureProgressBar = %ExperienceBar
@onready var status_label: RichTextLabel = %StatusLabel
@onready var stats := %HeroStats
@onready var hero_traits: HeroTraitsView = %HeroTraits
@onready var train_button: Button = %TrainButton
@onready var learn_button: Button = %LearnButton

var hero: Hero

func _ready() -> void:
	fatique_indicator.hide_fatique()
	train_button.pressed.connect(_start_activity.bind(HeroManager.Activity.TRAINING))
	learn_button.pressed.connect(_start_activity.bind(HeroManager.Activity.STUDY))

func fill(hero_data: Hero) -> void:
	if hero != hero_data:
		if hero != null:
			hero.stats_changed.disconnect(_refresh_stats)
		hero = hero_data
		hero.stats_changed.connect(_refresh_stats)
	hero_name.text = hero.name
	_refresh_stats()

func show_status(status: String) -> void:
	status_label.text = status
	_refresh_activity_buttons()

func _refresh_activity_buttons() -> void:
	var available := HeroManager.can_start_activity(hero)
	train_button.disabled = not available
	learn_button.disabled = not available

func _start_activity(activity: HeroManager.Activity) -> void:
	HeroManager.start_activity(hero, activity)

func clear() -> void:
	if hero != null:
		hero.stats_changed.disconnect(_refresh_stats)
		hero = null
	fatique_indicator.hide_fatique()
	atk_bonus_icon.hide()
	intellect_bonus_icon.hide()
	hero_traits.fill([])

func _refresh_stats() -> void:
	stats.fill(hero)
	energy_bar.value = hero.energy
	atk_bonus_icon.visible = hero.bonus_atk > 0
	intellect_bonus_icon.visible = hero.bonus_intellect > 0
	_refresh_activity_buttons()
	match hero.fatique:
		Hero.FATIQUE.NO: fatique_indicator.hide_fatique()
		Hero.FATIQUE.FULL: fatique_indicator.show_fatique_full()
		_: fatique_indicator.show_fatique(hero.fatique)
	_refresh_experience()
	hero_traits.fill(hero.traits)

func _refresh_experience() -> void:
	
	level_label.text = "LvL.: %d" % hero.level
	
	if hero.level >= hero.exp_to_level_up.size():
		
		experience_bar.value = experience_bar.max_value
		experience_bar.tooltip_text = ""
		
		return

	var level_start := hero.exp_to_level_up[hero.level - 1]
	var level_end := hero.exp_to_level_up[hero.level]
	
	experience_bar.max_value = level_end
	experience_bar.min_value = level_start
	experience_bar.value = hero.exp
	experience_bar.tooltip_text = "Опыт: %d / %d" % \
		[experience_bar.value, experience_bar.max_value]

extends Control

@onready var hero_name: RichTextLabel = %HeroName
@onready var energy_bar: TextureProgressBar = %EnergyBar
@onready var status_label: RichTextLabel = %StatusLabel
@onready var stats := %HeroStats
@onready var train_button: Button = %TrainButton
@onready var learn_button: Button = %LearnButton

var hero: Hero

func _ready() -> void:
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
	var available := HeroManager.is_hero_available(hero)
	train_button.disabled = not available
	learn_button.disabled = not available

func _start_activity(activity: HeroManager.Activity) -> void:
	HeroManager.start_activity(hero, activity)

func clear() -> void:
	if hero != null:
		hero.stats_changed.disconnect(_refresh_stats)
		hero = null

func _refresh_stats() -> void:
	stats.fill(hero)
	energy_bar.value = hero.energy

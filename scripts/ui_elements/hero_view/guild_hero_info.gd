extends MarginContainer

signal closed

@onready var hero_name: RichTextLabel = %HeroName
@onready var energy_bar: TextureProgressBar = %EnergyBar
@onready var status_label: RichTextLabel = %StatusLabel
@onready var stats := %HeroStats

var hero: Hero

func fill(hero_data: Hero) -> void:
	if hero != hero_data:
		if hero != null:
			for stat_changed in hero.get_stat_signals():
				stat_changed.disconnect(_refresh_stats)
		hero = hero_data
		for stat_changed in hero.get_stat_signals():
			stat_changed.connect(_refresh_stats)
	hero_name.text = hero.name
	_refresh_stats()

func show_status(status: String) -> void:
	status_label.text = status

func _refresh_stats(_value: int = 0) -> void:
	stats.fill(hero)
	energy_bar.value = hero.energy

func _on_close_button_pressed() -> void:
	closed.emit()

extends Control

@onready var hero_name: RichTextLabel = %HeroName
@onready var hp_bar: TextureProgressBar = %HealthBar
@onready var energy_bar: TextureProgressBar = %EnergyBar
@onready var stats := %HeroStats

var hero: Hero

func fill(hero_data: Hero) -> void:
	
	hero = hero_data
	
	hero_name.text = hero.name
	hp_bar.value = hero.hp_current
	energy_bar.value = hero.energy
	stats.fill(hero)

func _on_hire_button_pressed() -> void:
	
	HeroManager.hire_candidate()
	next()

func _on_skip_button_pressed() -> void:
	
	next()
	
func next() -> void:
	
	var hero := HeroManager.generate_hero_candidate()
	fill(hero)

extends Control

@onready var hero_name: RichTextLabel = %HeroName
@onready var hp_bar: TextureProgressBar = %HealthBar
@onready var energy_bar: TextureProgressBar = %EnergyBar
@onready var stats := %HeroStats

var hero: Hero
var hiring_cost: int = 1000

func fill(hero_data: Hero) -> void:
	
	hero = hero_data
	
	hero_name.text = hero.name
	hp_bar.value = hero.hp_current
	energy_bar.value = hero.energy
	stats.fill(hero)
	
	hiring_cost = (hero.luck + hero.atk + hero.intelligence) * 200
	%HiringButtonLabel.text = "Нанять (%d)" % hiring_cost

func _on_hire_button_pressed() -> void:
	
	if GameState.gold > hiring_cost and HeroManager.hire_candidate():
		GameState.gold -= hiring_cost
		next()

func _on_skip_button_pressed() -> void:
	
	next()
	
func next() -> void:
	
	if not HeroManager.has_hiring_capacity():
		return
		
	var hero := HeroManager.generate_hero_candidate()
	fill(hero)

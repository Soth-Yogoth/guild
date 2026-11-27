class_name HeroPanel extends Control

@onready var hero_dictionary : Dictionary[Hero, HeroPreview] = {}
@onready var container := %HeroViewContainer
@onready var hire_container: Control = %HireHeroContainer
@onready var hire_button: Button = %HireHeroButton
const hero_preview_scene := preload("res://scenes/preview/hero_preview.tscn")

func _ready() -> void:
	
	clear_container()
	
	HeroManager.set_hero_panel(self)
	HeroManager.hero_hired.connect(add_hero_view)
	hire_button.pressed.connect(HeroManager.hire_hero)
	GameState.gold_changed.connect(_refresh_hire_button)
	_refresh_hire_button(GameState.gold)
	for hero in HeroManager.guild_heroes:
		
		add_hero_view(hero)
		
func add_hero_view(hero: Hero) -> void:
	
	var hero_view_instance := hero_preview_scene.instantiate() as HeroPreview
	container.add_child(hero_view_instance)
	container.move_child(hero_view_instance, hire_container.get_index())
	hero_view_instance.make_connection(hero)
	
	hero_dictionary[hero] = hero_view_instance
	if QuestManager.is_hero_on_mission(hero):
		hero_view_instance.lock()
	
	hero_view_instance.dragged.connect(on_hero_preview_drag)
	hero_view_instance.drag_lose.connect(on_hero_preview_lose_drag)
	
func clear_container() -> void:
	
	for hero_view in container.get_children():
		if hero_view is HeroPreview:
			container.remove_child(hero_view)
			hero_view.queue_free()

func _refresh_hire_button(gold: int) -> void:
	var price := HeroManager.get_hire_price()
	hire_button.text = "Нанять героя\n(%d золота)" % price
	hire_button.disabled = gold < price
		
func on_hero_preview_drag(hero_preview : HeroPreview) -> void:
	
	hero_preview.lock()
	
func on_hero_preview_lose_drag(hero_preview : HeroPreview) -> void:
	
	hero_preview.unlock()
 
func set_hero_available(hero: Hero, available: bool) -> void:
	var preview: HeroPreview = hero_dictionary.get(hero)
	if preview == null:
		return
	if available:
		preview.unlock()
	else:
		preview.lock()

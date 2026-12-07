class_name HeroRosterCard extends PanelContainer

signal hero_selected(hero: Hero)

const DRAG_PREVIEW_PATH := "res://assets/img/hidden_object.png"

@onready var hero_name: RichTextLabel = %HeroName
@onready var health_bar: TextureProgressBar = %HealthBar
@onready var energy_bar: TextureProgressBar = %EnergyBar
@onready var stats: RichTextLabel = %Stats
@onready var hero_status: RichTextLabel = %HeroStatus
@onready var portrait: TextureRect = %Portrait
@onready var fatique_inicator: FatiqueIndicator = %FatiqueIndicator

var hero: Hero
var _selectable := false
var _click_pending := false

func fill(hero_data: Hero) -> void:
	if hero != hero_data:
		if hero != null:
			hero.stats_changed.disconnect(_refresh_stats)
		hero = hero_data
		hero.stats_changed.connect(_refresh_stats)

	hero_name.text = hero.name
	hero_status.hide()
	_refresh_stats()

func use_grid_layout() -> void:
	_selectable = true
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size.x = 80

func show_status(status: String) -> void:
	hero_status.text = status
	hero_status.show()

func _refresh_stats() -> void:
	
	health_bar.max_value = maxi(1, hero.hp_max)
	health_bar.value = hero.hp_current
	energy_bar.value = hero.energy
	stats.text = ("[img=24x24]res://assets/img/icons/sword.png[/img]: %d  "
		+ "[img=24x24]res://assets/img/icons/brain.png[/img]: %d  "
		+ "[img=24x24]res://assets/img/icons/clover.png[/img]: %d") \
		% [hero.atk, hero.intellect, hero.luck]
	
	match hero.fatique:
		Hero.FATIQUE.NO: fatique_inicator.hide_fatique()
		Hero.FATIQUE.FULL: fatique_inicator.show_fatique_full()
		_: fatique_inicator.show_fatique(hero.fatique)

func _gui_input(event: InputEvent) -> void:
	if not _selectable or hero == null:
		return
	if event.is_action_pressed(&"ui_accept") and has_focus():
		accept_event()
		hero_selected.emit(hero)
		return
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if event.pressed:
		_click_pending = true
		return
	var mouse_inside := Rect2(Vector2.ZERO, size).has_point(event.position)
	if _click_pending and mouse_inside and not event.canceled:
		accept_event()
		hero_selected.emit(hero)
	_click_pending = false

func _get_drag_data(_position: Vector2) -> Variant:
	_click_pending = false
	if hero == null:
		return null
		
	var preview := TextureRect.new()
	preview.texture = load(DRAG_PREVIEW_PATH)
	
	set_drag_preview(preview)
	return hero

class_name HeroRosterCard extends PanelContainer

const DRAG_PREVIEW := preload("res://scenes/preview/hero_preview_dragged.tscn")

@onready var hero_name: RichTextLabel = %HeroName
@onready var health_bar: TextureProgressBar = %HealthBar
@onready var stats: RichTextLabel = %Stats

var hero: Hero

func fill(hero_data: Hero) -> void:
	hero = hero_data
	hero_name.text = hero.name
	%Energy.hide()
	%HeroStatus.hide()
	_refresh_stats()
	hero.max_hp_value_changed.connect(_refresh_stats)
	hero.current_hp_value_changed.connect(_refresh_stats)
	hero.atk_value_changed.connect(_refresh_stats)
	hero.intelligence_value_changed.connect(_refresh_stats)
	hero.luck_value_changed.connect(_refresh_stats)

func _refresh_stats(_value: int = 0) -> void:
	health_bar.max_value = maxi(1, hero.hp_max)
	health_bar.value = hero.hp_current
	stats.text = ("[img=24x24]res://assets/img/icons/sword.png[/img]: %d  "
		+ "[img=24x24]res://assets/img/icons/brain.png[/img]: %d  "
		+ "[img=24x24]res://assets/img/icons/clover.png[/img]: %d") % [hero.atk, hero.intelligence, hero.luck]

func _get_drag_data(_position: Vector2) -> Variant:
	if hero == null:
		return null
	var preview := DRAG_PREVIEW.instantiate() as HeroPreviewDragged
	set_drag_preview(preview)
	preview.fill(hero)
	return hero

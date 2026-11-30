extends VBoxContainer

@onready var hp_bar: TextureProgressBar = %HealthBar
@onready var stats: RichTextLabel = %Stats

@export var atk_icon_path: String = "res://assets/img/icons/sword.png"
@export var int_icon_path: String = "res://assets/img/icons/brain.png"
@export var lck_icon_path: String = "res://assets/img/icons/clover.png"

func fill(hero: Hero) -> void:
	hp_bar.max_value = maxi(1, hero.hp_max)
	hp_bar.value = hero.hp_current
	
	var stats_text = "[img=12x12]%s[/img]:%d [img=12x12]%s[/img]:%d [img=12x12]%s[/img]:%d" \
	% [atk_icon_path, hero.atk, int_icon_path, hero.intelligence, lck_icon_path, hero.luck]
	stats.parse_bbcode(stats_text)

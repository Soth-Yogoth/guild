extends VBoxContainer

@onready var hp_bar: TextureProgressBar = %HealthBar
@onready var atk_bar: TextureProgressBar = %MightBar
@onready var intelligence_bar: TextureProgressBar = %IntelligenceBar
@onready var luck_bar: TextureProgressBar = %LuckBar

@export var atk_icon_path: String = "res://assets/img/icons/sword.png"
@export var int_icon_path: String = "res://assets/img/icons/brain.png"
@export var lck_icon_path: String = "res://assets/img/icons/clover.png"

func fill(hero: Hero) -> void:
	hp_bar.max_value = maxi(1, hero.hp_max)
	hp_bar.value = hero.hp_current
	atk_bar.value = hero.atk
	intelligence_bar.value = hero.intelligence
	luck_bar.value = hero.luck

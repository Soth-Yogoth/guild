extends RichTextLabel

func _ready() -> void:
	
	text = "Герои (%d/%d):" \
		% [HeroManager.guild_heroes.size(), GameState.hero_limit]
		
	HeroManager.hero_died.connect(_update)
	HeroManager.hero_hired.connect(_update)
	GameState.hero_limit_changed.connect(_update.unbind(1))
	
func _update() -> void:
	
	text = "Герои (%d/%d):" \
		% [HeroManager.guild_heroes.size(), GameState.hero_limit]

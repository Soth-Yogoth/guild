extends TextureProgressBar

func _ready() -> void:
	update_value(GameState.fame)
	GameState.fame_changed.connect(update_value)

func update_value(new_value: int) -> void:
	
	value = new_value
	

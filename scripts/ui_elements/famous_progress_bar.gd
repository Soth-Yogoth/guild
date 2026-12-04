extends TextureProgressBar

func _ready() -> void:
	
	value =  GameState.famous
	GameState.famous_changed.connect(update_value)
	
func update_value(new_value: int) -> void:
	
	value = new_value
	

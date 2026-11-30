class_name HeroPreview extends HeroView

const DRAG_PREVIEW_PATH := "res://assets/img/hidden_object.png"

signal close_button_pressed
signal dragged(hero_preview : HeroPreview)
signal drag_lose(hero_preview : HeroPreview)

@onready var is_dragged := false
@onready var remove_button: BaseButton = %RemoveHeroButton
var drag_enabled := true

func _on_close_button_pressed() -> void:
	close_button_pressed.emit()

func _get_drag_data(_position: Vector2) -> Variant:
	
	if not drag_enabled or hero == null:
		return null
	
	is_dragged = true
	dragged.emit(self)
	
	return self
	
func _notification(what: int) -> void:
	
	if what == NOTIFICATION_DRAG_END:
		if not is_drag_successful() && is_dragged:
			drag_lose.emit(self)
		
		is_dragged = false
		

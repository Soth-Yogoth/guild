class_name HeroPreview extends HeroView

signal close_button_pressed
signal dragged(hero_preview : HeroPreview)
signal drag_lose(hero_preview : HeroPreview)

var preview_dragged_scene := preload("res://scenes/preview/hero_preview_dragged.tscn")

@onready var is_dragged := false
@onready var remove_button: BaseButton = %RemoveHeroButton
var drag_enabled := true

func _on_close_button_pressed() -> void:
	close_button_pressed.emit()

func _get_drag_data(_position: Vector2) -> Variant:
	if not drag_enabled or hero == null:
		return null

	var preview_dragged_instance := preview_dragged_scene.instantiate() as HeroPreviewDragged
	set_drag_preview(preview_dragged_instance)
	preview_dragged_instance.fill(hero)
	
	is_dragged = true
	dragged.emit(self)
	
	return self
	
func _notification(what: int) -> void:
	
	if what == NOTIFICATION_DRAG_END:
		if not is_drag_successful() && is_dragged:
			drag_lose.emit(self)
		
		is_dragged = false
		

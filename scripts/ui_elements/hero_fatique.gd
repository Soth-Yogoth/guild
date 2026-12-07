class_name FatiqueIndicator extends Control

@onready var half_fatique_icon = %HalfFatiqueIcon as Control
@onready var full_fatique_icon = %FullFatiqueIcon as Control

@onready var half_fatique_tooltip_text: String = half_fatique_icon.tooltip_text

func show_fatique(fatique_degree: int) -> void:
	
	full_fatique_icon.hide()
	half_fatique_icon.show()
	
	half_fatique_icon.tooltip_text = \
		half_fatique_tooltip_text.format({"degree": fatique_degree})
	
func show_fatique_full() -> void:
	
	half_fatique_icon.hide()
	full_fatique_icon.show()
	
func hide_fatique() -> void:
	
	half_fatique_icon.hide()
	full_fatique_icon.hide()

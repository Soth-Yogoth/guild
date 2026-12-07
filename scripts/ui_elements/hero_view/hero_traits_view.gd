extends VBoxContainer

const TRAIT_CARD := preload("res://scenes/ui_elements/trait.tscn")

@onready var trait_grid: GridContainer = $TraitGrid

var _displayed_traits: Array[Trait]

func fill(traits: Array[Trait]) -> void:
	if traits == _displayed_traits:
		return
	_displayed_traits = traits.duplicate()

	for child in trait_grid.get_children():
		trait_grid.remove_child(child)
		child.queue_free()

	for hero_trait in traits:
		if hero_trait == null:
			continue
		var card := TRAIT_CARD.instantiate() as PanelContainer
		var title: Label = card.get_node("%TraitLabel")
		var icon: TextureRect = card.get_node("%TraitIcon")
		title.text = hero_trait.title
		icon.texture = hero_trait.sprite
		icon.visible = icon.texture != null
		card.tooltip_text = hero_trait.description
		trait_grid.add_child(card)

	visible = trait_grid.get_child_count() > 0

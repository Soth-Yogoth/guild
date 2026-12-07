extends Node

var trait_database := load("res://resources/trait_database.tres") as TraitDatabase
var trait_dictionary : Dictionary

func _ready() -> void:
	
	for t in trait_database.traits:
		trait_dictionary[t.name] = t

func gain_trait(excluded_traits: Array[Trait]) -> Trait:
	
	var available_traits := trait_database.traits.duplicate()
	
	for excluded_trait in excluded_traits:
		
		available_traits = available_traits.filter(func(t): \
			return t.name != excluded_trait.name and \
			t.name != excluded_trait.opposite)
	
	return available_traits.pick_random()

func find_by_name(trait_name: Trait.NAME) -> Trait:
	
	return trait_dictionary.get(trait_name)

class_name Trait extends Resource

@export var name : NAME
@export var group: GROUP = GROUP.NONE
@export var opposite: NAME = NAME.NONE

@export var sprite : Texture2D
@export var title : String
@export_multiline var description : String

enum NAME
{
	LONER,
	LEAD,
	FAST, 
	SLOW,
	THIEF,
	SCHOLAR,
	SOLDIER,
	BARD,
	JINX,
	NONE
}

enum GROUP
{
	SOCIO,
	PACE,
	NONE
}

var effect : Dictionary[NAME, Callable] = \
{
	NAME.LONER: _loner_effect.unbind(1),
	NAME.LEAD: _lead_effect.unbind(1),
	NAME.THIEF: _none_effect,
	NAME.SCHOLAR: _none_effect,
	NAME.SOLDIER: _none_effect,
	NAME.BARD: _none_effect,
	NAME.FAST: _none_effect, 
	NAME.SLOW: _none_effect,
	NAME.JINX: _none_effect,
	NAME.NONE: _none_effect
}

func activate(party_size: int, party_stats: Array[int], hero: Hero, duration : int) \
	-> void:
	
	effect[name].call(party_size, party_stats, hero, duration)
	
func _loner_effect(party_size: int, party_stats: Array[int], hero: Hero) -> void:
	
	if party_size < 2: 
		
		party_stats[0] += hero.atk
		party_stats[1] += hero.intellect
		party_stats[2] += hero.luck
		
func _lead_effect(party_size: int, party_stats: Array[int], hero: Hero) -> void:
	
	party_stats[0] += hero.level * (party_size - 1)
	party_stats[1] += hero.level * (party_size - 1)
	party_stats[2] += hero.level * (party_size - 1)
		
func _none_effect(party_size: int, party_stats: Array[int], hero: Hero, duration : int) \
	-> void:
	pass
	

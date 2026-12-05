class_name Trait extends Resource

@export var type : TYPE

@export var sprite : Texture2D
@export var title : String
@export_multiline var description : String

enum TYPE
{
	LONER,
	LEAD,
	THIEF,
	SCHOLAR,
	SOLDIER,
	BARD,
	FAST, 
	SLOW,
	JINX,
	NONE
}

var effect : Dictionary[TYPE, Callable] = \
{
	TYPE.LONER: _loner_effect.unbind(1),
	TYPE.LEAD: _lead_effect.unbind(1),
	TYPE.THIEF: _none_effect,
	TYPE.SCHOLAR: _none_effect,
	TYPE.SOLDIER: _none_effect,
	TYPE.BARD: _none_effect,
	TYPE.FAST: _none_effect, 
	TYPE.SLOW: _none_effect,
	TYPE.JINX: _none_effect,
	TYPE.NONE: _none_effect
}

func activate(party_size: int, party_stats: Array[int], hero: Hero, duration : int) \
	-> void:
	
	effect[type].call(party_size, party_stats, hero, duration)
	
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
	

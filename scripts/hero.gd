class_name Hero

const MAX_ENERGY := 8

static var lastID := 0

signal stats_changed

var id: int
var name: String = "nobody"

#PERSONALITY

var communication: int = 0
var pace: int = 0

var hp_max: int 
var hp_current: int :
	set(value):
		hp_current = value
		stats_changed.emit()

var fatique := FATIQUE.NO

enum FATIQUE
{
	NO = 0,
	LOW = 1,
	HALF = 2,
	HIGH = 3,
	FULL = 4
}

var energy: int = MAX_ENERGY:
	set(value):
		var delta: int = value - energy
		energy = clampi(value, 0, MAX_ENERGY)
		
		if energy == 0 and not fatique == FATIQUE.FULL :
			if delta < 0: fatique = (fatique + 1) as FATIQUE 
		elif not fatique == FATIQUE.FULL and not fatique == FATIQUE.NO:
			if delta > 0: fatique = (fatique - 1) as FATIQUE 
		if energy == 8:
			fatique = FATIQUE.NO 
		
		stats_changed.emit()

var level: int = 1

var exp_to_level_up: Array[int] = [0, 800, 2000, 4000, 8000, 20000]

var exp: int = 0:
	set(value):
		exp = value
		while level < exp_to_level_up.size() and exp > exp_to_level_up[level]:
			level_up()
		stats_changed.emit()

#STATS
var bonus_atk: int = 0
var bonus_intellect: int = 0

var _atk: int
var atk: int :
	set(value):
		_atk = value
		stats_changed.emit()
	get:
		return atk_without_bonus + bonus_atk

var atk_without_bonus: int:
	get:
		match fatique:
			FATIQUE.NO: return _atk
			FATIQUE.FULL: return 0
			_: return _atk / 2

var _intellect: int
var intellect: int :
	set(value):
		_intellect = value
		stats_changed.emit()
	get:
		return intellect_without_bonus + bonus_intellect

var intellect_without_bonus: int:
	get:
		match fatique:
			FATIQUE.NO: return _intellect
			FATIQUE.FULL: return 0
			_: return _intellect / 2

var _luck: int
var luck: int :
	set(value):
		_luck = value
		stats_changed.emit()
		
	get: 
		match fatique:
			FATIQUE.NO: return _luck
			FATIQUE.FULL: return 0
			_: return _luck / 2

#TRAITS
var traits : Array[Trait]
var has_bonus_trait : bool = false

func set_activity_bonuses(atk_bonus: int, intellect_bonus: int) -> void:
	if bonus_atk == atk_bonus and bonus_intellect == intellect_bonus:
		return
	bonus_atk = atk_bonus
	bonus_intellect = intellect_bonus
	stats_changed.emit()

func _init() -> void:
	
	id = lastID
	lastID += 1
	
	hp_max = randi_range(6, 8)
	hp_current = hp_max
	atk = randi_range(1, 6)
	luck = randi_range(1, 6)

func level_up() -> void:
	
	level += 1
	
	for i in level:
		
		match randi_range(0, 2):
			0: _atk += 1
			1: _intellect += 1
			2: _luck += 1
	
	if (level % 3 == 0):
		
		var new_trait = TraitManager.gain_trait(traits)
		
		match new_trait.group:
			
			Trait.GROUP.SOCIO:
				
				if communication > 3: 
					traits.append(TraitManager.find_by_name(Trait.NAME.LEAD))
				else: if communication < -3: 
					traits.append(TraitManager.find_by_name(Trait.NAME.LONER))
				else: traits.append(new_trait)
			
			Trait.GROUP.PACE:
				
				if pace > 3:
					traits.append(TraitManager.find_by_name(Trait.NAME.FAST))
				else:
					traits.append(TraitManager.find_by_name(Trait.NAME.SLOW))
			
			Trait.GROUP.NONE:
				
				traits.append(new_trait)

func activate_traits(party_size: int, party_stats: Array[int], quest_duration: int) -> void:
	
	for hero_trait in traits:
		hero_trait.activate(party_size, party_stats, self, quest_duration)
	
static func create_from_data(data: HeroData) -> Hero:
	
	var instance = Hero.new()
	
	instance.name = data.name
	instance.hp_max = data.hp_max
	instance.hp_current = instance.hp_max
	instance.atk = data.atk
	instance.intellect = data.intellect
	instance.luck = data.luck
	instance.traits = data.traits.duplicate()
	
	return instance

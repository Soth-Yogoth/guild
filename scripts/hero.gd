class_name Hero

static var lastID := 0

signal stats_changed

var id: int
var name: String = "nobody"

var hp_max: int 
var hp_current: int :
	set(value):
		hp_current = value
		stats_changed.emit()

var energy: int = 8:
	set(value):
		if energy == value:
			return
		energy = value
		stats_changed.emit()

var atk: int :
	set(value):
		atk = value
		stats_changed.emit()
		
var intelligence: int :
	set(value):
		intelligence = value
		stats_changed.emit()
		
var luck: int :
	set(value):
		luck = value
		stats_changed.emit()

func _init() -> void:
	
	id = lastID
	lastID += 1
	
	hp_max = randi_range(6, 8)
	hp_current = hp_max
	atk = randi_range(1, 6)
	luck = randi_range(1, 6)
	
static func create_from_data(data: HeroData) -> Hero:
	
	var instance = Hero.new()
	
	instance.name = data.name
	instance.hp_max = data.hp_max
	instance.hp_current = instance.hp_max
	instance.atk = data.atk
	instance.intelligence = data.intelligence
	instance.luck = data.luck
	
	return instance
	
func get_skill_value(skill_name: SkillRequirement.Skill) -> int:
	
	match skill_name:
		
		SkillRequirement.Skill.MIGHT: return atk
		SkillRequirement.Skill.INTELLIGENCE: return intelligence
		SkillRequirement.Skill.LUCK: return luck
		
	return 0
	

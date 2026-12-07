class_name QuestResult extends Resource

@export var id: String
@export var title: String
@export_multiline var description: String

@export var quest_duration: int

@export var requirement_party_size: int = 1
@export var requirement_stats: Array[int] = [0, 0, 0]
@export var requirement_traits: Array[Trait] = []

@export var reward_modifier: float
@export var reward_fame: int
@export var reward_exp: int

func check(party: Array[Hero]) -> bool:
	
	var party_size := party.size()
	var party_stats := get_party_stats(party)
	var party_traits := get_party_traits(party)
	
	for hero in party:
		hero.activate_traits(party_size, party_stats, quest_duration)
	
	if not party_stats.size() == requirement_stats.size():
		print("ОШИБКА: Количество характеристик персонажей \
		не совпадает с количеством характеристик, проверяемых в задании")
		return false
	
	if (party_size < requirement_party_size): return false
	
	for index in 3:
		if party_stats[index] < requirement_stats[index]: return false
		
	for requirement_trait in requirement_traits:
		
		var is_exist := false
		
		for index in party_traits.size():
			
			is_exist = party_traits[index].NAME == requirement_trait.NAME
			
			if is_exist:
				party_traits.remove_at(index)
				break
		
		if not is_exist: return false

	return true
	
func get_party_stats(party: Array[Hero]) -> Array[int]:
	
	var party_might = 0
	var party_intellect = 0
	var party_luck = 0
	
	for hero in party:
		
		party_might += hero.atk
		party_intellect += hero.intellect
		party_luck += hero.luck
		
	return [party_might, party_intellect, party_luck]
	
func get_party_traits(party: Array[Hero]) -> Array[Trait]:
	
	var party_traits : Array[Trait] = []
	
	for hero in party:
		for hero_trait in hero.traits:
			
			party_traits.append(hero_trait)
			
	return party_traits

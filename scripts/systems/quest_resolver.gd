extends Node

var _rng := RandomNumberGenerator.new()

func calculate_result(quest: Quest, party: Array[Hero]) -> QuestResult:

	if quest == null or party.is_empty():
		return null

	for result in quest.results:
		
		if (result.check(party)): return result
		
	return quest.results[-1]

func calculate_success_chance(quest: Quest, party: Array[Hero]) -> int:

	if quest == null or party.is_empty():
		return 0
	
	return -1

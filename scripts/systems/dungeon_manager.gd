extends Node

signal party_changed
signal expedition_changed(dungeon: Dungeon)
signal expedition_finished(dungeon: Dungeon, result: ExpeditionResult)
signal dungeon_unlocked(dungeon: Dungeon)

const MAX_PARTY_SIZE := 4
const ARTIFACT_REWARD_EXP := {
	Artifact.rare.ORDINARY: 10,
	Artifact.rare.UNUSUAL: 50,
	Artifact.rare.RARE: 200,
	Artifact.rare.EPIC: 500,
	Artifact.rare.LEGENDARY: 1000,
}
const DUNGEON_A := preload("res://resources/dungeons/dungeon_A.tres")
const DUNGEON_B := preload("res://resources/dungeons/dungeon_B.tres")
const DUNGEON_C := preload("res://resources/dungeons/dungeon_C.tres")
const DUNGEON_D := preload("res://resources/dungeons/dungeon_D.tres")
const FAME_DUNGEONS: Array[Dungeon] = [DUNGEON_B, DUNGEON_C, DUNGEON_D]

class Expedition:
	var party: Array[Hero]
	var days_remaining: int

class ExpeditionResult:
	var guardian_defeated := false
	var reward_exp := 0
	var reward_fame := 0
	var artifacts: Array[Artifact]
	var lost_artifact_count := 0
	var fallen_heroes: Array[String]

var _draft_party: Array[Hero]
var _expeditions: Dictionary[Dungeon, Expedition]
var _results: Dictionary[Dungeon, ExpeditionResult]
var _artifact_counts: Dictionary[Dungeon, Dictionary]

func get_draft_party() -> Array[Hero]:
	return _draft_party.duplicate()

func get_expedition(dungeon: Dungeon) -> Expedition:
	return _expeditions.get(dungeon)

func get_result(dungeon: Dungeon) -> ExpeditionResult:
	return _results.get(dungeon)

func get_artifact_count(dungeon: Dungeon, artifact: Artifact) -> int:
	return _artifact_counts.get(dungeon, {}).get(artifact, 0)

func is_hero_assigned(hero: Hero) -> bool:
	return hero in _draft_party or is_hero_on_expedition(hero)

func is_hero_on_expedition(hero: Hero) -> bool:
	for expedition in _expeditions.values():
		if hero in expedition.party:
			return true
	return false

func replace_draft_hero(previous: Hero, replacement: Hero) -> void:
	if previous == replacement:
		return
	if replacement != null and not HeroManager.is_hero_available(replacement):
		return

	var previous_index := _draft_party.find(previous)
	if previous_index != -1:
		if replacement == null:
			_draft_party.remove_at(previous_index)
		else:
			_draft_party[previous_index] = replacement
	elif replacement != null and _draft_party.size() < MAX_PARTY_SIZE:
		_draft_party.append(replacement)
	else:
		return
	party_changed.emit()

func _ready() -> void:
	GameState.fame_changed.connect(_unlock_dungeons)
	_unlock_dungeons(GameState.fame)

func _unlock_dungeons(fame: int) -> void:
	for dungeon in FAME_DUNGEONS:
		if dungeon.is_lock and fame >= dungeon.required_fame:
			dungeon.is_lock = false
			dungeon_unlocked.emit(dungeon)

func is_open(dungeon: Dungeon) -> bool:
	return dungeon != null and dungeon.travel_time > 0 and not dungeon.is_lock

func can_buy_access(dungeon: Dungeon) -> bool:
	return dungeon != null and dungeon.travel_time > 0 and dungeon.is_lock and dungeon.unlock_price >= 0

func buy_access(dungeon: Dungeon) -> bool:
	if not can_buy_access(dungeon) or GameState.gold < dungeon.unlock_price:
		return false
	dungeon.is_lock = false
	GameState.gold -= dungeon.unlock_price
	dungeon_unlocked.emit(dungeon)
	return true

func can_prepare_expedition(dungeon: Dungeon) -> bool:
	return is_open(dungeon) and dungeon not in _expeditions

func can_start_expedition(dungeon: Dungeon) -> bool:
	return can_prepare_expedition(dungeon) and not _draft_party.is_empty()

func start_expedition(dungeon: Dungeon) -> void:
	if not can_start_expedition(dungeon):
		return

	var expedition := Expedition.new()
	expedition.party = _draft_party.duplicate()
	expedition.days_remaining = dungeon.travel_time
	_expeditions[dungeon] = expedition
	_draft_party.clear()
	expedition_changed.emit(dungeon)
	party_changed.emit()

func advance_expeditions() -> void:
	
	for dungeon in _expeditions.keys():
		var expedition := _expeditions[dungeon]
		expedition.days_remaining -= 1
		
		if expedition.days_remaining > 0:
			expedition_changed.emit(dungeon)
			continue
			
		var result := _resolve_expedition(dungeon, expedition.party)
		_results[dungeon] = result
		_expeditions.erase(dungeon)
		for hero in expedition.party:
			hero.set_activity_bonuses(0, 0)
			if result.reward_exp > 0 and hero in HeroManager.guild_heroes:
				hero.exp += result.reward_exp
		if result.reward_fame > 0:
			GameState.fame += result.reward_fame
		party_changed.emit()
		expedition_changed.emit(dungeon)
		expedition_finished.emit(dungeon, result)
		
		for artifact in result.artifacts:
			GameState.gold += artifact.worth

func _draw_artifacts(dungeon: Dungeon) -> Array[Artifact]:
	var candidates: Array[Artifact]
	for rarity in dungeon.loot_counts_by_rarity:
		var pool: Array[Artifact]
		for artifact in dungeon.artifacts:
			if artifact.self_rare == rarity:
				pool.append(artifact)
		if pool.is_empty():
			continue
		for draw in range(dungeon.loot_counts_by_rarity[rarity]):
			candidates.append(pool.pick_random())
	return candidates

func _resolve_expedition(dungeon: Dungeon, party: Array[Hero]) -> ExpeditionResult:
	var luck := 0
	var intellect := 0
	var strength := 0
	for hero in party:
		luck += hero.luck
		intellect += hero.intellect
		strength += hero.atk

	var result := ExpeditionResult.new()
	var search_score := luck + 2 * intellect
	for artifact in _draw_artifacts(dungeon):
		if search_score * randf_range(0.0, 3.0) > 15 * artifact.get_level():
			result.artifacts.append(artifact)

	var combat_score := luck + 2 * strength
	result.guardian_defeated = combat_score * randf_range(0.0, 2.0) > 20 * dungeon.difficulty
	if result.guardian_defeated:
		result.reward_exp += dungeon.guardian_reward_exp
		result.reward_fame = dungeon.guardian_reward_fame
	else:
		result.lost_artifact_count = floori(result.artifacts.size() * 0.5)
		result.artifacts.shuffle()
		result.artifacts.resize(result.artifacts.size() - result.lost_artifact_count)
		for hero in party:
			hero.energy = 0
			if hero.hp_current * 2 < hero.hp_max:
				hero.hp_current = 0
				result.fallen_heroes.append(hero.name)
				HeroManager.remove_dead_hero(hero)
			else:
				hero.hp_current = maxi(1, hero.hp_current - ceili(hero.hp_max * 0.5))
	var counts: Dictionary = _artifact_counts.get_or_add(dungeon, {})
	for artifact in result.artifacts:
		counts[artifact] = counts.get(artifact, 0) + 1
		result.reward_exp += ARTIFACT_REWARD_EXP[artifact.self_rare]

	if result.fallen_heroes.size() == party.size():
		result.reward_exp = 0
	return result

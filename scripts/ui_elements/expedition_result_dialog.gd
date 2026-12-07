extends AcceptDialog

var _pending_results: Array[String]

func _ready() -> void:
	DungeonManager.expedition_finished.connect(_on_expedition_finished)
	visibility_changed.connect(_on_visibility_changed)

func _on_expedition_finished(dungeon: Dungeon, result: DungeonManager.ExpeditionResult) -> void:
	var lines: PackedStringArray = []
	if not dungeon.title.is_empty():
		lines.append(dungeon.title)
		
	lines.append("%s побеждён." % [dungeon.guard] if result.guardian_defeated \
	else "%s разгромил отряд. Выжившие герои бежали."  % [dungeon.guard])
	
	var artifacts_value := 0
	
	for artifact in result.artifacts:
		artifacts_value += artifact.worth
	
	lines.append("Удалось забрать %d артефактов. Суммарная стоимость артефактов: %d" \
		% [result.artifacts.size(), artifacts_value])
	
	if result.lost_artifact_count > 0:
		lines.append("При побеге потеряно артефактов: %d." % result.lost_artifact_count)
		
	if not result.fallen_heroes.is_empty():
		lines.append("Погибшие: %s." % ", ".join(result.fallen_heroes))

	if result.reward_exp > 0:
		lines.append("Каждый выживший герой получил %d ед. опыта." % result.reward_exp)
	if result.reward_fame > 0:
		lines.append("Гильдия получила %d очков славы." % result.reward_fame)
		
	_pending_results.append("\n".join(lines))
	_show_next_result.call_deferred()

func _on_visibility_changed() -> void:
	if not visible:
		_show_next_result.call_deferred()

func _show_next_result() -> void:
	if visible or _pending_results.is_empty():
		return
	dialog_text = _pending_results.pop_front()
	popup_centered()

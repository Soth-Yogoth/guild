class_name Quest

signal progress_changed

const ACCEPTED := &"accepted"
const IN_PROGRESS := &"in_progress"
const COMPLETED := &"completed"

class Reward:
	var money: int
	var fame: int
	var exp: int

	func has_changes() -> bool:
		return money != 0 or fame != 0 or exp != 0

var id: String
var title: String
var description: String

var danger_level: int = 0

var deadline: int
var deadline_fame_penalty: int
var completion_time: int

var upfront: int
var reward_money: int

var status := ACCEPTED

var assigned_party: Array[Hero]
var remaining_days: int

var results: Array[QuestResult]

var result: QuestResult
var reward_claimed := false

func get_completion_reward() -> Reward:
	var reward := Reward.new()
	if result != null:
		reward.money = maxi(0, roundi(reward_money * result.reward_modifier))
		reward.fame = result.reward_fame
		reward.exp = result.reward_exp
	return reward

func _init(data: QuestData) -> void:

	self.title = data.title
	self.description = data.description
	self.deadline = data.deadline
	self.deadline_fame_penalty = data.deadline_fame_penalty
	self.completion_time = data.completion_time
	self.upfront = data.upfront
	self.reward_money = data.reward_money
	
	self.results = data.results

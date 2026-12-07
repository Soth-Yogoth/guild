class_name QuestData extends Resource

@export var id: String
@export var title: String
@export_multiline var description: String

@export var danger_level: int = 0

@export var deadline: int
@export var deadline_fame_penalty: int = 10
@export var completion_time: int = 1

@export var upfront: int
@export var reward_money: int

@export var results: Array[QuestResult]

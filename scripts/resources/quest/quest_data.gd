class_name QuestData extends Resource

@export var id: String
@export var title: String
@export_multiline var description: String

@export var deadline: int
@export var completion_time: int = 1

@export var upfront: int
@export var reward: int

@export var results: Array[QuestResult]

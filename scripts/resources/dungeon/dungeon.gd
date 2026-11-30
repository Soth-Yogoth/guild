class_name Dungeon extends Resource

@export var title: String

@export var is_lock: bool = true
@export var unlock_price: int = 0

@export_multiline var description: String

@export var difficulty: String
@export var travel_time: int

@export var artifacts: Array[Artifact]

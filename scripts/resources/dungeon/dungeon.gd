class_name Dungeon extends Resource

enum Difficulty { LOW = 1, MEDIUM, HIGH }

@export var title: String

@export var is_lock: bool = true
@export var unlock_price: int = 0
@export var required_fame: int = 0

@export_multiline var description: String

@export var guard : String
@export var guardian_reward_exp: int = 0
@export var guardian_reward_fame: int = 0
@export var difficulty := Difficulty.LOW
@export var travel_time: int

@export var artifacts: Array[Artifact]
@export var loot_counts_by_rarity: Dictionary[Artifact.rare, int]

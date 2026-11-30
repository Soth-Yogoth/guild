class_name Artifact extends Resource

enum rare {ORDINARY, UNUSUAL, RARE, EPIC, LEGENDARY}

@export var title : String
@export var sprite : Texture2D

@export var self_rare : rare
@export var worth : int = 1

func get_level() -> int:
	return int(self_rare) + 1

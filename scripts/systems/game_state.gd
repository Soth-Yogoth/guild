extends Node

signal gold_changed(amount: int)

var gold := 100:
	set(value):
		if value == gold:
			return
		gold = value
		gold_changed.emit(gold)
